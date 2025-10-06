import 'package:flutter/material.dart';
import '../models/task_model.dart';

enum TaskSortOption { importance, dueDate, createdAt, alphabetical }

class TaskSortHelper {
  /// Görevleri belirtilen kritere göre sıralar
  static List<Task> sortTasks(
    List<Task> tasks,
    TaskSortOption sortOption,
    bool isDescending,
  ) {
    List<Task> sortedTasks = List.from(tasks);

    switch (sortOption) {
      case TaskSortOption.importance:
        sortedTasks.sort((a, b) {
          if (a.isImportant && !b.isImportant) return isDescending ? -1 : 1;
          if (!a.isImportant && b.isImportant) return isDescending ? 1 : -1;
     
          return isDescending
              ? b.createdAt.compareTo(a.createdAt)
              : a.createdAt.compareTo(b.createdAt);
        });
        break;

      case TaskSortOption.dueDate:
        sortedTasks.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) {
            return isDescending
                ? b.createdAt.compareTo(a.createdAt)
                : a.createdAt.compareTo(b.createdAt);
          }
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;

          return isDescending
              ? b.dueDate!.compareTo(a.dueDate!)
              : a.dueDate!.compareTo(b.dueDate!);
        });
        break;

      case TaskSortOption.createdAt:
        sortedTasks.sort((a, b) {
          return isDescending
              ? b.createdAt.compareTo(a.createdAt)
              : a.createdAt.compareTo(b.createdAt);
        });
        break;

      case TaskSortOption.alphabetical:
        sortedTasks.sort((a, b) {
          return isDescending
              ? b.title.toLowerCase().compareTo(a.title.toLowerCase())
              : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
        break;
    }

    return sortedTasks;
  }

  static String getSortOptionDescription(TaskSortOption option) {
    switch (option) {
      case TaskSortOption.importance:
        return 'Önem Derecesi';
      case TaskSortOption.dueDate:
        return 'Son Tarih';
      case TaskSortOption.createdAt:
        return 'Oluşturulma Tarihi';
      case TaskSortOption.alphabetical:
        return 'Alfabetik';
    }
  }

  static IconData getSortOptionIcon(TaskSortOption option) {
    switch (option) {
      case TaskSortOption.importance:
        return Icons.star;
      case TaskSortOption.dueDate:
        return Icons.calendar_today;
      case TaskSortOption.createdAt:
        return Icons.access_time;
      case TaskSortOption.alphabetical:
        return Icons.sort_by_alpha;
    }
  }

  /// Tüm sıralama seçeneklerini döndürür
  static List<TaskSortOption> getAllSortOptions() {
    return TaskSortOption.values;
  }

  /// Sıralama yönü açıklamasını döndürür
  static String getSortDirectionText(bool isDescending) {
    return isDescending ? 'Azalan' : 'Artan';
  }

  /// Varsayılan sıralama seçeneği
  static TaskSortOption get defaultSortOption => TaskSortOption.createdAt;

  /// Varsayılan sıralama yönü
  static bool get defaultSortDirection => true;

  static TaskSortOption? sortOptionFromString(String value) {
    switch (value.toLowerCase()) {
      case 'importance':
        return TaskSortOption.importance;
      case 'duedate':
        return TaskSortOption.dueDate;
      case 'createdat':
        return TaskSortOption.createdAt;
      case 'alphabetical':
        return TaskSortOption.alphabetical;
      default:
        return null;
    }
  }

  /// Enum'u string'e çevirir
  static String sortOptionToString(TaskSortOption option) {
    switch (option) {
      case TaskSortOption.importance:
        return 'importance';
      case TaskSortOption.dueDate:
        return 'duedate';
      case TaskSortOption.createdAt:
        return 'createdat';
      case TaskSortOption.alphabetical:
        return 'alphabetical';
    }
  }
}
