import 'dart:io';

import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/expense_model.dart';
import '../utils/currency_format.dart';

class PdfService {
  static Future<void> generateAndOpenPdf({
    required String title,
    required List<Expense> expenses,
    required double total,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) {
          return [
            pw.Text(
              'MonLog',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              title,
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),
            pw.Text('Total Pengeluaran: ${CurrencyFormat.rupiah(total)}'),
            pw.SizedBox(height: 20),

            pw.TableHelper.fromTextArray(
              headers: [
                'Tanggal',
                'Kategori',
                'Nominal',
                'Keterangan',
              ],
              data: expenses.map((expense) {
                return [
                  expense.date,
                  expense.category,
                  CurrencyFormat.rupiah(expense.amount),
                  expense.description,
                ];
              }).toList(),
            ),

            pw.SizedBox(height: 20),
            pw.Text('Laporan ini dibuat otomatis oleh aplikasi MonLog.'),
          ];
        },
      ),
    );

    final directory = await getApplicationDocumentsDirectory();

    final safeTitle = title
        .replaceAll(' ', '_')
        .replaceAll('/', '-')
        .replaceAll(':', '-');

    final file = File('${directory.path}/$safeTitle.pdf');

    await file.writeAsBytes(await pdf.save());

    await OpenFilex.open(file.path);
  }
}