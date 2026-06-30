import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../utils/currency_format.dart';
import 'input_expense_page.dart';
import 'history_page.dart';
import 'report_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  double todayTotal = 0;
  double monthTotal = 0;

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    final now = DateTime.now();

    final today = DateFormat('yyyy-MM-dd').format(now);

    final startMonth = DateFormat('yyyy-MM-dd').format(
      DateTime(now.year, now.month, 1),
    );

    final endMonth = DateFormat('yyyy-MM-dd').format(
      DateTime(now.year, now.month + 1, 0),
    );

    final totalToday = await DatabaseHelper.instance.getTotalByDate(today);

    final monthlyData = await DatabaseHelper.instance.getExpensesByDateRange(
      startMonth,
      endMonth,
    );

    final totalMonth = monthlyData.fold<double>(
      0,
          (sum, item) => sum + item.amount,
    );

    setState(() {
      todayTotal = totalToday;
      monthTotal = totalMonth;
    });
  }

  Widget summaryCard({
    required String title,
    required double amount,
    required IconData icon,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.green.shade100,
              child: Icon(
                icon,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormat.rupiah(amount),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.green,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Future<void> openPage(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );

    loadDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Keuangan'),
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboardData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            summaryCard(
              title: 'Pengeluaran Hari Ini',
              amount: todayTotal,
              icon: Icons.today,
            ),
            summaryCard(
              title: 'Pengeluaran Bulan Ini',
              amount: monthTotal,
              icon: Icons.calendar_month,
            ),
            const SizedBox(height: 16),
            menuCard(
              icon: Icons.add_circle,
              title: 'Input Pengeluaran',
              subtitle: 'Tambah data pengeluaran baru',
              onTap: () {
                openPage(const InputExpensePage());
              },
            ),
            menuCard(
              icon: Icons.history,
              title: 'Riwayat Pengeluaran',
              subtitle: 'Lihat semua data pengeluaran',
              onTap: () {
                openPage(const HistoryPage());
              },
            ),
            menuCard(
              icon: Icons.picture_as_pdf,
              title: 'Laporan Keuangan',
              subtitle: 'Harian, mingguan, bulanan, tahunan',
              onTap: () {
                openPage(const ReportPage());
              },
            ),
          ],
        ),
      ),
    );
  }
}