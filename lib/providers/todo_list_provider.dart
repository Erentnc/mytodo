import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/todo_list_model.dart';
import '../services/todo_list_service.dart';
import 'auth_provider.dart';

/// Kullanıcının özel listelerini gerçek zamanlı dinler.
final todoListsProvider = StreamProvider<List<TodoListModel>>((ref) {
  final user = switch (ref.watch(authStateProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (user == null) return Stream.value([]);
  return TodoListService.listenToLists();
});

/// [todoListsProvider]'dan türetilmiş, UI için hazır [CustomList] listesi.
final customListsProvider = Provider<List<CustomList>>((ref) {
  final asyncLists = ref.watch(todoListsProvider);
  final lists = switch (asyncLists) {
    AsyncData(:final value) => value,
    _ => <TodoListModel>[],
  };
  return lists.map((m) => m.toCustomList()).toList();
});
