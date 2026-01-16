import 'package:flutter/material.dart';

class AppColors {
  // Primary Gradient Colors
  static const Color tealStart = Color(0xFF2EE6E6);
  static const Color cyanEnd = Color(0xFF3AD9FF);

  // Secondary Accent (Sponsors)
  static const Color coralRed = Color(0xFFFF4D5A);

  // Baground Colors
  static const Color background = Color(0xFFFFFFFF);
  static const Color cardBackground = Color(0xFFF8F9FB);

  // Text Colors
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF7A7A7A);

  // Border Colors
  static const Color inputBorder = Color(0xFFE0E0E0);

  // Method to get the primary gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [tealStart, cyanEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  // Method to get the teal border/glow color (using the start color for simplicity or a mix)
  static const Color tealAccent = tealStart;
}
