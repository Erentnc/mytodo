// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/pages/task_detail_page.dart';
import 'package:mytodo/services/task_service.dart';

class TaskListWidget extends StatefulWidget {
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
  State<TaskListWidget> createState() => _TaskListWidgetState();
}

class _TaskListWidgetState extends State<TaskListWidget> {
  bool _isCompletedExpanded = false;

  @override
  Widget build(BuildContext context) {
    final uncompletedTasks = widget.tasks
        .where((task) => !task.isCompleted)
        .toList();
    final completedTasks = widget.tasks
        .where((task) => task.isCompleted)
        .toList();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final defaultTextColor = widget.backgroundColor != null
        ? Colors.white
        : (isDark ? Colors.white70 : Colors.black87);
    final defaultCounterBg = widget.backgroundColor != null
        ? Colors.black.withValues(alpha: 0.45)
        : (isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.grey.shade200);

    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 80),
      children: [
        // Aktif (Tamamlanmamış) Görevler
        ...uncompletedTasks.map(
          (task) => TaskTileWidget(
            task: task,
            checkColor: widget.checkColor,
            backgroundColor: widget.backgroundColor,
            showCategory: widget.showCategory,
            onTaskChanged: widget.onTaskChanged,
          ),
        ),

        // Tamamlananlar Bölümü (Tıklanabilir Başlık ve Ok)
        if (completedTasks.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 12.0, bottom: 6.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isCompletedExpanded = !_isCompletedExpanded;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: defaultCounterBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.backgroundColor != null
                            ? Colors.white.withValues(alpha: 0.15)
                            : theme.colorScheme.outline.withValues(alpha: 0.5),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedRotation(
                          turns: _isCompletedExpanded ? 0.25 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            color: defaultTextColor,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Tamamlandı ${completedTasks.length}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: defaultTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Tıklandığında açılan tamamlanmış görevler
          if (_isCompletedExpanded)
            ...completedTasks.map(
              (task) => TaskTileWidget(
                task: task,
                checkColor: widget.checkColor,
                backgroundColor: widget.backgroundColor,
                showCategory: widget.showCategory,
                onTaskChanged: widget.onTaskChanged,
              ),
            ),
        ],
      ],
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final defaultBg = task.isCompleted
        ? (isDark
              ? theme.colorScheme.surface.withValues(alpha: 0.4)
              : Colors.grey.shade100)
        : (isDark ? theme.colorScheme.surface : Colors.white);

    final effectiveBg = backgroundColor ?? defaultBg;
    final isBgDark = backgroundColor != null
        ? (effectiveBg.computeLuminance() < 0.45)
        : isDark;

    final defaultBorder = isDark
        ? theme.colorScheme.outline.withValues(
            alpha: task.isCompleted ? 0.3 : 0.6,
          )
        : (task.isCompleted ? Colors.grey.shade200 : theme.colorScheme.outline);

    final titleColor = task.isCompleted
        ? (isBgDark ? Colors.white54 : Colors.grey.shade400)
        : (isBgDark ? Colors.white : theme.colorScheme.onSurface);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: backgroundColor != null
              ? Colors.white.withValues(alpha: 0.15)
              : defaultBorder,
          width: 1,
        ),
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
            color: titleColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: _buildSubtitle(context, isBgDark),
        trailing: TaskTrailingWidget(task: task, onTaskChanged: onTaskChanged),
        onTap: () => _openTaskDetail(context, task),
      ),
    );
  }

  Widget? _buildSubtitle(BuildContext context, bool isBgDark) {
    final secondaryTextColor = isBgDark ? Colors.white70 : Colors.grey.shade600;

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
                color: secondaryTextColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _getCategoryDisplayName(task.category),
              style: TextStyle(
                fontSize: 12,
                color: isBgDark ? Colors.white70 : Colors.black87,
                fontWeight: FontWeight.w600,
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
          color: secondaryTextColor,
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveCheckColor = checkColor ?? theme.colorScheme.primary;

    // Dolgu rengine göre zıt tik rengi hesapla (Örn: Beyaz dolguya siyah tik, Koyu dolguya beyaz tik)
    final isColorBright = effectiveCheckColor.computeLuminance() > 0.5;
    final iconColor = isColorBright ? Colors.black87 : Colors.white;

    return GestureDetector(
      onTap: () => _toggleTaskCompletion(context, task),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: task.isCompleted
                ? effectiveCheckColor
                : (isDark ? Colors.grey.shade600 : Colors.grey.shade400),
            width: 2,
          ),
          color: task.isCompleted ? effectiveCheckColor : Colors.transparent,
        ),
        child: task.isCompleted
            ? Icon(Icons.check, size: 16, color: iconColor)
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
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final defaultTextColor =
        textColor ?? (isDark ? Colors.white70 : Colors.black87);
    final defaultBg =
        backgroundColor ??
        (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.shade200);

    return Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: defaultBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: defaultTextColor,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(
                'Tamamlandı $completedCount',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: defaultTextColor,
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
class TaskAddModalWidget extends StatefulWidget {
  final String category;
  final String hintText;
  final Color? primaryColor;
  final bool isImportant;
  final DateTime? dueDate;

  const TaskAddModalWidget({
    super.key,
    required this.category,
    this.hintText = 'Yeni görev ekle...',
    this.primaryColor,
    this.isImportant = false,
    this.dueDate,
  });

  static void show(
    BuildContext context, {
    required String category,
    String hintText = 'Yeni görev ekle...',
    Color? primaryColor,
    bool isImportant = false,
    DateTime? dueDate,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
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
  State<TaskAddModalWidget> createState() => _TaskAddModalWidgetState();
}

class _TaskAddModalWidgetState extends State<TaskAddModalWidget> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  late bool _isImportant;
  DateTime? _selectedDueDate;
  bool _showNoteField = false;

  @override
  void initState() {
    super.initState();
    _isImportant = widget.isImportant || widget.category == 'onemli';
    _selectedDueDate = widget.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = widget.primaryColor ?? theme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 10,
        left: 18,
        right: 18,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Kategori Rozeti & Başlık
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getCategoryIcon(widget.category),
                      size: 14,
                      color: accentColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _getCategoryTitle(widget.category),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (_selectedDueDate != null)
                GestureDetector(
                  onTap: () => setState(() => _selectedDueDate = null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF24242A)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: accentColor.withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          size: 13,
                          color: accentColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDateShort(_selectedDueDate!),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.close_rounded, size: 12, color: accentColor),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          // Görev Başlığı Input Alanı
          TextField(
            controller: _titleController,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: TextStyle(
                color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                fontSize: 15,
                fontWeight: FontWeight.normal,
              ),
              filled: true,
              fillColor: isDark
                  ? const Color(0xFF24242A)
                  : Colors.grey.shade100,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: accentColor, width: 2),
              ),
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (value) => _saveTask(),
          ),

          // Opsiyonel Not Alanı (Açıldığında)
          if (_showNoteField) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              maxLines: 2,
              style: TextStyle(
                fontSize: 14,
                color: theme.colorScheme.onSurface,
              ),
              decoration: InputDecoration(
                hintText: 'Açıklama veya not ekleyin...',
                hintStyle: TextStyle(
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                  fontSize: 13,
                ),
                filled: true,
                fillColor: isDark
                    ? const Color(0xFF1E1E22)
                    : Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: isDark
                        ? const Color(0xFF323238)
                        : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accentColor, width: 1.5),
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Araç Çubuğu (Hızlı Nitelikler & Kaydet Butonu)
          Row(
            children: [
              // Tarih Ekle
              _buildToolButton(
                icon: Icons.calendar_today_rounded,
                isActive: _selectedDueDate != null,
                activeColor: accentColor,
                tooltip: 'Son Tarih Belirle',
                onTap: _pickDueDate,
              ),
              const SizedBox(width: 8),

              // Önemli Yıldız
              _buildToolButton(
                icon: _isImportant
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                isActive: _isImportant,
                activeColor: Colors.amber.shade600,
                tooltip: 'Önemli Olarak İşaretle',
                onTap: () {
                  setState(() {
                    _isImportant = !_isImportant;
                  });
                },
              ),
              const SizedBox(width: 8),

              // Not Ekle/Kaldır Butonu
              _buildToolButton(
                icon: Icons.notes_rounded,
                isActive: _showNoteField || _noteController.text.isNotEmpty,
                activeColor: Colors.indigoAccent,
                tooltip: 'Not Ekle',
                onTap: () {
                  setState(() {
                    _showNoteField = !_showNoteField;
                  });
                },
              ),

              const Spacer(),

              // Kaydet / Ekle Butonu
              GestureDetector(
                onTap: _saveTask,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.arrow_upward_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Ekle',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required bool isActive,
    required Color activeColor,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isActive
                ? activeColor.withValues(alpha: 0.15)
                : (isDark ? const Color(0xFF24242A) : Colors.grey.shade100),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isActive ? activeColor : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Icon(
            icon,
            size: 19,
            color: isActive
                ? activeColor
                : (isDark ? Colors.grey.shade400 : Colors.grey.shade600),
          ),
        ),
      ),
    );
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365 * 3)),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: widget.primaryColor ?? theme.colorScheme.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  Future<void> _saveTask() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Görev başlığı boş olamaz')));
      return;
    }

    try {
      final newTask = TaskService.createNewTask(
        title: title,
        description: _noteController.text.trim(),
        category: widget.category,
        isImportant: _isImportant,
        dueDate: _selectedDueDate,
      );

      await TaskService.addTask(newTask);
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Görev eklenirken hata oluştu: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Görev eklenirken bir hata oluştu'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'gunum':
        return Icons.wb_sunny_rounded;
      case 'onemli':
        return Icons.star_rounded;
      case 'planlanan':
        return Icons.calendar_month_rounded;
      case 'gorevler':
        return Icons.task_alt_rounded;
      default:
        return Icons.list_alt_rounded;
    }
  }

  String _getCategoryTitle(String category) {
    switch (category.toLowerCase()) {
      case 'gunum':
        return 'Günüm';
      case 'onemli':
        return 'Önemli';
      case 'planlanan':
        return 'Planlanan';
      case 'gorevler':
        return 'Görevler';
      default:
        return category;
    }
  }

  String _formatDateShort(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) return 'Bugün';
    if (checkDate == tomorrow) return 'Yarın';
    return '${date.day}.${date.month}.${date.year}';
  }
}

class PlannedTaskAddModalWidget extends StatelessWidget {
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
    TaskAddModalWidget.show(
      context,
      category: category,
      primaryColor: primaryColor,
      dueDate: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TaskAddModalWidget(
      category: category,
      primaryColor: primaryColor,
      dueDate: DateTime.now(),
    );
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
  final Color? backgroundColor;
  final Color? iconColor;

  const CustomFloatingActionButton({
    super.key,
    required this.onPressed,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBg = backgroundColor ?? theme.colorScheme.primary;
    final effectiveIconColor =
        iconColor ??
        (effectiveBg.computeLuminance() > 0.5 ? Colors.black87 : Colors.white);

    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: effectiveBg,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : effectiveBg).withValues(
              alpha: 0.35,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          Icons.add_rounded,
          size: 30,
          color: effectiveIconColor.withValues(
            alpha: 0.75,
          ), // Yüzde 75 şeffaflık
        ),
        onPressed: onPressed,
      ),
    );
  }
}
