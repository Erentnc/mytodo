import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/background_theme_dialog.dart';

/// Sayfa bazlı arka plan yönetimini kapsülleyen mixin.
///
/// Kullanım:
/// ```dart
/// class _MyPageState extends ConsumerState<MyPage>
///     with BackgroundMixin<MyPage> {
///   @override
///   String get backgroundFieldName => 'backgroundImage_mypage';
///
///   @override
///   Color get themeDialogPrimaryColor => Colors.indigoAccent;
/// }
/// ```
mixin BackgroundMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Firestore dökümanındaki alan adı (ör. 'backgroundImage_gorevler').
  String get backgroundFieldName;

  /// Arka plan teması dialog'unda kullanılacak renk.
  Color get themeDialogPrimaryColor;

  /// Uygulama başlangıcında gösterilecek varsayılan asset görseli (opsiyonel).
  String? get defaultAssetBackground => null;

  // ----- Yerel durum -----
  String? currentBackgroundImage;
  File? customBackgroundImage;

  /// Herhangi bir arka plan görseli seçilmiş mi?
  bool get hasBackground =>
      customBackgroundImage != null || currentBackgroundImage != null;

  // ----- Firebase İşlemleri -----

  /// Firestore'dan arka plan görselini yükler ve state'i günceller.
  Future<void> loadBackground() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() => currentBackgroundImage = defaultAssetBackground);
      }
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final path = doc.data()?[backgroundFieldName] as String?;

      if (!mounted) return;
      setState(() => _applyBackgroundPath(path));
    } catch (_) {
      if (mounted) {
        setState(() => currentBackgroundImage = defaultAssetBackground);
      }
    }
  }

  /// Seçilen arka planı Firestore'a kaydeder.
  Future<void> _saveBackgroundToFirestore(String path) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .set({backgroundFieldName: path}, SetOptions(merge: true));
  }

  /// Arka planı Firestore'dan siler.
  Future<void> _clearBackgroundFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .update({backgroundFieldName: FieldValue.delete()});
  }

  // ----- UI Yardımcıları -----

  /// Arka planı gösterecek widget'ı oluşturur.
  Widget buildBackgroundWidget() {
    if (customBackgroundImage != null) {
      return Image.file(customBackgroundImage!, fit: BoxFit.cover);
    } else if (currentBackgroundImage != null) {
      return Image.asset(currentBackgroundImage!, fit: BoxFit.cover);
    }
    return const SizedBox.shrink();
  }

  /// Arka plan seçim dialog'unu gösterir.
  void showBackgroundThemeDialog(BuildContext context) {
    BackgroundThemeDialog.show(
      context: context,
      currentBackgroundImage: currentBackgroundImage ?? '',
      primaryColor: themeDialogPrimaryColor,
      onBackgroundChanged: (String? path) async {
        if (mounted) setState(() => _applyBackgroundPath(path));
        if (path != null) {
          await _saveBackgroundToFirestore(path);
        } else {
          await _clearBackgroundFromFirestore();
        }
      },
    );
  }

  // ----- Özel Yardımcılar -----

  void _applyBackgroundPath(String? path) {
    if (path == null) {
      currentBackgroundImage = defaultAssetBackground;
      customBackgroundImage = null;
    } else if (path.startsWith('/')) {
      customBackgroundImage = File(path);
      currentBackgroundImage = defaultAssetBackground;
    } else {
      currentBackgroundImage = path;
      customBackgroundImage = null;
    }
  }
}
