// theme_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ThemeService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Tema durumunu dinlemek için ValueNotifier
  static ValueNotifier<ThemeMode> themeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);
  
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
        final isDark = themeData['isDark'] ?? true;
        themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
      }
    } catch (e) {
      print('Tema yüklenirken hata: $e');
    }
  }
  
  // Tema ayarını Firebase'e kaydet
  static Future<void> saveThemeToFirebase(bool isDark) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;
      
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('settings')
          .doc('theme')
          .set({
        'isDark': isDark,
        'lastUpdated': FieldValue.serverTimestamp(),
      });
      
      themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
    } catch (e) {
      print('Tema kaydedilirken hata: $e');
      throw Exception('Tema ayarı kaydedilemedi');
    }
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
    })
  );
}