import 'package:flutter/material.dart';

class CodezyColors {
  // Primary Gradient Colors (from your screenshot)
  static const Color primaryPurple = Color(0xFF8B5CF6); // Violet
  static const Color primaryPink = Color(0xFFEC4899);   // Pink
  
  // Text Colors
  static const Color textDark = Color(0xFF1F2937);
  static const Color textGrey = Color(0xFF6B7280);
  
  // UI Element Colors
  static const Color inputFill = Color(0xFFF3F4F6);
  static const Color white = Colors.white;

  // Gradient helper
  static const LinearGradient mainGradient = LinearGradient(
    colors: [primaryPurple, primaryPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}