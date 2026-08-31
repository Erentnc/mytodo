import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/theme_service.dart';

/// Tema modunu yönetir. Uygulama ilk açıldığında varsayılan olarak Sistem Teması (ThemeMode.system) gelir.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    // Firebase'den async yükle; yüklenene kadar ThemeMode.system kullanılır
    Future.microtask(_loadFromFirebase);
    return ThemeService.themeNotifier.value;
  }

  Future<void> _loadFromFirebase() async {
    await ThemeService.loadThemeFromFirebase();
    final loaded = ThemeService.themeNotifier.value;
    if (state != loaded) state = loaded;
  }

  /// Koyu/Açık temayı Firebase'e kaydeder ve state'i günceller.
  Future<void> setDark(bool isDark) async {
    final mode = isDark ? ThemeMode.dark : ThemeMode.light;
    await ThemeService.saveThemeModeToFirebase(mode);
    state = mode;
  }

  /// Sistem varsayılan temasını ayarlar ve kaydeder.
  Future<void> setSystem() async {
    await ThemeService.saveThemeModeToFirebase(ThemeMode.system);
    state = ThemeMode.system;
  }

  /// Belirtilen tema modunu ayarlar ve kaydeder.
  Future<void> setThemeMode(ThemeMode mode) async {
    await ThemeService.saveThemeModeToFirebase(mode);
    state = mode;
  }

  /// Mevcut temayı tersine çevirir.
  Future<void> toggle() async {
    await setDark(state != ThemeMode.dark);
  }
}
