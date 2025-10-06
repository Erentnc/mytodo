// ignore_for_file: deprecated_member_use, prefer_final_fields, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/services/task_service.dart';

class TaskDetailPage extends StatefulWidget {
  final Task task;

  const TaskDetailPage({super.key, required this.task});

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  late Task _task;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool _isTitleEditing = false;
  bool _isDescriptionEditing = false;
  FocusNode _titleFocusNode = FocusNode();
  FocusNode _descriptionFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _titleController.text = _task.title;
    _descriptionController.text = _task.description;

    // Focus listener'ları ekle
    _titleFocusNode.addListener(() {
      if (!_titleFocusNode.hasFocus && _isTitleEditing) {
        _saveTitleChanges();
      }
    });

    _descriptionFocusNode.addListener(() {
      if (!_descriptionFocusNode.hasFocus && _isDescriptionEditing) {
        _saveDescriptionChanges();
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _titleFocusNode.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text('Görev Detayı', style: TextStyle(color: Colors.white)),
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuSelection,
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Sil', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          physics: ClampingScrollPhysics(),
          child: Container(
            constraints: BoxConstraints(
              minHeight:
                  MediaQuery.of(context).size.height -
                  AppBar().preferredSize.height -
                  MediaQuery.of(context).padding.top,
            ),
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: _toggleCompletion,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _task.isCompleted
                                ? Colors.indigoAccent
                                : Colors.grey,
                            width: 2,
                          ),
                          color: _task.isCompleted
                              ? Colors.indigoAccent
                              : Colors.transparent,
                        ),
                        child: _task.isCompleted
                            ? Icon(Icons.check, size: 20, color: Colors.white)
                            : null,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(child: Container()),
                    GestureDetector(
                      onTap: _toggleImportance,
                      child: Icon(
                        _task.isImportant ? Icons.star : Icons.star_border,
                        color: _task.isImportant ? Colors.amber : Colors.grey,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isTitleEditing = true;
                    });
                    _titleFocusNode.requestFocus();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: _isTitleEditing
                          ? Border.all(color: Colors.indigoAccent, width: 2)
                          : null,
                    ),
                    child: _isTitleEditing
                        ? TextField(
                            controller: _titleController,
                            focusNode: _titleFocusNode,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              decoration: _task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Görevi yeniden adlandır',
                            ),
                            onSubmitted: (value) => _saveTitleChanges(),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _task.title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    decoration: _task.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.grey.shade400,
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 16),

                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isDescriptionEditing = true;
                    });
                    _descriptionFocusNode.requestFocus();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
                    constraints: BoxConstraints(
                      minHeight: 120, // Minimum yükseklik
                      maxHeight: _isDescriptionEditing ? 200 : double.infinity,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: _isDescriptionEditing
                          ? Border.all(color: Colors.indigoAccent, width: 2)
                          : null,
                    ),
                    child: _isDescriptionEditing
                        ? TextField(
                            controller: _descriptionController,
                            focusNode: _descriptionFocusNode,
                            style: TextStyle(
                              fontSize: 16,
                              decoration: _task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Not ekle',
                              contentPadding: EdgeInsets.zero,
                            ),
                            maxLines: null,
                            minLines: 1,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,

                            scrollPhysics: BouncingScrollPhysics(),
                            onSubmitted: null,
                          )
                        : SingleChildScrollView(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    _task.description.isEmpty
                                        ? 'Not ekle'
                                        : _task.description,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: _task.description.isEmpty
                                          ? Colors.grey
                                          : null,
                                      decoration:
                                          _task.isCompleted &&
                                              _task.description.isNotEmpty
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.edit,
                                  size: 16,
                                  color: Colors.grey.shade400,
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
                SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 18, color: Colors.grey),
                          SizedBox(width: 8),
                          Text(
                            'Oluşturulma Tarihi',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${_task.createdAt.day}/${_task.createdAt.month}/${_task.createdAt.year} - ${_task.createdAt.hour.toString().padLeft(2, '0')}:${_task.createdAt.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(fontSize: 16),
                      ),
                      if (_task.dueDate != null) ...[
                        SizedBox(height: 12),
                        Row(
                          children: [
                            Icon(Icons.event, size: 18, color: Colors.grey),
                            SizedBox(width: 8),
                            Text(
                              'Bitiş Tarihi',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${_task.dueDate!.day}/${_task.dueDate!.month}/${_task.dueDate!.year}',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ],
                  ),
                ),

                SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveTitleChanges() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Görev başlığı boş olamaz')));
      _titleController.text = _task.title;
      setState(() {
        _isTitleEditing = false;
      });
      return;
    }

    if (_titleController.text.trim() != _task.title) {
      try {
        _task.title = _titleController.text.trim();
        await TaskService.updateTask(_task);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Başlık güncellenirken bir hata oluştu')),
        );
        _titleController.text = _task.title;
      }
    }

    setState(() {
      _isTitleEditing = false;
    });
  }

  Future<void> _saveDescriptionChanges() async {
    if (_descriptionController.text.trim() != _task.description) {
      try {
        _task.description = _descriptionController.text.trim();
        if (!mounted) return;
        await TaskService.updateTask(_task);
      } catch (e) {
        if (!mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Açıklama güncellenirken bir hata oluştu')),
          );
          _descriptionController.text =
              _task.description; // Hata durumunda eski değeri geri yükle
        }
      }
    }

    setState(() {
      _isDescriptionEditing = false;
    });
  }

  Future<void> _toggleCompletion() async {
    try {
      await TaskService.toggleTaskCompletion(_task.id);
      if (!mounted) return;

      setState(() {
        _task.isCompleted = !_task.isCompleted;
      });
    } catch (e) {
      if (!mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Görev durumu güncellenirken bir hata oluştu'),
          ),
        );
      }
    }
  }

  Future<void> _toggleImportance() async {
    try {
      await TaskService.toggleTaskImportance(_task.id);
      setState(() {
        _task.isImportant = !_task.isImportant;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Görev önemi güncellenirken bir hata oluştu')),
      );
    }
  }

  void _handleMenuSelection(String value) {
    switch (value) {
      case 'delete':
        _deleteTask();
        break;
    }
  }

  Future<void> _deleteTask() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Görevi Sil'),
        content: Text('Bu görevi silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('İptal', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await TaskService.deleteTask(_task.id);
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Görev silindi')));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Görev silinirken bir hata oluştu')),
        );
      }
    }
  }
}
