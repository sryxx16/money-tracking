// p/lib/pages/report_page.dart

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project_akhir1/models/database.dart';
import 'package:project_akhir1/utils/app_theme.dart';

// Kelas helper untuk menampung semua data laporan
class ReportData {
  final int totalIncome;
  final int totalExpense;
  final List<CategoryWithTotal> expenseByCategory;

  ReportData({
    required this.totalIncome,
    required this.totalExpense,
    required this.expenseByCategory,
  });
}

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> with TickerProviderStateMixin {
  late TabController _tabController;
  DateTimeRange _dateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 6)),
    end: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _updateDateRange(_tabController.index);
      } else {
        _updateDateRange(_tabController.index);
      }
    });
    _updateDateRange(0);
  }

  void _updateDateRange(int tabIndex) {
    final now = DateTime.now();
    DateTimeRange newRange;
    switch (tabIndex) {
      case 0: // Minggu Ini
        newRange = DateTimeRange(
          start: now.subtract(Duration(days: now.weekday - 1)),
          end: now.add(Duration(days: DateTime.daysPerWeek - now.weekday)),
        );
        break;
      case 1: // Bulan Ini
        newRange = DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
        );
        break;
      case 2: // Tahun Ini
        newRange = DateTimeRange(
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, 12, 31, 23, 59, 59),
        );
        break;
      default:
        return;
    }
    if (newRange.start != _dateRange.start || newRange.end != _dateRange.end) {
      setState(() {
        _dateRange = newRange;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cek apakah tema saat ini adalah tema gelap
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Laporan Keuangan"),
        // LANGKAH PERBAIKAN: Modifikasi TabBar di sini
        bottom: TabBar(
          controller: _tabController,
          // Atur warna teks label
          labelColor: isDarkMode ? AppColors.primaryLight : Colors.black,
          // Atur warna teks label yang tidak aktif
          unselectedLabelColor: Colors.black,
          // Atur warna indikator (garis bawah)
          indicatorColor: isDarkMode ? AppColors.primaryLight : Colors.black,
          tabs: const [
            Tab(text: "Minggu Ini"),
            Tab(text: "Bulan Ini"),
            Tab(text: "Tahun Ini"),
          ],
        ),
      ),
      body: ReportView(key: ValueKey(_dateRange), dateRange: _dateRange),
    );
  }
}

class ReportView extends StatelessWidget {
  final DateTimeRange dateRange;
  final AppDb database = AppDb();

  ReportView({super.key, required this.dateRange});

  Future<ReportData> _getReportData() async {
    final incomeFuture = database.calculateTotalForDateRange(
      1,
      dateRange.start,
      dateRange.end,
    );
    final expenseFuture = database.calculateTotalForDateRange(
      2,
      dateRange.start,
      dateRange.end,
    );
    final expenseByCategoryFuture = database.getExpenseByCategory(
      dateRange.start,
      dateRange.end,
    );

    final results = await Future.wait([
      incomeFuture,
      expenseFuture,
      expenseByCategoryFuture,
    ]);

    return ReportData(
      totalIncome: results[0] as int,
      totalExpense: results[1] as int,
      expenseByCategory: results[2] as List<CategoryWithTotal>,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ReportData>(
      future: _getReportData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text("Terjadi eror: ${snapshot.error}"));
        }
        if (!snapshot.hasData) {
          return const Center(child: Text("Tidak ada data untuk ditampilkan."));
        }

        final data = snapshot.data!;
        final balance = data.totalIncome - data.totalExpense;

        return ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSummaryCards(
              context,
              data.totalIncome,
              data.totalExpense,
              balance,
            ),
            const SizedBox(height: 24),
            _buildPieChart(context, data.expenseByCategory),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCards(
    BuildContext context,
    int income,
    int expense,
    int balance,
  ) {
    return Column(
      children: [
        _summaryCard(
          context,
          "Pemasukan",
          income,
          AppColors.incomeColor,
          Icons.arrow_downward_rounded,
        ),
        const SizedBox(height: 12),
        _summaryCard(
          context,
          "Pengeluaran",
          expense,
          AppColors.expenseColor,
          Icons.arrow_upward_rounded,
        ),
        const SizedBox(height: 12),
        _summaryCard(
          context,
          "Selisih",
          balance,
          balance < 0 ? AppColors.expenseColor : AppColors.incomeColor,
          Icons.account_balance_wallet_outlined,
        ),
      ],
    );
  }

  Widget _summaryCard(
    BuildContext context,
    String title,
    int amount,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color, size: 32),
        title: Text(title),
        trailing: Text(
          NumberFormat.currency(
            locale: 'id_ID',
            symbol: 'Rp ',
            decimalDigits: 0,
          ).format(amount),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(BuildContext context, List<CategoryWithTotal> data) {
    if (data.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Pengeluaran per Kategori",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              const Center(
                heightFactor: 3,
                child: Text("Tidak ada data pengeluaran pada periode ini."),
              ),
            ],
          ),
        ),
      );
    }

    final totalExpense = data.map((e) => e.totalAmount).reduce((a, b) => a + b);
    if (totalExpense == 0) {
      return const SizedBox.shrink(); // Jangan tampilkan chart jika total 0
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Pengeluaran per Kategori",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections:
                      data.asMap().entries.map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        final percentage =
                            (item.totalAmount / totalExpense * 100);
                        return PieChartSectionData(
                          color:
                              AppColors.chartColors[index %
                                  AppColors.chartColors.length],
                          value: item.totalAmount.toDouble(),
                          title: '${percentage.toStringAsFixed(0)}%',
                          radius: 80,
                          titleStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(color: Colors.black, blurRadius: 2),
                            ],
                          ),
                        );
                      }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildLegend(context, data),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(BuildContext context, List<CategoryWithTotal> data) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children:
          data.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  color:
                      AppColors.chartColors[index %
                          AppColors.chartColors.length],
                ),
                const SizedBox(width: 6),
                Text(item.categoryName),
              ],
            );
          }).toList(),
    );
  }
}
