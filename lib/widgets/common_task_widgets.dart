// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/pages/task_detail_page.dart';

class TaskListWidget extends StatelessWidget {
  final List<Task> tasks;
  final Color? checkColor;
  final Color? backgroundColor;
  final bool showCategory;
  final VoidCallback? onTaskChanged;

  const TaskListWidget({
    super.key,
    required this.tasks,
    this.checkColor,
    this.backgroundColor,
    this.showCategory = false,
    this.onTaskChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(top: 16, bottom: 80),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskTileWidget(
          task: task,
          checkColor: checkColor,
          backgroundColor: backgroundColor,
          showCategory: showCategory,
          onTaskChanged: onTaskChanged,
        );
      },
    );
  }
}

// Planlanan görevler için özel liste widget'ı
class PlannedTaskListWidget extends StatelessWidget {
  final List<Task> tasks;
  final Color checkColor;
  final VoidCallback? onTaskChanged;

  const PlannedTaskListWidget({
    super.key,
    required this.tasks,
    required this.checkColor,
    this.onTaskChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.event_available,
        message: 'Son tarihleri\n olan görevler burada\n görüntülenir.',
        color: checkColor,
      );
    }

    return TaskListWidget(
      tasks: tasks,
      checkColor: checkColor,
      onTaskChanged: onTaskChanged,
    );
  }
}

// Tek görev tile widget'ı
class TaskTileWidget extends StatelessWidget {
  final Task task;
  final Color? checkColor;
  final Color? backgroundColor;
  final bool showCategory;
  final VoidCallback? onTaskChanged;

  const TaskTileWidget({
    super.key,
    required this.task,
    this.checkColor,
    this.backgroundColor,
    this.showCategory = false,
    this.onTaskChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color:
            backgroundColor ??
            (task.isCompleted
                ? Colors.grey.withOpacity(0.1)
                : Colors.blueGrey.withOpacity(0.7)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: TaskCheckboxWidget(
          task: task,
          checkColor: checkColor,
          onTaskChanged: onTaskChanged,
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? Colors.grey : null,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: _buildSubtitle(),
        trailing: TaskTrailingWidget(task: task, onTaskChanged: onTaskChanged),
        onTap: () => _openTaskDetail(context, task),
      ),
    );
  }

  Widget? _buildSubtitle() {
    if (showCategory && task.category != 'onemli') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (task.description.isNotEmpty)
            Text(
              task.description,
              style: TextStyle(
                decoration: task.isCompleted
                    ? TextDecoration.lineThrough
                    : null,
                color: Colors.grey.shade300,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              _getCategoryDisplayName(task.category),
              style: TextStyle(
                fontSize: 12,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    } else if (task.description.isNotEmpty) {
      return Text(
        task.description,
        style: TextStyle(
          decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          color: Colors.grey,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return null;
  }

  String _getCategoryDisplayName(String category) {
    switch (category) {
      case 'gorevler':
        return 'Görevler';
      case 'gunum':
        return 'Günüm';
      case 'planlanan':
        return 'Planlanan';

      default:
        return category;
    }
  }

  Future<void> _openTaskDetail(BuildContext context, Task task) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskDetailPage(task: task)),
    );
    onTaskChanged?.call();
  }
}

class TaskCheckboxWidget extends StatelessWidget {
  final Task task;
  final Color? checkColor;
  final VoidCallback? onTaskChanged;

  const TaskCheckboxWidget({
    super.key,
    required this.task,
    this.checkColor,
    this.onTaskChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _toggleTaskCompletion(context, task),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: task.isCompleted
                ? (checkColor ?? Colors.indigoAccent)
                : Colors.grey,
            width: 2,
          ),
          color: task.isCompleted
              ? (checkColor ?? Colors.indigoAccent)
              : Colors.transparent,
        ),
        child: task.isCompleted
            ? Icon(Icons.check, size: 16, color: Colors.white)
            : null,
      ),
    );
  }

  Future<void> _toggleTaskCompletion(BuildContext context, Task task) async {
    try {
      await TaskService.toggleTaskCompletion(task.id);
      onTaskChanged?.call();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Görev durumu güncellenirken hata oluştu')),
      );
    }
  }
}

class TaskTrailingWidget extends StatelessWidget {
  final Task task;
  final VoidCallback? onTaskChanged;

  const TaskTrailingWidget({super.key, required this.task, this.onTaskChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _toggleTaskImportance(context, task),
          child: Icon(
            task.isImportant ? Icons.star : Icons.star_border,
            color: task.isImportant ? Colors.amber : Colors.grey,
            size: 22,
          ),
        ),
      ],
    );
  }

  Future<void> _toggleTaskImportance(BuildContext context, Task task) async {
    try {
      await TaskService.toggleTaskImportance(task.id);
      onTaskChanged?.call();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Görev önemi güncellenirken hata oluştu')),
      );
    }
  }
}

class CompletedTasksCounterWidget extends StatelessWidget {
  final List<Task> tasks;
  final Color? backgroundColor;
  final Color? textColor;

  const CompletedTasksCounterWidget({
    super.key,
    required this.tasks,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final completedCount = tasks.where((task) => task.isCompleted).length;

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
            color: backgroundColor ?? Colors.grey.withOpacity(0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.black.withOpacity(0.4), width: 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: textColor ?? Colors.white,
                size: 20,
              ),
              SizedBox(width: 6),
              Text(
                'Tamamlandı $completedCount',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor ?? Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Görev ekleme modal widget'ı
class TaskAddModalWidget extends StatelessWidget {
  final String category;
  final String hintText;
  final Color? primaryColor;
  final bool isImportant;
  final DateTime? dueDate;

  const TaskAddModalWidget({
    super.key,
    required this.category,
    this.hintText = 'Görev ekle',
    this.primaryColor,
    this.isImportant = false,
    this.dueDate,
  });

  static void show(
    BuildContext context, {
    required String category,
    String hintText = 'Görev ekle',
    Color? primaryColor,
    bool isImportant = false,
    DateTime? dueDate,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: category == 'gunum' ? Colors.transparent : null,
      builder: (context) => TaskAddModalWidget(
        category: category,
        hintText: hintText,
        primaryColor: primaryColor,
        isImportant: isImportant,
        dueDate: dueDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController titleController = TextEditingController();
    final bool isDarkTheme = category == 'gunum';

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 16,
        left: 16,
        right: 16,
      ),
      decoration: isDarkTheme
          ? BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDarkTheme)
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: titleController,
                    style: TextStyle(fontSize: 16, color: Colors.white),
                    decoration: InputDecoration(
                      hintText: hintText,
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.black54, width: 2),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    autofocus: true,
                    onSubmitted: (value) =>
                        _saveTask(context, titleController.text.trim()),
                  ),
                ),
                SizedBox(width: 12),
                IconButton(
                  onPressed: () {
                    _saveTask(context, titleController.text.trim());
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.arrow_circle_up_outlined, size: 30),
                  color: Colors.grey,
                ),
              ],
            )
          else
            Column(
              children: [
                TextField(
                  controller: titleController,
                  style: TextStyle(fontSize: 16),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                    focusedBorder: primaryColor != null
                        ? OutlineInputBorder(
                            borderSide: BorderSide(color: primaryColor!),
                          )
                        : null,
                  ),
                  autofocus: true,
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'İptal',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        _saveTask(context, titleController.text.trim());
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor ?? Colors.indigoAccent,
                      ),
                      child: Text(
                        'Kaydet',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _saveTask(BuildContext context, String title) async {
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Görev başlığı boş olamaz')));
      return;
    }

    try {
      final newTask = TaskService.createNewTask(
        title: title,
        description: '',
        category: category,
        isImportant: isImportant,
        dueDate: dueDate,
      );

      await TaskService.addTask(newTask);
      Navigator.pop(context);
    } catch (e) {
      print('Görev eklenirken hata oluştu: $e');
    }
  }
}

class PlannedTaskAddModalWidget extends StatefulWidget {
  final String category;
  final Color primaryColor;

  const PlannedTaskAddModalWidget({
    super.key,
    required this.category,
    required this.primaryColor,
  });

  static void show(
    BuildContext context, {
    required String category,
    required Color primaryColor,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => PlannedTaskAddModalWidget(
        category: category,
        primaryColor: primaryColor,
      ),
    );
  }

  @override
  State<PlannedTaskAddModalWidget> createState() =>
      _PlannedTaskAddModalWidgetState();
}

class _PlannedTaskAddModalWidgetState extends State<PlannedTaskAddModalWidget> {
  final TextEditingController titleController = TextEditingController();
  DateTime? selectedDate;

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 16,
        left: 16,
        right: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: titleController,
            style: TextStyle(fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Görev ekle',
              hintStyle: TextStyle(color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: widget.primaryColor, width: 2),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            autofocus: true,
          ),
          SizedBox(height: 16),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: widget.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: _selectDate,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        selectedDate != null
                            ? _formatDate(selectedDate!)
                            : 'Tarih seç',
                        style: TextStyle(
                          color: selectedDate != null
                              ? Colors.white
                              : Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                if (selectedDate != null)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedDate = null;
                      });
                    },
                    child: Icon(
                      Icons.clear,
                      color: Colors.grey.shade600,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),

          SizedBox(height: 24),

          // Butonlar
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'İptal',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
              SizedBox(width: 12),
              ElevatedButton(
                onPressed: () {
                  _saveTask();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Kaydet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: widget.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> _saveTask() async {
    final String title = titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Görev başlığı boş olamaz'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lütfen bir tarih seçin'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final newTask = TaskService.createNewTask(
        title: title,
        description: '',
        category: widget.category,
        isImportant: false,
        dueDate: selectedDate,
      );

      await TaskService.addTask(newTask);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      print('Görev eklenirken hata oluştu: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Görev eklenirken bir hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String message;
  final Color color;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.message,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: color),
          SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 18, color: color),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class CustomFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color iconColor;

  const CustomFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.backgroundColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: IconButton(
        icon: Icon(Icons.add, size: 30),
        color: iconColor,
        onPressed: onPressed,
      ),
    );
  }
}
