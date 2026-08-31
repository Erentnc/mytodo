import 'package:flutter/material.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/models/todo_list_model.dart';
import 'package:mytodo/services/todo_list_service.dart';
import 'package:mytodo/widgets/common_task_widgets.dart';
import 'dart:io';

class CustomListPage extends StatefulWidget {
  final CustomList customList;

  const CustomListPage({super.key, required this.customList});

  @override
  State<CustomListPage> createState() => _CustomListPageState();
}

class _CustomListPageState extends State<CustomListPage> {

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
                    widget.customList.color.withValues(alpha: 0.8),
                    widget.customList.color.withValues(alpha: 0.4),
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
                    widget.customList.color.withValues(alpha: 0.8),
                    widget.customList.color.withValues(alpha: 0.4),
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
              widget.customList.color.withValues(alpha: 0.8),
              widget.customList.color.withValues(alpha: 0.4),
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
              const SizedBox(height: 85),
              ListTile(
                leading: Icon(
                  widget.customList.icon,
                  color: Colors.white,
                  size: 34,
                  shadows: [
                    Shadow(
                      offset: const Offset(1, 1),
                      blurRadius: 3,
                      color: Colors.black.withValues(alpha: 0.5),
                    ),
                  ],
                ),
                title: Text(
                  widget.customList.title,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: const Offset(1, 1),
                        blurRadius: 3,
                        color: Colors.black.withValues(alpha: 0.5),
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

                      if (tasks.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return TaskListWidget(
                        tasks: tasks,
                        checkColor: widget.customList.color,
                        backgroundColor: Colors.black.withValues(alpha: 0.55),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: CustomFloatingActionButton(
        onPressed: () => _addTask(context),
        backgroundColor: Colors.black.withValues(alpha: 0.65),
        iconColor: Colors.white,
      ),
    );
  }

  void _addTask(BuildContext context) {
    TaskAddModalWidget.show(
      context,
      category: widget.customList.title.toLowerCase(),
      primaryColor: widget.customList.color,
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Listeyi Sil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${widget.customList.title} listesini ve içindeki görevleri silmek istediğinizden emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'İptal',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context); // Dialog'u kapat
              await _deleteCustomList();
            },
            child: const Text('Sil', style: TextStyle(fontWeight: FontWeight.bold)),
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
            model.colorValue == widget.customList.color.toARGB32(),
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
      debugPrint('Liste silinirken hata oluştu: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Liste silinirken bir hata oluştu')),
        );
      }
    }
  }
}
