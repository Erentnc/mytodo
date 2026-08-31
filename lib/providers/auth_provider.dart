import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Firebase kimlik doğrulama akışını dinler.
/// Kullanıcı giriş/çıkış yaptığında tüm bağımlı provider'lar güncellenir.
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

/// Mevcut oturum açmış kullanıcıyı senkron olarak döner.
/// Henüz auth stream yüklenmemişse null döner.
final currentUserProvider = Provider<User?>((ref) {
  return switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
});

/// Kullanıcının oturum açıp açmadığını döner.
final isSignedInProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider) != null;
});
