// ignore_for_file: deprecated_member_use, avoid_print

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../config/firebase_config.dart';
import '../services/todo_list_service.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<UserCredential?> signInWithMicrosoft() async {
    try {
      print('Microsoft ile giriş başlatılıyor...');
      print('Platform: ${kIsWeb ? 'Web' : 'Mobile'}');

      // Platform kontrolü
      if (kIsWeb) {
        return await _signInWithMicrosoftWeb();
      } else {
        return await _signInWithMicrosoftMobile();
      }
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth hatası: ${e.code} - ${e.message}');
      _throwUserFriendlyError(e);
      return null;
    } catch (e) {
      print('Genel hata: $e');
      throw Exception('Microsoft ile giriş yapılamadı: $e');
    }
  }

  /// Web için Microsoft ile giriş
  static Future<UserCredential?> _signInWithMicrosoftWeb() async {
    try {
      print('Web platformunda Microsoft ile giriş yapılıyor...');

      final microsoftProvider = MicrosoftAuthProvider();

      // Scope'ları ekle
      microsoftProvider.addScope('openid');
      microsoftProvider.addScope('profile');
      microsoftProvider.addScope('email');
      microsoftProvider.addScope('User.Read');

      // Custom parametreler
      microsoftProvider.setCustomParameters({
        'tenant': 'common',
        'prompt': 'select_account',
      });

      print('Microsoft provider hazırlandı, popup başlatılıyor...');

      try {
        final result = await _auth.signInWithPopup(microsoftProvider);
        print('Popup ile giriş başarılı: ${result.user?.email}');

        if (result.user != null) {
          await _handleSuccessfulSignIn(result.user!);
        }

        return result;
      } catch (popupError) {
        print('Popup hatası: $popupError');
        print('Redirect ile giriş deneniyor...');

        await _auth.signInWithRedirect(microsoftProvider);
        return null;
      }
    } catch (e) {
      print('Web Microsoft giriş hatası: $e');
      rethrow;
    }
  }

  /// Mobile için Microsoft ile giriş - Düzeltilmiş
  static Future<UserCredential?> _signInWithMicrosoftMobile() async {
    try {
      print('Mobil platformda Microsoft ile giriş yapılıyor...');

      final microsoftProvider = MicrosoftAuthProvider();

      // Mobil için scope'lar
      microsoftProvider.addScope('openid');
      microsoftProvider.addScope('profile');
      microsoftProvider.addScope('email');
      microsoftProvider.addScope('User.Read');

      microsoftProvider.setCustomParameters({
        'prompt': 'select_account',
        'tenant': 'common',
      });

      print('Microsoft provider hazırlandı, mobil giriş başlatılıyor...');

      final result = await _auth.signInWithProvider(microsoftProvider);
      print('Mobil Microsoft giriş başarılı: ${result.user?.email}');

      if (result.user != null) {
        await _handleSuccessfulSignIn(result.user!);
      }

      return result;
    } catch (e) {
      print('Mobil Microsoft giriş hatası: $e');

      // Mobil specific hata handling
      if (e.toString().contains('developer-error') ||
          e.toString().contains('invalid-api-key')) {
        throw Exception(
          'Firebase yapılandırma hatası. Lütfen geliştirici ile iletişime geçin.',
        );
      } else if (e.toString().contains('network')) {
        throw Exception('İnternet bağlantınızı kontrol edin.');
      } else if (e.toString().contains('user-cancelled')) {
        throw Exception('Giriş işlemi iptal edildi.');
      }

      rethrow;
    }
  }

  /// Başarılı giriş sonrası işlemler
  static Future<void> _handleSuccessfulSignIn(User user) async {
    try {
      print('Başarılı giriş sonrası işlemler başlatılıyor...');

      final userExists = await FirebaseConfig.userDocumentExists(user.uid);

      if (!userExists) {
        print('Yeni kullanıcı, dokümanlar oluşturuluyor...');

        await FirebaseConfig.createUserDocument(user.uid, {
          'email': user.email,
          'displayName': user.displayName,
          'photoURL': user.photoURL,
          'providerId': user.providerData.isNotEmpty
              ? user.providerData.first.providerId
              : 'microsoft.com',
          'lastSignInTime': DateTime.now().toIso8601String(),
        });

        print('Yeni kullanıcı dokümanları başarıyla oluşturuldu');
      } else {
        print('Mevcut kullanıcı, son giriş zamanı güncelleniyor...');

        await FirebaseConfig.updateUserData(user.uid, {
          'lastSignInTime': DateTime.now().toIso8601String(),
          'displayName': user.displayName,
          'photoURL': user.photoURL,
        });
      }

      print('Kullanıcı giriş işlemleri tamamlandı: ${user.email}');
    } catch (e) {
      print('Giriş sonrası işlemler sırasında hata: $e');
      // Hata olsa bile giriş başarılı olmuştur
    }
  }

  /// Redirect sonucunu kontrol et
  static Future<UserCredential?> getRedirectResult() async {
    try {
      print('Redirect sonucu kontrol ediliyor...');

      final result = await _auth.getRedirectResult();

      if (result.user != null) {
        print('Redirect ile giriş başarılı: ${result.user?.email}');
        await _handleSuccessfulSignIn(result.user!);
        return result;
      } else {
        print('Redirect sonucu yok');
        return null;
      }
    } catch (e) {
      print('Redirect sonucu hatası: $e');

      if (e.toString().contains('missing initial state') ||
          e.toString().contains('sessionStorage') ||
          e.toString().contains('invalid-api-key')) {
        print('Auth state hatası tespit edildi, temizleniyor...');
        await _clearAuthState();
      }
      return null;
    }
  }

  /// Auth state'i temizle
  static Future<void> _clearAuthState() async {
    try {
      print('Auth state temizleniyor...');

      if (_auth.currentUser != null) {
        try {
          await _auth.signOut();
        } catch (e) {
          print('Sign out hatası (normal olabilir): $e');
        }
      }
    } catch (e) {
      print('Auth state temizlenirken hata: $e');
    }
  }

  /// Kullanıcı dostu hata mesajları
  static void _throwUserFriendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'popup-blocked':
        throw Exception(
          'Pop-up bloklandı. Lütfen tarayıcı ayarlarınızdan pop-up\'ları etkinleştirin.',
        );
      case 'popup-closed-by-user':
        throw Exception('Giriş penceresi kapatıldı. Lütfen tekrar deneyin.');
      case 'cancelled-popup-request':
        throw Exception('Giriş işlemi iptal edildi.');
      case 'invalid-cert-hash':
        throw Exception(
          'Uygulama sertifikası hatası. Lütfen geliştirici ile iletişime geçin.',
        );
      case 'network-request-failed':
        throw Exception('İnternet bağlantısını kontrol edin.');
      case 'too-many-requests':
        throw Exception('Çok fazla deneme yapıldı. Lütfen biraz bekleyin.');
      case 'user-disabled':
        throw Exception('Bu hesap devre dışı bırakılmış.');
      case 'operation-not-allowed':
        throw Exception('Microsoft ile giriş etkinleştirilmemiş.');
      case 'web-storage-unsupported':
        throw Exception('Bu browser web storage\'ı desteklemiyor.');
      case 'unauthorized-domain':
        throw Exception('Bu domain yetkilendirilmemiş.');
      case 'invalid-api-key':
        throw Exception('Firebase yapılandırma hatası.');
      case 'app-not-authorized':
        throw Exception(
          'Uygulama Microsoft ile giriş için yetkilendirilmemiş.',
        );
      case 'invalid-oauth-provider':
        throw Exception('Microsoft OAuth provider yapılandırma hatası.');
      default:
        throw Exception('Giriş yapılamadı: ${e.message ?? e.code}');
    }
  }

  // Diğer metodlar...
  static Future<Map<String, dynamic>?> getUserInfo() async {
    try {
      final user = currentUser;
      if (user == null) return null;

      return {
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoURL': user.photoURL,
        'emailVerified': user.emailVerified,
        'creationTime': user.metadata.creationTime?.toIso8601String(),
        'lastSignInTime': user.metadata.lastSignInTime?.toIso8601String(),
        'providerId': user.providerData.isNotEmpty
            ? user.providerData.first.providerId
            : null,
      };
    } catch (e) {
      print('Kullanıcı bilgileri alınırken hata: $e');
      return null;
    }
  }

  static Future<void> signOut() async {
    try {
      // Çıkış yapmadan önce cache'i temizle
      try {
        TodoListService.clearCache();
      } catch (e) {
        print('Cache temizlenirken hata: $e');
      }

      await _auth.signOut();
      print('Başarıyla çıkış yapıldı');
    } catch (e) {
      print('Çıkış yapılırken hata: $e');
      throw Exception('Çıkış yapılamadı: $e');
    }
  }

  static bool get isSignedIn => currentUser != null;

  static String getInitials(String? displayName) {
    if (displayName == null || displayName.isEmpty) return 'U';

    final names = displayName.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    } else {
      return names[0][0].toUpperCase();
    }
  }

  /// Debug bilgileri
  static Future<void> printDebugInfo() async {
    print('=== AUTH DEBUG INFO ===');
    print('Current user: ${currentUser?.email}');
    print('Is signed in: $isSignedIn');
    print('Platform: ${kIsWeb ? "Web" : "Mobile"}');

    if (currentUser != null) {
      final userInfo = await getUserInfo();
      print('User info: $userInfo');

      final userExists = await FirebaseConfig.userDocumentExists(
        currentUser!.uid,
      );
      print('User document exists: $userExists');
    }
    print('========================');
  }
}
