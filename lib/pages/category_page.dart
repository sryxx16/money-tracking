// p/lib/pages/category_page.dart

import 'package:flutter/material.dart';
import 'package:project_akhir1/models/database.dart';
import 'package:project_akhir1/utils/app_theme.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final AppDb database = AppDb();
  int type = 2; // Default ke Pengeluaran (Expense)

  void _showCategoryDialog(Category? category) {
    final nameController = TextEditingController(text: category?.name ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 24,
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category == null ? 'Tambah Kategori' : 'Edit Kategori',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama Kategori'),
                autofocus: true,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (nameController.text.isEmpty) return;
                    if (category == null) {
                      await database
                          .into(database.categories)
                          .insert(
                            CategoriesCompanion.insert(
                              name: nameController.text,
                              type: type,
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                            ),
                          );
                    } else {
                      await database.updateCategoryRepo(
                        category.id,
                        nameController.text,
                      );
                    }
                    if (mounted) {
                      Navigator.of(context).pop();
                      setState(() {});
                    }
                  },
                  child: const Text('SIMPAN'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmationDialog(Category category) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Kategori'),
          content: Text(
            'Apakah Anda yakin ingin menghapus kategori "${category.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () async {
                await database.deleteCategoryRepo(category.id);
                if (mounted) {
                  Navigator.of(context).pop();
                  setState(() {});
                }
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
      body: Column(
        children: [
          // LANGKAH PERUBAHAN: Menggunakan widget kustom untuk pemilih tipe
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildTypeSelector(),
          ),
          Expanded(
            child: FutureBuilder<List<Category>>(
              future: database.getAllCategoryRepo(type),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmptyState();
                }
                final categories = snapshot.data!;
                return GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 2.5,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return _buildCategoryCard(categories[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCategoryDialog(null),
        tooltip: 'Tambah Kategori',
        child: const Icon(Icons.add),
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
            onPressed: () => setState(() => type = 1),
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
            onPressed: () => setState(() => type = 2),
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

  Widget _buildCategoryCard(Category category) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () => _showCategoryDialog(category),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  category.name,
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _showCategoryDialog(category);
                  } else if (value == 'delete') {
                    _showDeleteConfirmationDialog(category);
                  }
                },
                itemBuilder:
                    (BuildContext context) => <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Edit'),
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('Hapus'),
                        ),
                      ),
                    ],
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            "Kategori Kosong",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            "Ayo tambahkan kategori baru\nuntuk mulai mencatat.",
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
