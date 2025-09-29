import 'package:flutter/material.dart';

class AppColors {
  // LAGONA Express Brand Colors
  static const Color primaryOrange = Color(0xFFFEBD59);
  static const Color primaryYellow = Color(0xFFFFD700);
  
  // Shareholder-specific colors (Purple theme)
  static const Color shareholderAccent = Color(0xFF9C27B0);
  static const Color shareholderSecondary = Color(0xFFE1BEE7);
  static const Color shareholderLight = Color(0xFFF3E5F5);
  
  // Gradient Colors
  static const LinearGradient shareholderGradient = LinearGradient(
    colors: [shareholderAccent, Color(0xFFAB47BC)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryOrange, Color(0xFFFED567)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  // Functional Colors
  static const Color background = Color(0xFFFFFBF5);
  static const Color surface = Color(0xFFFFFFFE);
  static const Color cardBackground = Color(0xFFFFFAF0);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFF999999);
  
  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53E3E);
  static const Color info = Color(0xFF2196F3);
  
  // Financial Colors
  static const Color profit = Color(0xFF4CAF50);
  static const Color loss = Color(0xFFE53E3E);
  static const Color neutral = Color(0xFF9E9E9E);
  
  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF9C27B0),
    Color(0xFF673AB7),
    Color(0xFF3F51B5),
    Color(0xFF2196F3),
    Color(0xFF00BCD4),
    Color(0xFF009688),
    Color(0xFF4CAF50),
    Color(0xFF8BC34A),
  ];
  
  // Neutral Colors
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);
}