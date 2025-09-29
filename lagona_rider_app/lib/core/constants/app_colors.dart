import 'package:flutter/material.dart';

class AppColors {
  // LAGONA Express Brand Colors (from logo)
  static const Color primaryOrange = Color(0xFFFEBD59);
  static const Color primaryYellow = Color(0xFFFFD700);
  static const Color deepBlack = Color(0xFF1A1A1A);
  static const Color pureWhite = Color(0xFFFFFFFF);
  
  // Rider-specific primary color (teal)
  static const Color riderPrimary = Color(0xFF4ECDC4);
  static const Color riderAccent = Color(0xFF4ECDC4);
  
  // Gradient Colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryOrange, Color(0xFFFED567)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  static const LinearGradient riderGradient = LinearGradient(
    colors: [riderPrimary, Color(0xFF45B7D1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Functional Colors
  static const Color background = Color(0xFFFFFBF5); // Warm white
  static const Color surface = Color(0xFFFFFFFE);
  static const Color cardBackground = Color(0xFFFFFAF0);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFF999999);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  
  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53E3E);
  static const Color info = Color(0xFF2196F3);
  
  // Delivery Status Colors
  static const Color available = Color(0xFF4CAF50);
  static const Color busy = Color(0xFFFF9800);
  static const Color offline = Color(0xFF757575);
  static const Color enRoute = Color(0xFF2196F3);
  
  // Role-specific Colors
  static const Color customerAccent = Color(0xFFFEBD59);
  static const Color merchantAccent = Color(0xFF45B7D1);
  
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