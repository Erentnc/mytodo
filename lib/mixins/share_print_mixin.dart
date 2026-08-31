import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/task_model.dart';

/// Görev listesini paylaşma ve PDF yazdırma işlemlerini kapsülleyen mixin.
///
/// Kullanım:
/// ```dart
/// class _MyPageState extends ConsumerState<MyPage>
///     with SharePrintMixin<MyPage> { ... }
/// ```
mixin SharePrintMixin<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Görev listesini paylaşım için metin formatına dönüştürür.
  String formatTasksForShare(
    List<Task> tasks, {
    String emptyMessage = 'Henüz görev yok.',
  }) {
    if (tasks.isEmpty) return emptyMessage;

    return tasks.map((t) {
      final status = t.isCompleted ? '✓' : '○';
      final dueStr = t.dueDate != null
          ? '\n  📅 ${t.dueDate!.day}.${t.dueDate!.month}.${t.dueDate!.year}'
          : '';
      final descStr = t.description.trim().isNotEmpty
          ? '\n  📝 ${t.description.trim()}'
          : '';
      return '$status ${t.title}$dueStr$descStr';
    }).join('\n\n');
  }

  /// Görev listesini sistem paylaşım sheet'i üzerinden paylaşır.
  Future<void> shareTaskList(
    List<Task> tasks, {
    required String subject,
    String emptyMessage = 'Henüz görev yok.',
  }) async {
    final text = formatTasksForShare(tasks, emptyMessage: emptyMessage);
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject),
    );
  }

  /// Görev listesini PDF olarak oluşturur ve yazdırma dialog'unu açar.
  Future<void> printTaskList(
    List<Task> tasks, {
    required String title,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Divider(),
              pw.SizedBox(height: 12),
              ...tasks.map(
                (t) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 12),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '${t.isCompleted ? '✓' : '○'}  ${t.title}',
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          decoration: t.isCompleted
                              ? pw.TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (t.dueDate != null)
                        pw.Text(
                          '  📅 Son tarih: ${t.dueDate!.day}.${t.dueDate!.month}.${t.dueDate!.year}',
                          style: pw.TextStyle(
                            fontSize: 13,
                            color: PdfColors.grey600,
                          ),
                        ),
                      if (t.description.trim().isNotEmpty)
                        pw.Text(
                          '  📝 ${t.description.trim()}',
                          style: pw.TextStyle(
                            fontSize: 13,
                            color: PdfColors.grey700,
                          ),
                        ),
                    ],
                  ),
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
