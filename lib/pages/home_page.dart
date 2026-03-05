// p/lib/pages/home_page.dart

import 'package:calendar_appbar/calendar_appbar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project_akhir1/models/database.dart';
import 'package:project_akhir1/models/transaction_with_category.dart';
import 'package:project_akhir1/pages/transaction_page.dart';
import 'package:project_akhir1/utils/app_theme.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AppDb database = AppDb();
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
  }

  Future<void> _showDeleteConfirmationDialog(
    TransactionWithCategory item,
  ) async {
    await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Transaksi'),
          content: const Text(
            'Apakah Anda yakin ingin menghapus transaksi ini?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                await database.deleteTransactionRepo(item.transaction.id);
                if (mounted) Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.expenseColor,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CalendarAppBar(
        fullCalendar: true,
        backButton: false,
        accent: AppColors.primaryColor,
        locale: 'id',
        onDateChanged: (value) {
          setState(() {
            selectedDate = value;
          });
        },
        lastDate: DateTime.now(),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            _buildTransactionList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder:
                  (context) =>
                      const TransactionPage(transactionsWithCategory: null),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHeaderCard(
                title: "Pemasukan",
                type: 1,
                color: AppColors.incomeColor,
              ),
              const SizedBox(width: 16),
              _buildHeaderCard(
                title: "Pengeluaran",
                type: 2,
                color: AppColors.expenseColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderCard({
    required String title,
    required int type,
    required Color color,
  }) {
    return Expanded(
      child: StreamBuilder<int>(
        stream: database.getTotalByDate(type, selectedDate),
        builder: (context, snapshot) {
          final amount = snapshot.data ?? 0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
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
            ],
          );
        },
      ),
    );
  }

  Widget _buildTransactionList() {
    return StreamBuilder<List<TransactionWithCategory>>(
      stream: database.getTransactionByDateRepo(selectedDate),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return SliverToBoxAdapter(child: _buildEmptyState());
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildTransactionTile(snapshot.data![index]),
            childCount: snapshot.data!.length,
          ),
        );
      },
    );
  }

  // --- MULAI PERUBAHAN DI SINI ---
  Widget _buildTransactionTile(TransactionWithCategory item) {
    final isExpense = item.category.type == 2;
    final color = isExpense ? AppColors.expenseColor : AppColors.incomeColor;

    // Fungsi untuk navigasi ke halaman edit
    void _editTransaction() {
      Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) => TransactionPage(transactionsWithCategory: item),
        ),
      );
    }

    return GestureDetector(
      // Seluruh baris tetap bisa di-klik untuk edit
      onTap: _editTransaction,
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.15),
            child: Icon(
              isExpense
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              color: color,
            ),
          ),
          title: Text(
            item.transaction.description,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          subtitle: Text(
            item.category.name,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Nominal transaksi
              Text(
                NumberFormat.currency(
                  locale: 'id_ID',
                  symbol: (isExpense ? '-Rp ' : '+Rp '),
                  decimalDigits: 0,
                ).format(item.transaction.amount),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),

              // Tombol Edit (IKON BARU)
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.textSecondary,
                ),
                onPressed: _editTransaction, // Panggil fungsi edit
              ),

              // Tombol Hapus
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.expenseColor,
                ),
                onPressed: () {
                  _showDeleteConfirmationDialog(item);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
  // --- AKHIR PERUBAHAN ---

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 80),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 20),
            Text(
              "Belum Ada Transaksi",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              "Tambahkan transaksi baru untuk hari ini.",
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
