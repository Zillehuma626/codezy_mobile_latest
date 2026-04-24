import 'package:flutter/material.dart';
import 'codezy_colors.dart';

class CodezyTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: CodezyColors.primaryPurple,
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Roboto', // Or your preferred font
      
      // Standardize Button Styles
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CodezyColors.primaryPurple,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),

      // Standardize Input Styles
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CodezyColors.inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: CodezyColors.primaryPurple, width: 2),
        ),
      ),
    );
  }
}