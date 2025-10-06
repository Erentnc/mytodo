// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/widgets/custom_popup_menu.dart';
import 'package:mytodo/widgets/common_task_widgets.dart';
import 'package:mytodo/widgets/sort_dialog_widget.dart';
import 'package:mytodo/widgets/background_theme_dialog.dart'; // Yeni widget'ı import edin
import 'package:mytodo/helpers/task_sort_helper.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';

class Gunum extends StatefulWidget {
  const Gunum({super.key});

  @override
  State<Gunum> createState() => _GunumState();
}

class _GunumState extends State<Gunum> {
  TaskSortOption currentSortOption = TaskSortHelper.defaultSortOption;
  bool isDescending = TaskSortHelper.defaultSortDirection;

  // Arka plan yönetimi için değişkenler
  String _currentBackgroundImage = 'assets/images/tanri.jpg';
  File? _customBackgroundImage;

  final String _backgroundFieldName = 'backgroundImage_gunum';

  Future<void> saveBackgroundToFirestore(String backgroundPath) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        _backgroundFieldName: backgroundPath,
      }, SetOptions(merge: true));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadBackgroundFromFirestore();
  }

  void _loadBackgroundFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final backgroundPath = doc.data()?[_backgroundFieldName];
      setState(() {
        if (backgroundPath != null) {
          if (backgroundPath.startsWith('/')) {
            _customBackgroundImage = File(backgroundPath);
            _currentBackgroundImage = 'assets/images/tanri.jpg';
          } else {
            _currentBackgroundImage = backgroundPath;
            _customBackgroundImage = null;
          }
        } else {
          // Firestore'da alan yoksa varsayılana dön
          _currentBackgroundImage = 'assets/images/tanri.jpg';
          _customBackgroundImage = null;
        }
      });
    }
  }

  String _getTodayDateString() {
    final now = DateTime.now();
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
    final days = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];

    return '${now.day} ${months[now.month - 1]} ${days[now.weekday - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          CustomPopupMenu(
            pageName: 'gunum',
            onSelected: _handlePopupMenuSelection,
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: _buildBackgroundImage()),
          Column(
            children: [
              SizedBox(height: 85),
              ListTile(
                title: Text(
                  'Günüm',
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                subtitle: Text(
                  _getTodayDateString(),
                  style: TextStyle(
                    fontSize: 24,
                    color: Colors.white70,
                    shadows: [
                      Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 3,
                        color: Colors.black.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Task>>(
                  stream: TaskService.listenToTodayTasks(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Hata oluştu: ${snapshot.error}',
                          style: TextStyle(color: Colors.red),
                        ),
                      );
                    }

                    final todayTasks = snapshot.data ?? [];
                    final sortedTasks = TaskSortHelper.sortTasks(
                      todayTasks,
                      currentSortOption,
                      isDescending,
                    );

                    return Column(
                      children: [
                        CompletedTasksCounterWidget(
                          tasks: sortedTasks,
                          backgroundColor: Colors.black.withOpacity(0.2),
                        ),
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 16),
                            child: sortedTasks.isEmpty
                                ? Center()
                                : _buildDarkTaskList(sortedTasks),
                          ),
                        ),
                      ],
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
        backgroundColor: Colors.black,
        iconColor: Colors.white54,
      ),
    );
  }

  Widget _buildBackgroundImage() {
    if (_customBackgroundImage != null) {
      return Image.file(_customBackgroundImage!, fit: BoxFit.cover);
    } else {
      return Image.asset(_currentBackgroundImage, fit: BoxFit.cover);
    }
  }

  void _handlePopupMenuSelection(String value) {
    switch (value) {
      case 'sirala':
        _showSortDialog();
        break;
      case 'tema':
        _showThemeDialog();
        break;
      case 'gonder':
        _shareTodayTasks();
        break;

      case 'yazdir':
        _printTodayTasks();
        break;
    }
  }

  void _showThemeDialog() {
    BackgroundThemeDialog.show(
      context: context,
      currentBackgroundImage: _currentBackgroundImage,
      primaryColor: Colors.white,
      onBackgroundChanged: (String? backgroundPath) async {
        setState(() {
          if (backgroundPath != null) {
            if (backgroundPath.startsWith('/')) {
              _customBackgroundImage = File(backgroundPath);
              _currentBackgroundImage = 'assets/images/tanri.jpg';
            } else {
              _currentBackgroundImage = backgroundPath;
              _customBackgroundImage = null;
            }
          } else {
            _currentBackgroundImage = 'assets/images/tanri.jpg';
            _customBackgroundImage = null;
          }
        });
        if (backgroundPath != null) {
          saveBackgroundToFirestore(backgroundPath);
        } else {
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .update({_backgroundFieldName: FieldValue.delete()});
          }
        }
      },
    );
  }

  void _showSortDialog() {
    SortDialogWidget.show(
      context: context,
      currentSortOption: currentSortOption,
      isDescending: isDescending,
      primaryColor: Colors.blueGrey,
      onSortChanged: (sortOption, descending) {
        setState(() {
          currentSortOption = sortOption;
          isDescending = descending;
        });
      },
    );
  }

 

  Widget _buildDarkTaskList(List<Task> tasks) {
    return ListView.builder(
      padding: EdgeInsets.only(top: 16, bottom: 80),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(6),
          ),
          child: TaskTileWidget(
            task: task,
            checkColor: Colors.blueGrey,
            backgroundColor: Colors.transparent,
          ),
        );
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
      dueDate: today,
    );
  }

  String _formatTasksForShare(List<Task> tasks) {
    if (tasks.isEmpty) return "Bugün için görev yok.";
    return tasks
        .map((t) {
          final status = t.isCompleted ? "✓" : "#";
          final title = t.title;
          final desc = (t.description.trim().isNotEmpty)
              ? "\n  Açıklama: ${t.description.trim()}"
              : "";
          final due = t.dueDate != null
              ? "\n  Son tarih: ${t.dueDate!.day}.${t.dueDate!.month}.${t.dueDate!.year}"
              : "";
          return "$status $title$due$desc";
        })
        .join('\n\n');
  }

  Future<void> _shareTodayTasks() async {
    final tasks = await TaskService.getTodayTasks();
    final text = _formatTasksForShare(tasks);
    await Share.share(text, subject: "Günüm - Görevlerim");
  }

  Future<void> _printTodayTasks() async {
    final tasks = await TaskService.getTodayTasks();
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Günüm Görevleri',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              ...tasks.map(
                (t) => pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      '${t.isCompleted ? "✓" : "#"} ${t.title}',
                      style: pw.TextStyle(fontSize: 18),
                    ),
                    if (t.dueDate != null)
                      pw.Text(
                        'Son tarih: ${t.dueDate!.day}.${t.dueDate!.month}.${t.dueDate!.year}',
                        style: pw.TextStyle(
                          fontSize: 15,
                          color: PdfColors.grey,
                        ),
                      ),
                    if (t.description.trim().isNotEmpty)
                      pw.Text(
                        'Açıklama: ${t.description}',
                        style: pw.TextStyle(
                          fontSize: 14,
                          color: PdfColors.grey,
                        ),
                      ),
                    pw.SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
