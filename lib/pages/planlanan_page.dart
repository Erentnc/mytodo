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

class Planlanan extends ConsumerStatefulWidget {
  const Planlanan({super.key});

  @override
  ConsumerState<Planlanan> createState() => _PlanlananState();
}

class _PlanlananState extends ConsumerState<Planlanan>
    with BackgroundMixin<Planlanan>, SharePrintMixin<Planlanan> {
  TaskSortOption currentSortOption = TaskSortHelper.defaultSortOption;
  bool isDescending = TaskSortHelper.defaultSortDirection;

  @override
  String get backgroundFieldName => 'backgroundImage_planlanan';

  @override
  Color get themeDialogPrimaryColor => AppColors.planlananLight;

  @override
  void initState() {
    super.initState();
    loadBackground();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksByCategoryProvider('planlanan'));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAccent = isDark
        ? AppColors.planlananDark
        : AppColors.planlananLight;
    final headerColor = hasBackground ? Colors.white : primaryAccent;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: headerColor),
        actions: [
          CustomPopupMenu(
            pageName: 'planlanan',
            iconColor: headerColor,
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
            children: [
              const SizedBox(height: 100),
              ListTile(
                title: Text(
                  'Planlanan',
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: headerColor,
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
                    return PlannedTaskListWidget(
                      tasks: sorted,
                      checkColor: primaryAccent,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: CustomFloatingActionButton(
        onPressed: () => _addTask(context, primaryAccent),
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
        _sharePlannedTasks();
      case 'yazdir':
        _printPlannedTasks();
    }
  }

  void _showSortDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryAccent = isDark
        ? AppColors.planlananDark
        : AppColors.planlananLight;

    SortDialogWidget.show(
      context: context,
      currentSortOption: currentSortOption,
      isDescending: isDescending,
      primaryColor: primaryAccent,
      onSortChanged: (option, desc) {
        setState(() {
          currentSortOption = option;
          isDescending = desc;
        });
      },
    );
  }

  void _addTask(BuildContext context, Color primaryColor) {
    PlannedTaskAddModalWidget.show(
      context,
      category: 'planlanan',
      primaryColor: primaryColor,
    );
  }

  Future<void> _sharePlannedTasks() async {
    final tasks = await TaskService.getTasksByCategory('planlanan');
    await shareTaskList(
      tasks,
      subject: 'Planlanan - Görevlerim',
      emptyMessage: 'Planlanan görev yok.',
    );
  }

  Future<void> _printPlannedTasks() async {
    final tasks = await TaskService.getTasksByCategory('planlanan');
    await printTaskList(tasks, title: 'Planlanan Görevler');
  }
}
