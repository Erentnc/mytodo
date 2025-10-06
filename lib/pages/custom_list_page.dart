// ignore_for_file: deprecated_member_use, use_build_context_synchronously, avoid_print

import 'package:flutter/material.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/pages/task_detail_page.dart';
import 'package:mytodo/models/todo_list_model.dart';
import 'package:mytodo/services/todo_list_service.dart';
import 'dart:io';

class CustomListPage extends StatefulWidget {
  final CustomList customList;

  const CustomListPage({super.key, required this.customList});

  @override
  State<CustomListPage> createState() => _CustomListPageState();
}

class _CustomListPageState extends State<CustomListPage> {
  final TextEditingController _taskController = TextEditingController();

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  int _getCompletedTasksCount(List<Task> tasks) {
    return tasks.where((task) => task.isCompleted).length;
  }

  Widget _buildCompletedTasksCounter(List<Task> tasks) {
    final completedCount = _getCompletedTasksCount(tasks);

    if (completedCount == 0) {
      return SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.black.withOpacity(0.4), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 20,
              ),
              SizedBox(width: 6),
              Text(
                'Tamamlandı $completedCount',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackground() {
    if (widget.customList.backgroundImage != null) {
      if (widget.customList.backgroundImage!.startsWith('/')) {
        return Image.file(
          File(widget.customList.backgroundImage!),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.customList.color.withOpacity(0.8),
                    widget.customList.color.withOpacity(0.4),
                  ],
                ),
              ),
            );
          },
        );
      } else {
        return Image.asset(
          widget.customList.backgroundImage!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.customList.color.withOpacity(0.8),
                    widget.customList.color.withOpacity(0.4),
                  ],
                ),
              ),
            );
          },
        );
      }
    } else {
      // Arka plan fotoğrafı yoksa gradient göster
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              widget.customList.color.withOpacity(0.8),
              widget.customList.color.withOpacity(0.4),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'delete') {
                _showDeleteConfirmationDialog();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Listeyi Sil', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          // Arka plan
          Positioned.fill(child: _buildBackground()),
          Column(
            children: [
              SizedBox(height: 85),
              ListTile(
                title: Text(
                  widget.customList.title,
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 3,
                        color: Colors.black.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 16),
                  child: StreamBuilder<List<Task>>(
                    stream: TaskService.listenToTasksByCategory(
                      widget.customList.title.toLowerCase(),
                    ),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            'Hata: ${snapshot.error}',
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }

                      final tasks = snapshot.data ?? [];

                      return Column(
                        children: [
                          _buildCompletedTasksCounter(tasks),
                          Expanded(
                            child: tasks.isEmpty
                                ? Center()
                                : ListView.builder(
                                    padding: EdgeInsets.only(
                                      top: 16,
                                      bottom: 80,
                                    ),
                                    itemCount: tasks.length,
                                    itemBuilder: (context, index) {
                                      final task = tasks[index];
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 12),
                                        decoration: BoxDecoration(
                                          color: Colors.black87,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: ListTile(
                                          leading: GestureDetector(
                                            onTap: () =>
                                                _toggleTaskCompletion(task),
                                            child: Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: task.isCompleted
                                                      ? widget.customList.color
                                                      : Colors.grey.shade800,
                                                  width: 2,
                                                ),
                                                color: task.isCompleted
                                                    ? widget.customList.color
                                                    : Colors.transparent,
                                              ),
                                              child: task.isCompleted
                                                  ? Icon(
                                                      Icons.check,
                                                      size: 16,
                                                      color: Colors.white,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                          title: Text(
                                            task.title,
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                              decoration: task.isCompleted
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          subtitle: task.description.isNotEmpty
                                              ? Text(
                                                  task.description,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.grey[600],
                                                    decoration: task.isCompleted
                                                        ? TextDecoration
                                                              .lineThrough
                                                        : null,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                )
                                              : null,
                                          trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (task.dueDate != null)
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    right: 8,
                                                  ),
                                                  child: Icon(
                                                    Icons.schedule,
                                                    size: 16,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                              GestureDetector(
                                                onTap: () =>
                                                    _toggleTaskImportance(task),
                                                child: Icon(
                                                  task.isImportant
                                                      ? Icons.star
                                                      : Icons.star_border,
                                                  color: task.isImportant
                                                      ? Colors.amber
                                                      : Colors.grey,
                                                  size: 20,
                                                ),
                                              ),
                                            ],
                                          ),
                                          onTap: () => _openTaskDetail(task),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(color: Colors.black, shape: BoxShape.circle),
        child: IconButton(
          icon: Icon(Icons.add, size: 30),
          color: Colors.white54,
          onPressed: () {
            _addTask(context);
          },
        ),
      ),
    );
  }

  Future<void> _openTaskDetail(Task task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskDetailPage(task: task)),
    );
  }

  void _addTask(BuildContext context) {
    _taskController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 16,
            left: 16,
            right: 16,
          ),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      style: TextStyle(fontSize: 16, color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Görev ekle',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        border: OutlineInputBorder(),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Colors.black54,
                            width: 2,
                          ),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      autofocus: true,
                      onSubmitted: (value) => _saveTask(),
                    ),
                  ),
                  SizedBox(width: 12),
                  IconButton(
                    onPressed: _saveTask,
                    icon: Icon(Icons.arrow_circle_up_outlined, size: 30),
                    color: Colors.grey,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveTask() async {
    if (_taskController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Görev başlığı boş olamaz')));
      return;
    }

    try {
      final newTask = TaskService.createNewTask(
        title: _taskController.text.trim(),
        description: '',
        category: widget.customList.title.toLowerCase(),
      );

      await TaskService.addTask(newTask);
      Navigator.pop(context);
    } catch (e) {
      print('Görev eklenirken hata oluştu: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Görev eklenirken bir hata oluştu')),
      );
    }
  }

  Future<void> _toggleTaskCompletion(Task task) async {
    try {
      await TaskService.toggleTaskCompletion(task.id);
    } catch (e) {
      print('Görev durumu güncellenirken hata oluştu: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Görev durumu güncellenirken bir hata oluştu')),
      );
    }
  }

  Future<void> _toggleTaskImportance(Task task) async {
    try {
      await TaskService.toggleTaskImportance(task.id);
    } catch (e) {
      print('Görev önemi güncellenirken hata oluştu: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Görev önemi güncellenirken bir hata oluştu')),
      );
    }
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Listeyi Sil'),
        content: Text(
          '${widget.customList.title} listesini silmek istediğinizden emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('İPTAL', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Dialog'u kapat
              await _deleteCustomList();
            },
            child: Text('SİL', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteCustomList() async {
    try {
      // Önce tüm listeleri al
      final lists = await TodoListService.getAllLists();

      // Silinecek listeyi bul
      final listToDelete = lists.firstWhere(
        (model) =>
            model.title == widget.customList.title &&
            model.iconKey == widget.customList.iconKey &&
            model.colorValue == widget.customList.color.value,
        orElse: () => throw Exception('Liste bulunamadı'),
      );

      // Listeyi sil
      await TodoListService.deleteList(listToDelete.id);

      // Başarılı olursa ana sayfaya geri dön
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Liste başarıyla silindi')));
      }
    } catch (e) {
      print('Liste silinirken hata oluştu: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Liste silinirken bir hata oluştu')),
        );
      }
    }
  }
}
