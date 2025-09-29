import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Legacy AppColors class for backward compatibility
class AppColors {
  static Color get primaryColor => AppTheme.lagonaPrimaryOrange;
}

class AppTheme {
  // LAGONA Color Palette (HSL values converted to Flutter Color)
  static const Color lagonaPrimaryOrange = Color(0xFFFEBF59); // 44 85% 67%
  static const Color lagonaPrimaryYellow = Color(0xFFFFD700); // 51 100% 50%
  static const Color lagonaDeepBlack = Color(0xFF1A1A1A); // 0 0% 10%
  static const Color lagonaPureWhite = Color(0xFFFFFFFF); // 0 0% 100%

  // Extended LAGONA color palette
  static const Color lagonaOrangeLight = Color(0xFFFED996);
  static const Color lagonaOrangeDark = Color(0xFFFDB940);
  static const Color lagonaYellowLight = Color(0xFFFFE033);
  static const Color lagonaYellowDark = Color(0xFFE6C200);
  static const Color lagonaPrimaryBlue = Color(0xFF2563EB);

  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFEF8354);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Neutral colors
  static const Color neutral50 = Color(0xFFFAFAFA);
  static const Color neutral100 = Color(0xFFF5F5F5);
  static const Color neutral200 = Color(0xFFE5E5E5);
  static const Color neutral300 = Color(0xFFD4D4D4);
  static const Color neutral400 = Color(0xFFA3A3A3);
  static const Color neutral500 = Color(0xFF737373);
  static const Color neutral600 = Color(0xFF525252);
  static const Color neutral700 = Color(0xFF404040);
  static const Color neutral800 = Color(0xFF262626);
  static const Color neutral900 = Color(0xFF171717);

  // LAGONA Gradient
  static const LinearGradient lagonaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lagonaPrimaryOrange, lagonaPrimaryYellow],
    stops: [0.0, 1.0],
  );

  // LAGONA Shadow
  static List<BoxShadow> get lagonaShadow => [
    BoxShadow(
      color: lagonaPrimaryOrange.withValues(alpha: 0.1),
      offset: const Offset(0, 10),
      blurRadius: 25,
      spreadRadius: -3,
    ),
    BoxShadow(
      color: lagonaPrimaryOrange.withValues(alpha: 0.05),
      offset: const Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -2,
    ),
  ];

  // LAGONA Large Shadow
  static List<BoxShadow> get lagonaShadowLarge => [
    BoxShadow(
      color: lagonaPrimaryOrange.withValues(alpha: 0.25),
      offset: const Offset(0, 25),
      blurRadius: 50,
      spreadRadius: -12,
    ),
  ];

  // Glass morphism effect
  static BoxDecoration get glassCardDecoration => BoxDecoration(
    color: Colors.white.withValues(alpha: 0.95),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.1),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // Light Theme
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: GoogleFonts.inter().fontFamily,
    
    // Color Scheme
    colorScheme: ColorScheme.fromSeed(
      seedColor: lagonaPrimaryOrange,
      brightness: Brightness.light,
      primary: lagonaPrimaryOrange,
      secondary: lagonaPrimaryYellow,
      surface: neutral50,
      error: error,
    ),

    // App Bar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: lagonaDeepBlack,
      ),
      iconTheme: const IconThemeData(
        color: lagonaDeepBlack,
        size: 24,
      ),
    ),

    // Card Theme
    cardTheme: CardThemeData(
      color: lagonaPureWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: neutral200, width: 1),
      ),
      shadowColor: lagonaPrimaryOrange.withValues(alpha: 0.1),
    ),

    // Elevated Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: lagonaPrimaryOrange,
        foregroundColor: lagonaPureWhite,
        elevation: 0,
        shadowColor: lagonaPrimaryOrange.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Text Button Theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: lagonaPrimaryOrange,
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Outlined Button Theme
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: lagonaPrimaryOrange,
        side: const BorderSide(color: lagonaPrimaryOrange, width: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: neutral100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: neutral200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: neutral200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: lagonaPrimaryOrange, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      labelStyle: GoogleFonts.inter(
        fontSize: 16,
        color: neutral600,
      ),
      hintStyle: GoogleFonts.inter(
        fontSize: 16,
        color: neutral400,
      ),
    ),

    // Bottom Navigation Bar Theme
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: lagonaPureWhite,
      selectedItemColor: lagonaPrimaryOrange,
      unselectedItemColor: neutral400,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
      selectedLabelStyle: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
    ),

    // Text Theme
    textTheme: GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: lagonaDeepBlack,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: lagonaDeepBlack,
      ),
      displaySmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: lagonaDeepBlack,
      ),
      headlineLarge: GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: lagonaDeepBlack,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: lagonaDeepBlack,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: lagonaDeepBlack,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: lagonaDeepBlack,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: lagonaDeepBlack,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: lagonaDeepBlack,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: neutral700,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: neutral600,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: neutral500,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: lagonaDeepBlack,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: neutral600,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: neutral500,
      ),
    ),

    // Divider Theme
    dividerTheme: DividerThemeData(
      color: neutral200,
      thickness: 1,
      space: 1,
    ),

    // Icon Theme
    iconTheme: const IconThemeData(
      color: neutral600,
      size: 24,
    ),
  );

  // Dark Theme (Optional - for future use)
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: GoogleFonts.inter().fontFamily,
    
    colorScheme: ColorScheme.fromSeed(
      seedColor: lagonaPrimaryOrange,
      brightness: Brightness.dark,
      primary: lagonaPrimaryOrange,
      secondary: lagonaPrimaryYellow,
    ),
  );
}

// Extension for gradient text
extension GradientText on Text {
  Widget gradient() {
    return ShaderMask(
      shaderCallback: (bounds) => AppTheme.lagonaGradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: this,
    );
  }
}