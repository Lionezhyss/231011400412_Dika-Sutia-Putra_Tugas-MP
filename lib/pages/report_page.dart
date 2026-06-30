import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../db/database_helper.dart';
import '../models/expense_model.dart';
import '../services/pdf_service.dart';
import '../utils/currency_format.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  List<Expense> reportData = [];
  double total = 0;
  String reportTitle = 'Laporan Pengeluaran';

  Future<void> generateDailyReport() async {
    final now = DateTime.now();
    final date = DateFormat('yyyy-MM-dd').format(now);

    final data = await DatabaseHelper.instance.getExpensesByDateRange(
      date,
      date,
    );

    updateReport(
      title: 'Laporan Harian $date',
      data: data,
    );
  }

  Future<void> generateWeeklyReport() async {
    final now = DateTime.now();

    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final startDate = DateFormat('yyyy-MM-dd').format(startOfWeek);
    final endDate = DateFormat('yyyy-MM-dd').format(endOfWeek);

    final data = await DatabaseHelper.instance.getExpensesByDateRange(
      startDate,
      endDate,
    );

    updateReport(
      title: 'Laporan Mingguan $startDate sampai $endDate',
      data: data,
    );
  }

  Future<void> generateMonthlyReport() async {
    final now = DateTime.now();

    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final startDate = DateFormat('yyyy-MM-dd').format(startOfMonth);
    final endDate = DateFormat('yyyy-MM-dd').format(endOfMonth);

    final data = await DatabaseHelper.instance.getExpensesByDateRange(
      startDate,
      endDate,
    );

    updateReport(
      title: 'Laporan Bulanan ${DateFormat('MMMM yyyy', 'id_ID').format(now)}',
      data: data,
    );
  }

  Future<void> generateYearlyReport() async {
    final now = DateTime.now();

    final startDate = '${now.year}-01-01';
    final endDate = '${now.year}-12-31';

    final data = await DatabaseHelper.instance.getExpensesByDateRange(
      startDate,
      endDate,
    );

    updateReport(
      title: 'Laporan Tahunan ${now.year}',
      data: data,
    );
  }

  void updateReport({
    required String title,
    required List<Expense> data,
  }) {
    final calculatedTotal = data.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );

    setState(() {
      reportTitle = title;
      reportData = data;
      total = calculatedTotal;
    });
  }

  Future<void> downloadPdf() async {
    if (reportData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data laporan masih kosong. Pilih jenis laporan dulu.'),
        ),
      );
      return;
    }

    await PdfService.generateAndOpenPdf(
      title: reportTitle,
      expenses: reportData,
      total: total,
    );
  }

  Widget reportButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: FilledButton(
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }

  Widget expenseCard(Expense expense) {
    return Card(
      child: ListTile(
        title: Text(
          expense.category,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${expense.date}\n${expense.description}',
        ),
        isThreeLine: true,
        trailing: Text(
          CurrencyFormat.rupiah(expense.amount),
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Pilih Jenis Laporan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              reportButton(
                text: 'Harian',
                onPressed: generateDailyReport,
              ),
              const SizedBox(width: 8),
              reportButton(
                text: 'Mingguan',
                onPressed: generateWeeklyReport,
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              reportButton(
                text: 'Bulanan',
                onPressed: generateMonthlyReport,
              ),
              const SizedBox(width: 8),
              reportButton(
                text: 'Tahunan',
                onPressed: generateYearlyReport,
              ),
            ],
          ),

          const SizedBox(height: 20),

          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reportTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total: ${CurrencyFormat.rupiah(total)}',
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jumlah Transaksi: ${reportData.length}',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: downloadPdf,
              icon: const Icon(Icons.download),
              label: const Text('Download PDF'),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Detail Transaksi',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          if (reportData.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Belum ada data laporan. Pilih laporan harian, mingguan, bulanan, atau tahunan.',
                ),
              ),
            )
          else
            ...reportData.map((expense) => expenseCard(expense)),
        ],
      ),
    );
  }
}