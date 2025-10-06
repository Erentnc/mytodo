// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mytodo/models/task_model.dart';
import 'package:mytodo/services/task_service.dart';
import 'package:mytodo/widgets/background_theme_dialog.dart';
import 'package:mytodo/widgets/custom_popup_menu.dart';
import 'package:mytodo/widgets/common_task_widgets.dart';
import 'package:mytodo/widgets/sort_dialog_widget.dart';
import 'package:mytodo/helpers/task_sort_helper.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class Onemli extends StatefulWidget {
  const Onemli({super.key});

  @override
  State<Onemli> createState() => _OnemliState();
}

class _OnemliState extends State<Onemli> {
  TaskSortOption currentSortOption = TaskSortHelper.defaultSortOption;
  bool isDescending = TaskSortHelper.defaultSortDirection;

  String? _currentBackgroundImage;
  File? _customBackgroundImage;

  final String _backgroundFieldName = 'backgroundImage_onemli';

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
      if (backgroundPath != null) {
        setState(() {
          if (backgroundPath.startsWith('/')) {
            _customBackgroundImage = File(backgroundPath);
            _currentBackgroundImage = null;
          } else {
            _currentBackgroundImage = backgroundPath;
            _customBackgroundImage = null;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.pinkAccent),
        elevation: 0,
        actions: [
          CustomPopupMenu(
            pageName: 'onemli',
            onSelected: _handlePopupMenuSelection,
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: Container(color: Colors.black12)),
          if (_currentBackgroundImage != null || _customBackgroundImage != null)
            Positioned.fill(child: _buildBackgroundImage()),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 100),
              ListTile(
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
                child: StreamBuilder<List<Task>>(
                  stream: TaskService.listenToImportantTasks(),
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

                    final tasks = snapshot.data ?? [];
                    final sortedTasks = TaskSortHelper.sortTasks(
                      tasks,
                      currentSortOption,
                      isDescending,
                    );

                    return Column(
                      children: [
                        CompletedTasksCounterWidget(tasks: sortedTasks),
                        SizedBox(height: 8),
                        Expanded(
                          child: sortedTasks.isEmpty
                              ? EmptyStateWidget(
                                  icon: Icons.star_outline,
                                  message:
                                      'Burada görüntülemek için\nbazı görevlere yıldız\neklemeyi deneyin.',
                                  color: Colors.pinkAccent,
                                )
                              : TaskListWidget(
                                  tasks: sortedTasks,
                                  checkColor: Colors.pinkAccent,
                                  backgroundColor: Colors.pink.withOpacity(0.9),
                                  showCategory: true,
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
        backgroundColor: Colors.pinkAccent,
        iconColor: Colors.black,
      ),
    );
  }

  Widget _buildBackgroundImage() {
    if (_customBackgroundImage != null) {
      return Image.file(_customBackgroundImage!, fit: BoxFit.cover);
    } else {
      return Image.asset(_currentBackgroundImage!, fit: BoxFit.cover);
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
        _shareImportantTasks();
        break;

      case 'yazdir':
        _printImportantTasks();
        break;
    }
  }

  void _showThemeDialog() {
    BackgroundThemeDialog.show(
      context: context,
      currentBackgroundImage: _currentBackgroundImage ?? '',
      primaryColor: Colors.pinkAccent,
      onBackgroundChanged: (String? backgroundPath) async {
        setState(() {
          if (backgroundPath != null) {
            if (backgroundPath.startsWith('/')) {
              _customBackgroundImage = File(backgroundPath);
              _currentBackgroundImage = null;
            } else {
              _currentBackgroundImage = backgroundPath;
              _customBackgroundImage = null;
            }
          } else {
            _currentBackgroundImage = null;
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
      primaryColor: Colors.pinkAccent,
      onSortChanged: (sortOption, descending) {
        setState(() {
          currentSortOption = sortOption;
          isDescending = descending;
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

  String _formatImportantTasksForShare(List<Task> tasks) {
    if (tasks.isEmpty) return "Önemli görev yok.";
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
          return "$status $title $due$desc";
        })
        .join('\n\n');
  }

  Future<void> _shareImportantTasks() async {
    final tasks = await TaskService.getImportantTasks();
    final text = _formatImportantTasksForShare(tasks);
    await Share.share(text, subject: "Önemli - Görevlerim");
  }

  Future<void> _printImportantTasks() async {
    final tasks = await TaskService.getImportantTasks();
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Önemli Görevler',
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
