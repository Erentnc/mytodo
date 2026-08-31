import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mytodo/models/todo_list_model.dart';
import 'package:mytodo/pages/custom_list_page.dart';
import 'package:mytodo/pages/gorevler_page.dart';
import 'package:mytodo/pages/gunum_page.dart';
import 'package:mytodo/pages/onemli_page.dart';
import 'package:mytodo/pages/planlanan_page.dart';
import 'package:mytodo/providers/task_provider.dart';
import 'package:mytodo/providers/todo_list_provider.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/services/todo_list_service.dart';
import 'package:mytodo/theme/app_colors.dart';
import 'package:mytodo/widgets/custom_search_delegate.dart';
import 'package:mytodo/widgets/my_drawer.dart';
import 'package:mytodo/widgets/new_list_creator.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await TaskService.deleteTasksOlderThanToday();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Riverpod provider — gerçek zamanlı liste akışı
    final customListsAsync = ref.watch(todoListsProvider);
    final customLists = ref.watch(customListsProvider);

    // Sayı provider'ları
    final todayTasksAsync = ref.watch(todayTasksProvider);
    final importantTasksAsync = ref.watch(importantTasksProvider);
    final plannedTasksAsync = ref.watch(tasksByCategoryProvider('planlanan'));
    final gorevlerTasksAsync = ref.watch(tasksByCategoryProvider('gorevler'));

    return Scaffold(
      resizeToAvoidBottomInset: false,
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('MyTodo'),
        actions: [
          IconButton(
            onPressed: _showSearchPage,
            icon: const Icon(Icons.search, size: 28),
          ),
        ],
        leading: Padding(
          padding: const EdgeInsets.all(6.0),
          child: GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: const CircleAvatar(
              radius: 40,
              backgroundImage: AssetImage('assets/images/simge.png'),
            ),
          ),
        ),
      ),
      drawer: const MyDrawer(),
      body: Column(
        children: [
          Expanded(
            child: customListsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Hata: $e')),
              data: (_) => ListView(
                children: [
                  ListTile(
                    onTap: () => _navigate(context, const Gunum()),
                    leading: const Icon(
                      Icons.wb_sunny_outlined,
                      color: Colors.blueGrey,
                    ),
                    title: const Text(
                      'Günüm',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: _buildCount(switch (todayTasksAsync) {
                      AsyncData(:final value) => value.length,
                      _ => 0,
                    }),
                  ),
                  ListTile(
                    onTap: () => _navigate(context, const Onemli()),
                    leading: const Icon(
                      Icons.star_border_rounded,
                      color: Colors.pinkAccent,
                    ),
                    title: const Text(
                      'Önemli',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: _buildCount(switch (importantTasksAsync) {
                      AsyncData(:final value) => value.length,
                      _ => 0,
                    }),
                  ),
                  ListTile(
                    onTap: () => _navigate(context, const Planlanan()),
                    leading: Icon(
                      Icons.calendar_month_outlined,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.planlananDark
                          : AppColors.planlananLight,
                    ),
                    title: const Text(
                      'Planlanan',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: _buildCount(switch (plannedTasksAsync) {
                      AsyncData(:final value) => value.length,
                      _ => 0,
                    }),
                  ),
                  ListTile(
                    onTap: () => _navigate(context, const GorevlerPage()),
                    leading: const Icon(
                      FontAwesomeIcons.houseCircleCheck,
                      size: 20,
                      color: Colors.indigoAccent,
                    ),
                    title: const Text(
                      'Görevler',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    trailing: _buildCount(switch (gorevlerTasksAsync) {
                      AsyncData(:final value) => value.length,
                      _ => 0,
                    }),
                  ),
                  if (customLists.isNotEmpty) const Divider(),
                  ...customLists.map(
                    (list) => ListTile(
                      onTap: () =>
                          _navigate(context, CustomListPage(customList: list)),
                      leading: Icon(list.icon, color: list.color),
                      title: Text(
                        list.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Consumer(
                        builder: (context, ref, _) {
                          final count = switch (ref.watch(
                            tasksByCategoryProvider(list.title.toLowerCase()),
                          )) {
                            AsyncData(:final value) => value.length,
                            _ => 0,
                          };
                          return _buildCount(count);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: _showNewListDialog,
            child: Container(
              height: 64,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color:
                        Theme.of(context).dividerTheme.color ??
                        Colors.grey.shade300,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.add,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Yeni liste',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _buildCount(int count) {
    return count > 0
        ? Text(
            '$count',
            style: const TextStyle(fontSize: 13, color: Colors.grey),
          )
        : const SizedBox.shrink();
  }

  Future<void> _addCustomList(CustomList customList) async {
    try {
      await TodoListService.addList(customList);
      // todoListsProvider otomatik güncellenir
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Liste kaydedilirken bir hata oluştu')),
        );
      }
    }
  }

  void _showNewListDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: NewListCreator(
          onListCreated: (customList) => _addCustomList(customList),
        ),
      ),
    );
  }

  void _showSearchPage() {
    showSearch(context: context, delegate: CustomSearchDelegate());
  }
}
