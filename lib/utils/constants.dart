import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Responsive Helper
double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;
double screenHeight(BuildContext context) => MediaQuery.of(context).size.height;

class AppColors {
  static const primary = Color(0xFF1E88E5);
  static const darkBg = Color(0xFF121212);
  static const cardBg = Color(0xFF1E1E1E);
  static const textLight = Colors.white;
  static const textGrey = Colors.grey;
}

class AppTextStyle {
  static TextStyle heading = GoogleFonts.googleSans(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textLight,
  );

  static TextStyle subheading = GoogleFonts.googleSans(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textLight,
  );

  static TextStyle body = GoogleFonts.googleSans(
    fontSize: 14,
    color: AppColors.textGrey,
  );
}
