import "package:flutter/material.dart";
import "package:google_fonts/google_fonts.dart";

class AppTheme {
  static const Color primary = Color(0xFF211F26);
  static const Color primaryDark = Color(0xFF000000);
  static const Color surface = Color(0xFFF7F9FC);
  static const Color surfaceVariant = Color(0xFFF3F4F6);
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1A1D2D);
  static const Color onSurfaceMuted = Color(0xFF6B7280);
  static const Color tagStyle = Color(0xFF1E88E5);
  static const Color tagScene = Color(0xFF43A047);
  static const Color tagLight = Color(0xFFFB8C00);
  static const Color tagModel = Color(0xFF8E24AA);
  static const Color syncUpdated = Color(0xFFFB8C00);
  static const Color syncDone = Color(0xFF43A047);
  static const Color syncNone = Color(0xFF9CA3AF);
  static const Color starColor = Color(0xFFFFB300);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: Color(0xFFFF6B00),
        surface: surface,
        surfaceContainerHighest: surfaceVariant,
        onSurface: onSurface,
        outline: Color(0xFFE5E7EB),
      ),
      scaffoldBackgroundColor: surface,
      cardColor: cardColor,
      textTheme: GoogleFonts.notoSansScTextTheme(
        ThemeData.light().textTheme.copyWith(
          headlineLarge: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: onSurface),
          headlineMedium: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: onSurface),
          titleMedium: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: onSurface),
          bodyMedium: const TextStyle(fontSize: 14, color: onSurface),
          bodySmall: const TextStyle(fontSize: 12, color: onSurfaceMuted),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: cardColor,
        selectedItemColor: primary,
        unselectedItemColor: onSurfaceMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: cardColor,
        foregroundColor: onSurface,
        elevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: onSurface),
        iconTheme: IconThemeData(color: onSurface),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primary, width: 2)),
        hintStyle: const TextStyle(color: onSurfaceMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      dividerColor: const Color(0xFFE5E7EB),
    );
  }

  static Color namespaceColor(String prefix) {
    switch (prefix) {
      case "@": return tagStyle;
      case "#": return tagScene;
      case r"$": return tagLight;
      case "%": return tagModel;
      default: return onSurfaceMuted;
    }
  }
}