// theme_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ThemeService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Tema durumunu dinlemek için ValueNotifier (Varsayılan olarak ThemeMode.system)
  static ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.system);

  // Tema ayarını Firebase'den yükle
  static Future<void> loadThemeFromFirebase() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('theme')
          .get();

      if (doc.exists) {
        final themeData = doc.data() as Map<String, dynamic>;
        final modeStr = themeData['themeMode'] as String?;

        if (modeStr != null) {
          switch (modeStr) {
            case 'dark':
              themeNotifier.value = ThemeMode.dark;
            case 'light':
              themeNotifier.value = ThemeMode.light;
            case 'system':
            default:
              themeNotifier.value = ThemeMode.system;
          }
        } else if (themeData.containsKey('isDark')) {
          final isDark = themeData['isDark'] as bool;
          themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
        }
      }
    } catch (e) {
      debugPrint('Tema yüklenirken hata: $e');
    }
  }

  // Tema ayarını Firebase'e kaydet (ThemeMode destekli)
  static Future<void> saveThemeModeToFirebase(ThemeMode mode) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final modeStr = switch (mode) {
          ThemeMode.dark => 'dark',
          ThemeMode.light => 'light',
          ThemeMode.system => 'system',
        };

        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('settings')
            .doc('theme')
            .set({
          'themeMode': modeStr,
          'isDark': mode == ThemeMode.dark,
          'lastUpdated': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      themeNotifier.value = mode;
    } catch (e) {
      debugPrint('Tema kaydedilirken hata: $e');
      throw Exception('Tema ayarı kaydedilemedi');
    }
  }

  // Geriye uyumluluk için bool fonksiyonu
  static Future<void> saveThemeToFirebase(bool isDark) async {
    await saveThemeModeToFirebase(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  // Tema değiştir
  static Future<void> toggleTheme() async {
    final isDark = themeNotifier.value == ThemeMode.dark;
    await saveThemeToFirebase(!isDark);
  }

  // Mevcut tema durumunu al
  static bool get isDarkMode => themeNotifier.value == ThemeMode.dark;

  // Tema stream'i
  static Stream<ThemeMode> get themeStream => Stream.fromFuture(
        Future(() async {
          await loadThemeFromFirebase();
          return themeNotifier.value;
        }),
      );
}