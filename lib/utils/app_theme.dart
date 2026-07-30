import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central place for colors, text styles and spacing so every screen
/// stays visually consistent with the shared UI frame board.
class AppColors {
  static const Color primary = Color(0xFFFF7A00); // orange
  static const Color secondaryGreen = Color(0xFF4CAF50); // light green
  static const Color darkGreen = Color(0xFF2E7D32); // dark green (app name)
  static const Color cream = Color(0xFFFFF3E0); // cream/peach background chip
  static const Color textDark = Color(0xFF333333);
  static const Color textGrey = Color(0xFF757575);
  static const Color border = Color(0xFFBDBDBD);
  static const Color chipBg = Color(0xFFEEEEEE);
  static const Color white = Color(0xFFFFFFFF);
  static const Color scaffoldBg = Color(0xFFFAF9F7);
  static const Color cardShadow = Color(0x14000000);
  static const Color favouriteRed = Color(0xFFE53935);
  static const Color star = Color(0xFFFFA726);
}

class AppTextStyles {
  static TextStyle title = GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w600, // SemiBold
    color: AppColors.textDark,
  );

  static TextStyle subTitle = GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textDark,
  );

  static TextStyle body = GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textDark,
  );

  static TextStyle label = GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textGrey,
  );
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double radius = 16;
  static const double radiusSm = 12;
  static const double radiusLg = 20;
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.scaffoldBg,
    primaryColor: AppColors.primary,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.secondaryGreen,
    ),
    fontFamily: GoogleFonts.poppins().fontFamily,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.scaffoldBg,
      elevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: AppColors.textDark),
      titleTextStyle: AppTextStyles.title,
    ),
  );
}