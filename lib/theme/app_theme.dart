import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF1E3A8A), // Tailwind blue-900
        primary: const Color(0xFF2563EB),   // Tailwind blue-600
        secondary: const Color(0xFFF59E0B), // Tailwind amber-500
        background: const Color(0xFFF3F4F6),// Tailwind gray-100
      ),
      useMaterial3: true,
      fontFamily: 'Roboto',
    );
  }
}
