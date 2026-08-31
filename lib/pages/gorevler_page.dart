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

class GorevlerPage extends ConsumerStatefulWidget {
  const GorevlerPage({super.key});

  @override
  ConsumerState<GorevlerPage> createState() => _GorevlerPageState();
}

class _GorevlerPageState extends ConsumerState<GorevlerPage>
    with
        BackgroundMixin<GorevlerPage>,
        SharePrintMixin<GorevlerPage> {
  TaskSortOption currentSortOption = TaskSortHelper.defaultSortOption;
  bool isDescending = TaskSortHelper.defaultSortDirection;

  @override
  String get backgroundFieldName => 'backgroundImage_gorevler';

  @override
  Color get themeDialogPrimaryColor => Colors.indigoAccent;

  @override
  void initState() {
    super.initState();
    loadBackground();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksByCategoryProvider('gorevler'));
    final headerColor = hasBackground ? Colors.white : Colors.indigoAccent;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: headerColor),
        actions: [
          CustomPopupMenu(
            pageName: 'gorevler',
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
                color: Colors.black.withValues(alpha: 0.25),
              ),
            ),
          ],
          Column(
            children: [
              const SizedBox(height: 100),
              const ListTile(
                title: Text(
                  'Görevler',
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigoAccent,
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
                        icon: Icons.task_alt,
                        message:
                            'Oluşturduğunuz listelerin\niçinde yer almayan\ngörevler burada\ngörüntülenir.',
                        color: hasBackground
                            ? Colors.white
                            : Colors.indigoAccent,
                      );
                    }
                    return TaskListWidget(
                      tasks: sorted,
                      checkColor: hasBackground
                          ? Colors.white
                          : Colors.indigoAccent,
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
            hasBackground ? Colors.black.withValues(alpha: 0.65) : Colors.indigoAccent,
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
        _shareTasks();
      case 'yazdir':
        _printTasks();
    }
  }

  void _showSortDialog() {
    SortDialogWidget.show(
      context: context,
      currentSortOption: currentSortOption,
      isDescending: isDescending,
      primaryColor: Colors.indigoAccent,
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
      category: 'gorevler',
      hintText: 'Görev ekle',
      primaryColor: Colors.indigoAccent,
    );
  }

  Future<void> _shareTasks() async {
    final tasks = await TaskService.getTasksByCategory('gorevler');
    await shareTaskList(tasks, subject: 'Görevlerim');
  }

  Future<void> _printTasks() async {
    final tasks = await TaskService.getTasksByCategory('gorevler');
    await printTaskList(tasks, title: 'Görevler');
  }
}
