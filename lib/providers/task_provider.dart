import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';
import 'auth_provider.dart';

/// Belirli bir kategorideki görevleri gerçek zamanlı dinler.
/// 'planlanan' kategorisi için son tarihi olan tüm görevleri dinler.
/// Auth değişince provider otomatik yeniden değerlendirilir.
final tasksByCategoryProvider =
    StreamProvider.family<List<Task>, String>((ref, category) {
  final user = switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (user == null) return Stream.value([]);
  if (category == 'planlanan') {
    return TaskService.listenToPlannedTasks();
  }
  return TaskService.listenToTasksByCategory(category);
});

/// Planlanan görevleri (son tarihi belirlenmiş tüm görevler) gerçek zamanlı dinler.
final plannedTasksProvider = StreamProvider<List<Task>>((ref) {
  final user = switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (user == null) return Stream.value([]);
  return TaskService.listenToPlannedTasks();
});

/// Önemli (yıldızlı) görevleri gerçek zamanlı dinler.
final importantTasksProvider = StreamProvider<List<Task>>((ref) {
  final user = switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (user == null) return Stream.value([]);
  return TaskService.listenToImportantTasks();
});

/// Bugünkü (son tarihi bugün olan) görevleri gerçek zamanlı dinler.
final todayTasksProvider = StreamProvider<List<Task>>((ref) {
  final user = switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (user == null) return Stream.value([]);
  return TaskService.listenToTodayTasks();
});

/// Tüm görevleri gerçek zamanlı dinler.
final allTasksProvider = StreamProvider<List<Task>>((ref) {
  final user = switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (user == null) return Stream.value([]);
  return TaskService.listenToAllTasks();
});
