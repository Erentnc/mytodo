// main.dart
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mytodo/config/firebase_config.dart';
import 'package:mytodo/pages/home_page.dart';
import 'package:mytodo/providers/auth_provider.dart';
import 'package:mytodo/providers/theme_provider.dart';
import 'package:mytodo/services/auth_service.dart';
import 'package:mytodo/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirebaseConfig.initializeFirestore();

  // Firebase App Check — güvenlik katmanı
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.debug,
    appleProvider: AppleProvider.debug,
    // TODO: Web için ReCaptchaV3Provider('YOUR_RECAPTCHA_SITE_KEY') ekle
  );

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  try {
    await AuthService.getRedirectResult();
  } catch (e) {
    debugPrint('Redirect sonucu kontrol edilirken hata: $e');
  }

  runApp(
    // Tüm uygulamayı ProviderScope ile sarmalıyoruz
    const ProviderScope(child: MyApp()),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyTodo',
      locale: const Locale('tr', 'TR'),
      themeMode: themeMode,

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({super.key});

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  bool _isCheckingRedirect = true;

  @override
  void initState() {
    super.initState();
    _checkRedirectResult();
  }

  Future<void> _checkRedirectResult() async {
    try {
      debugPrint('Redirect sonucu kontrol ediliyor...');
      final result = await AuthService.getRedirectResult();

      if (result != null) {
        debugPrint('Redirect ile giriş tamamlandı: ${result.user?.email}');
        // Tema provider'ı yenile (auth değişti)
        await ref.read(themeModeProvider.notifier).setDark(false);
      }
    } catch (e) {
      debugPrint('Redirect sonucu kontrol hatası: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Giriş kontrolü sırasında hata oluştu'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCheckingRedirect = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingRedirect) {
      return _buildLoadingScreen('Giriş kontrol ediliyor...');
    }

    final authAsync = ref.watch(authStateProvider);

    return authAsync.when(
      loading: () => _buildLoadingScreen('Yükleniyor...'),
      error: (e, _) => _buildErrorScreen(),
      data: (user) {
        // Kullanıcı giriş yaptıysa tema yükle
        if (user != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(themeModeProvider.notifier);
          });
        }
        return const HomePage();
      },
    );
  }

  Widget _buildLoadingScreen(String message) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(color: Colors.teal),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              'Bir hata oluştu',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Lütfen uygulamayı yeniden başlatın',
              style: TextStyle(color: Colors.grey[400], fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
