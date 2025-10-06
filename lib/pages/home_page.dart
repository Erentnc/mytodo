// ignore_for_file: deprecated_member_use, use_build_context_synchronously, avoid_print

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/models/todo_list_model.dart';
import 'package:mytodo/pages/gorevler_page.dart';
import 'package:mytodo/pages/gunum_page.dart';
import 'package:mytodo/pages/onemli_page.dart';
import 'package:mytodo/pages/planlanan_page.dart';
import 'package:mytodo/pages/custom_list_page.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/services/todo_list_service.dart';
import 'package:mytodo/widgets/my_drawer.dart';
import 'package:mytodo/widgets/custom_search_delegate.dart';
import 'package:mytodo/widgets/new_list_creator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<CustomList> _customLists = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await TaskService.deleteTasksOlderThanToday();
      if (mounted) {
        _loadLists();
      }
    });
  }

  Future<void> _loadLists() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final lists = await TodoListService.getAllCustomLists();

      if (mounted) {
        setState(() {
          _customLists = lists;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Liste yüklenirken hata oluştu: $e');

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text('mytodo'),
        actions: [
          IconButton(
            onPressed: () {
              _showSearchPage();
            },
            icon: Icon(Icons.search, size: 28),
          ),
        ],
        leading: Padding(
          padding: const EdgeInsets.all(6.0),
          child: GestureDetector(
            onTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
            child: CircleAvatar(
              radius: 40,
              backgroundImage: AssetImage('assets/images/simge.png'),
            ),
          ),
        ),
      ),
      drawer: MyDrawer(),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<CustomList>>(
              stream: TodoListService.listenToLists().map(
                (lists) => lists.map((model) => model.toCustomList()).toList(),
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Hata: ${snapshot.error}'));
                }

                final customLists = snapshot.data ?? [];

                return ListView(
                  children: [
                    ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Gunum()),
                        );
                      },
                      leading: Icon(
                        Icons.wb_sunny_outlined,
                        color: Colors.blueGrey,
                      ),
                      title: Text(
                        'Günüm',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: StreamBuilder<List<Task>>(
                        stream: TaskService.listenToTodayTasks(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.length ?? 0;
                          return _buildCountCircle(count);
                        },
                      ),
                    ),
                    ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Onemli()),
                        );
                      },
                      leading: Icon(
                        Icons.star_border_rounded,
                        color: Colors.pinkAccent,
                      ),
                      title: Text(
                        'Önemli',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: StreamBuilder<List<Task>>(
                        stream: TaskService.listenToImportantTasks(),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.length ?? 0;
                          return _buildCountCircle(count);
                        },
                      ),
                    ),
                    ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => Planlanan()),
                        );
                      },
                      leading: Icon(
                        Icons.calendar_month_outlined,
                        color: Colors.tealAccent,
                      ),
                      title: Text(
                        'Planlanan',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: StreamBuilder<List<Task>>(
                        stream: TaskService.listenToTasksByCategory(
                          'planlanan',
                        ),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.length ?? 0;
                          return _buildCountCircle(count);
                        },
                      ),
                    ),
                    ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => GorevlerPage(),
                          ),
                        );
                      },
                      leading: Icon(
                        FontAwesomeIcons.houseCircleCheck,
                        size: 20,
                        color: Colors.indigoAccent,
                      ),
                      title: Text(
                        'Görevler',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: StreamBuilder<List<Task>>(
                        stream: TaskService.listenToTasksByCategory('gorevler'),
                        builder: (context, snapshot) {
                          final count = snapshot.data?.length ?? 0;
                          return _buildCountCircle(count);
                        },
                      ),
                    ),
                    if (customLists.isNotEmpty) Divider(),
                    // Silme butonu kaldırıldı, sadece liste gösterimi
                    ...customLists.map(
                      (list) => ListTile(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  CustomListPage(customList: list),
                            ),
                          );
                        },
                        leading: Icon(list.icon, color: list.color),
                        title: Text(
                          list.title,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        trailing: StreamBuilder<List<Task>>(
                          stream: TaskService.listenToTasksByCategory(
                            list.title.toLowerCase(),
                          ),
                          builder: (context, snapshot) {
                            final count = snapshot.data?.length ?? 0;
                            return _buildCountCircle(count);
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          GestureDetector(
            onTap: () {
              _showNewListDialog();
            },
            child: Container(
              height: 60,
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
              decoration: BoxDecoration(color: Colors.black12),
              child: Row(
                children: [
                  Icon(Icons.add, color: Colors.grey, size: 22),
                  SizedBox(width: 15),
                  Text(
                    'Yeni liste',
                    style: TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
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

  Future<void> _addCustomList(CustomList customList) async {
    try {
      await TodoListService.addList(customList);
      await _loadLists();
    } catch (e) {
      print('Liste eklenirken hata oluştu: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Liste kaydedilirken bir hata oluştu')),
        );
      }
    }
  }

  // _deleteCustomList metodu tamamen kaldırıldı

  void _showNewListDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: NewListCreator(
            onListCreated: (customList) {
              _addCustomList(customList);
            },
          ),
        );
      },
    );
  }

  void _showSearchPage() {
    showSearch(context: context, delegate: CustomSearchDelegate());
  }
}

Widget _buildCountCircle(int count) {
  return count > 0
      ? Text('$count', style: TextStyle(fontSize: 13, color: Colors.grey))
      : SizedBox.shrink();
}
