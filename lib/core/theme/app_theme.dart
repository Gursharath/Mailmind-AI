import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors
  static const Color darkBackground = Color(0xFF090A0F);
  static const Color darkCardBackground = Color(0xFF151821);
  static const Color darkAccent = Color(0xFF38BDF8); // Electric Cyan
  static const Color darkSecondaryText = Color(0xFF8E929E);
  static const Color darkBorder = Color(0xFF262936);

  static const Color lightBackground = Color(0xFFF5F7FA);
  static const Color lightCardBackground = Color(0xFFFFFFFF);
  static const Color lightAccent = Color(0xFF0284C7);
  static const Color lightSecondaryText = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE2E8F0);

  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkCardBackground,
      dividerColor: darkBorder,
      colorScheme: const ColorScheme.dark(
        primary: darkAccent,
        secondary: darkAccent,
        surface: darkCardBackground,
      ),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
        bodyMedium: GoogleFonts.inter(
          textStyle: const TextStyle(color: Colors.white, fontSize: 14),
        ),
        bodySmall: GoogleFonts.inter(
          textStyle: const TextStyle(color: darkSecondaryText, fontSize: 12),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
    );
  }

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBackground,
      cardColor: lightCardBackground,
      dividerColor: lightBorder,
      colorScheme: const ColorScheme.light(
        primary: lightAccent,
        secondary: lightAccent,
        surface: lightCardBackground,
      ),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.light().textTheme).copyWith(
        bodyMedium: GoogleFonts.inter(
          textStyle: const TextStyle(color: Color(0xFF1E293B), fontSize: 14),
        ),
        bodySmall: GoogleFonts.inter(
          textStyle: const TextStyle(color: lightSecondaryText, fontSize: 12),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B),
        ),
        iconTheme: IconThemeData(color: Color(0xFF1E293B)),
      ),
    );
  }

  // Common glassmorphic container decoration
  static BoxDecoration glassDecoration({
    required BuildContext context,
    double radius = 16.0,
    double borderOpacity = 0.1,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark 
          ? Colors.white.withOpacity(0.03) 
          : Colors.black.withOpacity(0.02),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark 
            ? Colors.white.withOpacity(borderOpacity) 
            : Colors.black.withOpacity(borderOpacity),
        width: 1.0,
      ),
    );
  }
}
