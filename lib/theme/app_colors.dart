import 'package:flutter/material.dart';

/// Uygulama genelinde kullanılan göz yormayan, modern ve dengeli renk paleti.
class AppColors {
  AppColors._();

  // ==========================================
  // AÇIK TEMA RENKLERİ (Light Theme Palette)
  // ==========================================
  static const Color lightBackground = Color(0xFFF8FAFC); // Slate 50 - yumuşak kirli beyaz
  static const Color lightSurface = Color(0xFFFFFFFF); // Saf beyaz kart yüzeyi
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9); // Slate 100
  static const Color lightBorder = Color(0xFFE2E8F0); // Slate 200

  static const Color lightPrimary = Color(0xFF0D9488); // Teal 600 - zengin ve profesyonel
  static const Color lightPrimaryContainer = Color(0xFFCCFBF1); // Teal 100
  static const Color lightOnPrimaryContainer = Color(0xFF115E59);

  static const Color lightTextPrimary = Color(0xFF0F172A); // Slate 900 - net ve okunabilir
  static const Color lightTextSecondary = Color(0xFF475569); // Slate 600
  static const Color lightTextMuted = Color(0xFF94A3B8); // Slate 400

  // ==========================================
  // KOYU TEMA RENKLERİ (Dark Theme Palette)
  // Şık, siyahımsı/antrasit derin gece tonları (OLED / Slate)
  // ==========================================
  static const Color darkBackground = Color(0xFF121214); // Siyahımsı derin antrasit arka plan
  static const Color darkSurface = Color(0xFF1E1E22); // Net ayrışan siyahımsı kart yüzeyi
  static const Color darkSurfaceVariant = Color(0xFF28282D); // Hafif açık yüzey
  static const Color darkBorder = Color(0xFF323238); // İnce zarif kart kenarlığı

  static const Color darkPrimary = Color(0xFF14B8A6); // Canlı Teal
  static const Color darkPrimaryContainer = Color(0xFF134E4A);
  static const Color darkOnPrimaryContainer = Color(0xFF5EEAD4);

  static const Color darkTextPrimary = Color(0xFFF5F5F7); // Yumuşak ve berrak beyaz
  static const Color darkTextSecondary = Color(0xFFA1A1AA); // Net gri alt başlıklar
  static const Color darkTextMuted = Color(0xFF71717A);

  // ==========================================
  // KATEGORİ RENK PALETİ (Category Palette)
  // ==========================================
  // Günüm (Gündüz / Güneş)
  static const Color gunumLight = Color(0xFF0284C7); // Sky 600
  static const Color gunumDark = Color(0xFF38BDF8); // Sky 400

  // Önemli (Yıldız / Vurgu)
  static const Color onemliLight = Color(0xFFE11D48); // Rose 600
  static const Color onemliDark = Color(0xFFFB7185); // Rose 400

  // Planlanan (Takvim)
  static const Color planlananLight = Color(0xFF0F766E); // Deep Teal 700 - açık temada yüksek kontrast ve net okunabilirlik
  static const Color planlananDark = Color(0xFF2DD4BF); // Teal 400

  // Görevler (Ana / Ev)
  static const Color gorevlerLight = Color(0xFF4F46E5); // Indigo 600
  static const Color gorevlerDark = Color(0xFF818CF8); // Indigo 400

  // ==========================================
  // DURUM RENKLERİ (Semantic Colors)
  // ==========================================
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color error = Color(0xFFEF4444); // Red 500
  static const Color info = Color(0xFF3B82F6); // Blue 500
}
