// p/lib/pages/main_page.dart

import 'package:flutter/material.dart';
import 'package:project_akhir1/pages/category_page.dart';
import 'package:project_akhir1/pages/home_page.dart';
import 'package:project_akhir1/pages/profile_page.dart';
import 'package:project_akhir1/pages/report_page.dart';
import 'package:project_akhir1/utils/app_theme.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onBottomNavTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Daftar judul untuk AppBar. HomePage dan ReportPage punya AppBar sendiri.
    final List<String> pageTitles = ["", "Kategori", "", "Profil"];

    return Scaffold(
      // AppBar hanya akan muncul untuk halaman Kategori dan Profil.
      appBar:
          (_currentIndex == 1 || _currentIndex == 3)
              ? AppBar(title: Text(pageTitles[_currentIndex]), elevation: 0)
              : null,
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: const [
          HomePage(),
          CategoryPage(),
          ReportPage(),
          ProfilePage(),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // Setiap tombol navigasi dibungkus Expanded agar lebarnya sama.
            Expanded(
              child: _buildNavButton(
                icon: Icons.home_filled,
                label: "Home",
                index: 0,
              ),
            ),
            Expanded(
              child: _buildNavButton(
                icon: Icons.category_rounded,
                label: "Kategori",
                index: 1,
              ),
            ),
            Expanded(
              child: _buildNavButton(
                icon: Icons.bar_chart_rounded,
                label: "Laporan",
                index: 2,
              ),
            ),
            Expanded(
              child: _buildNavButton(
                icon: Icons.person_rounded,
                label: "Profil",
                index: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Menggunakan metode yang sudah diubah untuk menampilkan ikon dan teks
  Widget _buildNavButton({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final bool isActive = _currentIndex == index;
    final Color activeColor = Theme.of(context).primaryColor;
    final Color inactiveColor = AppColors.textSecondary;
    final Color color = isActive ? activeColor : inactiveColor;

    return InkWell(
      onTap: () => _onBottomNavTapped(index),
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
