// p/lib/pages/transaction_page.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project_akhir1/models/database.dart';
import 'package:project_akhir1/models/transaction_with_category.dart';
import 'package:project_akhir1/utils/app_theme.dart';

class TransactionPage extends StatefulWidget {
  final TransactionWithCategory? transactionsWithCategory;
  const TransactionPage({super.key, this.transactionsWithCategory});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  final AppDb database = AppDb();
  late int type;
  Category? selectedCategory;
  final dateController = TextEditingController();
  final amountController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.transactionsWithCategory != null) {
      final transactionData = widget.transactionsWithCategory!;
      type = transactionData.category.type;
      selectedCategory = transactionData.category;
      amountController.text = transactionData.transaction.amount.toString();
      descriptionController.text = transactionData.transaction.description;
      dateController.text = DateFormat(
        'yyyy-MM-dd',
      ).format(transactionData.transaction.transaction_date);
    } else {
      type = 2; // Default ke pengeluaran
      dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    }
  }

  Future<void> _saveTransaction() async {
    if (amountController.text.isEmpty || selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Jumlah dan Kategori tidak boleh kosong."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final amount = int.tryParse(amountController.text) ?? 0;
    final description =
        descriptionController.text.isEmpty
            ? selectedCategory!.name
            : descriptionController.text;
    final transactionDate = DateTime.parse(dateController.text);

    if (widget.transactionsWithCategory == null) {
      // Insert
      await database
          .into(database.transactions)
          .insert(
            TransactionsCompanion.insert(
              description: description,
              category_id: selectedCategory!.id,
              amount: amount,
              transaction_date: transactionDate,
              created_at: DateTime.now(),
              updated_at: DateTime.now(),
            ),
          );
    } else {
      // Update
      await database.updateTransactionRepo(
        widget.transactionsWithCategory!.transaction.id,
        amount,
        selectedCategory!.id,
        transactionDate,
        description,
      );
    }

    if (mounted) Navigator.pop(context, true);
  }

  @override
  void dispose() {
    dateController.dispose();
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transactionsWithCategory == null
              ? "Tambah Transaksi"
              : "Edit Transaksi",
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // LANGKAH PERUBAHAN: Gunakan widget pemilih tipe yang baru
            _buildTypeSelector(),
            const SizedBox(height: 24),
            _buildAmountField(),
            const SizedBox(height: 24),
            _buildCategorySelector(),
            const SizedBox(height: 16),
            _buildDateField(),
            const SizedBox(height: 16),
            _buildDescriptionField(),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveTransaction,
                child: const Text("SIMPAN"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget baru untuk membuat pemilih tipe yang berwarna
  Widget _buildTypeSelector() {
    bool isIncome = type == 1;

    // Gaya untuk tombol yang tidak aktif
    final inactiveStyle = OutlinedButton.styleFrom(
      foregroundColor: AppColors.textSecondary,
      side: BorderSide(color: Colors.grey.shade400),
    );

    return Row(
      children: [
        // Tombol Pemasukan
        Expanded(
          child: ElevatedButton.icon(
            onPressed:
                () => setState(() {
                  type = 1;
                  selectedCategory = null; // Reset pilihan kategori
                }),
            icon: const Icon(Icons.download_rounded),
            label: const Text("Pemasukan"),
            style:
                isIncome
                    ? ElevatedButton.styleFrom(
                      backgroundColor: AppColors.incomeColor,
                    )
                    : inactiveStyle,
          ),
        ),
        const SizedBox(width: 16),
        // Tombol Pengeluaran
        Expanded(
          child: ElevatedButton.icon(
            onPressed:
                () => setState(() {
                  type = 2;
                  selectedCategory = null; // Reset pilihan kategori
                }),
            icon: const Icon(Icons.upload_rounded),
            label: const Text("Pengeluaran"),
            style:
                !isIncome
                    ? ElevatedButton.styleFrom(
                      backgroundColor: AppColors.expenseColor,
                    )
                    : inactiveStyle,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountField() {
    return TextFormField(
      controller: amountController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Jumlah (Rp)',
        prefixIcon: Icon(Icons.monetization_on_outlined),
      ),
      style: Theme.of(context).textTheme.headlineMedium,
    );
  }

  Widget _buildCategorySelector() {
    return FutureBuilder<List<Category>>(
      future: database.getAllCategoryRepo(type),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const Text(
            "Mohon buat kategori terlebih dahulu di Halaman Kategori.",
          );
        }

        // Cek apakah selectedCategory masih valid untuk tipe yang baru
        if (selectedCategory != null &&
            !snapshot.data!.any((cat) => cat.id == selectedCategory!.id)) {
          selectedCategory = null;
        }

        return DropdownButtonFormField<Category>(
          value: selectedCategory,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down_rounded),
          decoration: const InputDecoration(
            labelText: 'Kategori',
            prefixIcon: Icon(Icons.category_outlined),
          ),
          items:
              snapshot.data!.map((category) {
                return DropdownMenuItem<Category>(
                  value: category,
                  child: Text(category.name),
                );
              }).toList(),
          onChanged: (newValue) {
            setState(() {
              selectedCategory = newValue;
            });
          },
          validator:
              (value) => value == null ? 'Kategori tidak boleh kosong' : null,
        );
      },
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: dateController,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'Tanggal',
        prefixIcon: Icon(Icons.calendar_today_outlined),
      ),
      onTap: () async {
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (pickedDate != null) {
          setState(() {
            dateController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
          });
        }
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: descriptionController,
      decoration: const InputDecoration(
        labelText: 'Deskripsi (Opsional)',
        prefixIcon: Icon(Icons.notes_outlined),
      ),
    );
  }
}
