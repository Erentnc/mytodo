import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mytodo/helpers/task_sort_helper.dart';
import 'package:mytodo/mixins/background_mixin.dart';
import 'package:mytodo/mixins/share_print_mixin.dart';
import 'package:mytodo/providers/task_provider.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/widgets/common_task_widgets.dart';
import 'package:mytodo/widgets/custom_popup_menu.dart';
import 'package:mytodo/widgets/sort_dialog_widget.dart';

class Onemli extends ConsumerStatefulWidget {
  const Onemli({super.key});

  @override
  ConsumerState<Onemli> createState() => _OnemliState();
}

class _OnemliState extends ConsumerState<Onemli>
    with BackgroundMixin<Onemli>, SharePrintMixin<Onemli> {
  TaskSortOption currentSortOption = TaskSortHelper.defaultSortOption;
  bool isDescending = TaskSortHelper.defaultSortDirection;

  @override
  String get backgroundFieldName => 'backgroundImage_onemli';

  @override
  Color get themeDialogPrimaryColor => Colors.pinkAccent;

  @override
  void initState() {
    super.initState();
    loadBackground();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(importantTasksProvider);
    final headerColor = hasBackground ? Colors.white : Colors.pinkAccent;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: headerColor),
        elevation: 0,
        actions: [
          CustomPopupMenu(
            pageName: 'onemli',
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
              child: Container(color: Colors.black.withValues(alpha: 0.25)),
            ),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 100),
              const ListTile(
                title: Text(
                  'Önemli',
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: Colors.pinkAccent,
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
                        icon: Icons.star_outline,
                        message:
                            'Burada görüntülemek için\nbazı görevlere yıldız\neklemeyi deneyin.',
                        color: hasBackground ? Colors.white : Colors.pinkAccent,
                      );
                    }
                    return TaskListWidget(
                      tasks: sorted,
                      checkColor: hasBackground
                          ? Colors.white
                          : Colors.pinkAccent,
                      backgroundColor: hasBackground
                          ? Colors.black.withValues(alpha: 0.55)
                          : null,
                      showCategory: true,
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
        backgroundColor: hasBackground
            ? Colors.black.withValues(alpha: 0.65)
            : Colors.pinkAccent,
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
        _shareImportantTasks();
      case 'yazdir':
        _printImportantTasks();
    }
  }

  void _showSortDialog() {
    SortDialogWidget.show(
      context: context,
      currentSortOption: currentSortOption,
      isDescending: isDescending,
      primaryColor: Colors.pinkAccent,
      onSortChanged: (option, desc) {
        setState(() {
          currentSortOption = option;
          isDescending = desc;
        });
      },
    );
  }

  void _addTask(BuildContext context) {
    TaskAddModalWidget.show(
      context,
      category: 'onemli',
      hintText: 'Görev ekle',
      primaryColor: Colors.pinkAccent,
      isImportant: true,
    );
  }

  Future<void> _shareImportantTasks() async {
    final tasks = await TaskService.getImportantTasks();
    await shareTaskList(
      tasks,
      subject: 'Önemli - Görevlerim',
      emptyMessage: 'Önemli görev yok.',
    );
  }

  Future<void> _printImportantTasks() async {
    final tasks = await TaskService.getImportantTasks();
    await printTaskList(tasks, title: 'Önemli Görevler');
  }
}
