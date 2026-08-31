import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mytodo/helpers/task_sort_helper.dart';
import 'package:mytodo/mixins/background_mixin.dart';
import 'package:mytodo/mixins/share_print_mixin.dart';
import 'package:mytodo/providers/task_provider.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/theme/app_colors.dart';
import 'package:mytodo/widgets/common_task_widgets.dart';
import 'package:mytodo/widgets/custom_popup_menu.dart';
import 'package:mytodo/widgets/sort_dialog_widget.dart';

class Gunum extends ConsumerStatefulWidget {
  const Gunum({super.key});

  @override
  ConsumerState<Gunum> createState() => _GunumState();
}

class _GunumState extends ConsumerState<Gunum>
    with BackgroundMixin<Gunum>, SharePrintMixin<Gunum> {
  TaskSortOption currentSortOption = TaskSortHelper.defaultSortOption;
  bool isDescending = TaskSortHelper.defaultSortDirection;

  @override
  String get backgroundFieldName => 'backgroundImage_gunum';

  @override
  Color get themeDialogPrimaryColor => AppColors.gunumLight;

  @override
  String? get defaultAssetBackground => 'assets/images/tanri.jpg';

  @override
  void initState() {
    super.initState();
    loadBackground();
  }

  String _getTodayDateString() {
    final now = DateTime.now();
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
    ];
    const days = [
      'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe',
      'Cuma', 'Cumartesi', 'Pazar',
    ];
    return '${now.day} ${months[now.month - 1]} ${days[now.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(todayTasksProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final primaryAccent =
        isDark ? AppColors.gunumDark : AppColors.gunumLight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(
          color: hasBackground ? Colors.white : primaryAccent,
        ),
        actions: [
          CustomPopupMenu(
            pageName: 'gunum',
            iconColor: hasBackground ? Colors.white : primaryAccent,
            onSelected: _handlePopupMenuSelection,
          ),
        ],
      ),
      body: Stack(
        children: [
          if (hasBackground) ...[
            Positioned.fill(child: buildBackgroundWidget()),
            Positioned.fill(
              child: Container(
                color: Colors.black.withValues(alpha: 0.3),
              ),
            ),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 90),
              ListTile(
                title: Text(
                  'Günüm',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: hasBackground
                        ? Colors.white
                        : primaryAccent,
                    shadows: hasBackground
                        ? [
                            Shadow(
                              offset: const Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ]
                        : null,
                  ),
                ),
                subtitle: Text(
                  _getTodayDateString(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: hasBackground
                        ? Colors.white70
                        : theme.colorScheme.onSurfaceVariant,
                    shadows: hasBackground
                        ? [
                            Shadow(
                              offset: const Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: tasksAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(
                    child: Text(
                      'Hata oluştu: $e',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                  data: (tasks) {
                    final sorted = TaskSortHelper.sortTasks(
                      tasks,
                      currentSortOption,
                      isDescending,
                    );
                    if (sorted.isEmpty) {
                      return EmptyStateWidget(
                        icon: Icons.wb_sunny_outlined,
                        message:
                            'Bugün için planlanan\ngörevler burada\ngörüntülenir.',
                        color: hasBackground
                            ? Colors.white
                            : primaryAccent,
                      );
                    }
                    return TaskListWidget(
                      tasks: sorted,
                      checkColor: primaryAccent,
                      backgroundColor: hasBackground
                          ? Colors.black.withValues(alpha: 0.55)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: CustomFloatingActionButton(
        onPressed: () => _addTask(context),
        backgroundColor:
            hasBackground ? Colors.black.withValues(alpha: 0.65) : primaryAccent,
        iconColor: Colors.white,
      ),
    );
  }

  void _handlePopupMenuSelection(String value) {
    switch (value) {
      case 'sirala':
        _showSortDialog();
      case 'tema':
        showBackgroundThemeDialog(context);
      case 'gonder':
        _shareTodayTasks();
      case 'yazdir':
        _printTodayTasks();
    }
  }

  void _showSortDialog() {
    SortDialogWidget.show(
      context: context,
      currentSortOption: currentSortOption,
      isDescending: isDescending,
      primaryColor: AppColors.gunumLight,
      onSortChanged: (option, desc) {
        setState(() {
          currentSortOption = option;
          isDescending = desc;
        });
      },
    );
  }

  void _addTask(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    TaskAddModalWidget.show(
      context,
      category: 'gunum',
      hintText: 'Görev ekle',
      primaryColor: AppColors.gunumLight,
      dueDate: today,
    );
  }

  Future<void> _shareTodayTasks() async {
    final tasks = await TaskService.getTodayTasks();
    await shareTaskList(
      tasks,
      subject: 'Günüm - Görevlerim',
      emptyMessage: 'Bugün için görev yok.',
    );
  }

  Future<void> _printTodayTasks() async {
    final tasks = await TaskService.getTodayTasks();
    await printTaskList(tasks, title: 'Günüm Görevleri');
  }
}
