// p/lib/utils/app_theme.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Impor Google Fonts

// Definisikan palet warna yang lebih modern
class AppColors {
  static const Color primaryColor = Color(0xFF5E56E7);
  static const Color primaryLight = Color(0xFF7C78ED);
  static const Color secondaryColor = Color(0xFF00D1FF);
  static const Color backgroundLight = Color(0xFFF7F7FA);
  static const Color backgroundDark = Color(0xFF16171B);
  static const Color cardDark = Color(0xFF1F222A);
  static const Color textPrimaryLight = Color(0xFF212121);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8A8A8E);
  static const Color expenseColor = Color(0xFFFD4A69);
  static const Color incomeColor = Color(0xFF34D399);

  // LANGKAH 1: Tambahkan daftar warna ini
  static const List<Color> chartColors = [
    Color(0xFF5394F5),
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFFFFD166),
    Color(0xFF9B59B6),
    Color(0xFF2ECC71),
    Color(0xFFF39C12),
    Color(0xFF3498DB),
    Color(0xFFE74C3C),
    Color(0xFF1ABC9C),
  ];
}

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.backgroundLight,
    fontFamily:
        GoogleFonts.inter()
            .fontFamily, // Gunakan font yang bersih seperti Inter
    appBarTheme: AppBarTheme(
      color: AppColors.primaryColor,
      elevation: 0,
      titleTextStyle: GoogleFonts.inter(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    textTheme: _lightTextTheme, // Gunakan TextTheme terpisah
    cardTheme: CardTheme(
      color: Colors.white,
      elevation: 8, // Sedikit lebih tinggi untuk efek shadow
      shadowColor: AppColors.primaryColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    elevatedButtonTheme: _elevatedButtonTheme(false),
    bottomNavigationBarTheme: _bottomNavBarTheme(false),
    // ... (dan properti lainnya)
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.primaryLight,
    scaffoldBackgroundColor: AppColors.backgroundDark,
    fontFamily: GoogleFonts.inter().fontFamily,
    appBarTheme: AppBarTheme(
      color: AppColors.backgroundDark,
      elevation: 0,
      titleTextStyle: GoogleFonts.inter(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    textTheme: _darkTextTheme,
    cardTheme: CardTheme(
      color: const Color(0xFF1F222A),
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
    elevatedButtonTheme: _elevatedButtonTheme(true),
    bottomNavigationBarTheme: _bottomNavBarTheme(true),
    // ... (dan properti lainnya)
  );
}

// Helper untuk TextTheme agar lebih rapi
const _lightTextTheme = TextTheme(
  // ... definisi TextTheme untuk tema terang
);

const _darkTextTheme = TextTheme(
  // ... definisi TextTheme untuk tema gelap
);

// Helper untuk ElevatedButtonTheme
ElevatedButtonThemeData _elevatedButtonTheme(bool isDark) {
  return ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      foregroundColor: isDark ? AppColors.textPrimaryDark : Colors.white,
      backgroundColor: isDark ? AppColors.primaryLight : AppColors.primaryColor,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );
}

// Helper untuk BottomNavBarTheme
BottomNavigationBarThemeData _bottomNavBarTheme(bool isDark) {
  return BottomNavigationBarThemeData(
    backgroundColor: isDark ? AppColors.backgroundDark : Colors.white,
    selectedItemColor: AppColors.primaryColor,
    unselectedItemColor: AppColors.textSecondary,
    selectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.bold),
    unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.normal),
    elevation: 10,
    type: BottomNavigationBarType.fixed,
  );
}
