import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // نفس ألوان مشروعك القديم بالظبط
  static const Color primaryDark = Color(0xFF002B5B); // --bg1
  static const Color primaryLight = Color(0xFF0066CC); // --bg2
  static const Color gold = Color(0xFFFFD86B); // --gold
  static const Color accent = Color(0xFF9FE0FF); // --accent
  static const Color cardBg = Color(0x14FFFFFF); // خلفية الكروت الشفافة

  // ألوان حالات الأعضاء
  static const Color paidGreen = Color(0xFF28A745); // قبض
  static const Color unpaidRed = Color(0xFFDC3545); // لسه ما قبضش

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      primaryColor: gold,
      textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: gold,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: primaryDark,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        ),
      ),
    );
  }
}