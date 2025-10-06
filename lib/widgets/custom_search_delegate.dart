import 'package:flutter/material.dart';
import 'package:mytodo/pages/task_detail_page.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class CustomSearchDelegate extends SearchDelegate {
  @override
  String get searchFieldLabel => 'Ara';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white70),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
          icon: Icon(Icons.clear, color: Colors.white),
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        close(context, null);
      },
      icon: Icon(Icons.arrow_back, color: Colors.white),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      return _buildEmptyState();
    }

    return FutureBuilder<List<Task>>(
      future: _searchTasks(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red),
                SizedBox(height: 16),
                Text(
                  'Arama sırasında bir hata oluştu',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        final tasks = snapshot.data ?? [];

        if (tasks.isEmpty) {
          return _buildNoResultsState();
        }

        return _buildTaskList(tasks, context);
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return _buildEmptyState();
    }

    return FutureBuilder<List<Task>>(
      future: _searchTasks(query),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        final tasks = snapshot.data ?? [];
        final limitedTasks = tasks
            .take(5)
            .toList(); // Önerilerde sadece 5 sonuç göster

        if (limitedTasks.isEmpty) {
          return _buildNoResultsState();
        }

        return _buildTaskList(limitedTasks, context, isPreview: true);
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 120, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Neyi bulmak istiyorsunuz?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Görevler, açıklamalar ve notlar içinde\narama yapabilirsiniz.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 120, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Sonuç bulunamadı',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            '"$query" için hiçbir görev bulunamadı.',
            style: TextStyle(fontSize: 16, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          Text(
            'Farklı kelimeler deneyin',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(
    List<Task> tasks,
    BuildContext context, {
    bool isPreview = false,
  }) {
    return ListView.builder(
      itemCount: tasks.length + (isPreview ? 1 : 0),
      itemBuilder: (context, index) {
        if (isPreview && index == tasks.length) {
          return ListTile(
            leading: Icon(Icons.search, color: Colors.blue),
            title: Text(
              'Tüm sonuçları göster (${tasks.length})',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              showResults(context);
            },
          );
        }

        final task = tasks[index];
        return _buildTaskTile(task, context);
      },
    );
  }

  Widget _buildTaskTile(Task task, BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      child: ListTile(
        leading: GestureDetector(
          onTap: () async {
            try {
              await TaskService.toggleTaskCompletion(task.id);
              showResults(context);
            } catch (e) {
              print('Görev durumu güncellenirken hata: $e');
            }
          },
          child: Icon(
            task.isCompleted
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: task.isCompleted ? Colors.green : Colors.grey,
            size: 24,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description.isNotEmpty)
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  decoration: task.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                  color: task.isCompleted ? Colors.grey : null,
                ),
              ),
            SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.folder_outlined, size: 14, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  _getCategoryDisplayName(task.category),
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                if (task.dueDate != null) ...[
                  SizedBox(width: 16),
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                  SizedBox(width: 4),
                  Text(
                    _formatDate(task.dueDate!),
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (task.isImportant)
              Icon(Icons.star, color: Colors.amber, size: 20),
            SizedBox(width: 8),
          ],
        ),
        onTap: () {
          _openTaskDetail(context, task);
        },
      ),
    );
  }

  Future<void> _openTaskDetail(BuildContext context, Task task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskDetailPage(task: task)),
    );
  }

  Future<List<Task>> _searchTasks(String searchQuery) async {
    try {
      final allTasks = await TaskService.getAllTasks();
      final query = searchQuery.toLowerCase().trim();

      if (query.isEmpty) {
        return [];
      }

      return allTasks.where((task) {
        final title = task.title.toLowerCase();
        final description = task.description.toLowerCase();
        final category = _getCategoryDisplayName(task.category).toLowerCase();

        return title.contains(query) ||
            description.contains(query) ||
            category.contains(query);
      }).toList();
    } catch (e) {
      print('Arama sırasında hata: $e');
      return [];
    }
  }

  String _getCategoryDisplayName(String category) {
    switch (category) {
      case 'gunum':
        return 'Günüm';
      case 'onemli':
        return 'Önemli';
      case 'planlanan':
        return 'Planlanan';
      case 'gorevler':
        return 'Görevler';
      default:
        return 'Diğer';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(Duration(days: 1));
    final taskDate = DateTime(date.year, date.month, date.day);

    if (taskDate == today) {
      return 'Bugün';
    } else if (taskDate == tomorrow) {
      return 'Yarın';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
