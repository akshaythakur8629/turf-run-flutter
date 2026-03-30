import 'package:flutter/material.dart';

class AppTheme {
  // Primary Colors
  static const primaryEmeraldLight = Color(0xFF10B981);
  static const primaryEmeraldDark = Color(0xFF4ADE80);

  // Gray/Zinc Colors
  static const zinc950 = Color(0xFF09090B);
  static const zinc900 = Color(0xFF18181B);
  static const zinc800 = Color(0xFF27272A);
  static const zinc500 = Color(0xFF71717A);
  static const zinc400 = Color(0xFFA1A1AA);

  static const _inter = 'Inter';

  static TextTheme _buildTextTheme(TextTheme base) {
    return base.apply(fontFamily: _inter);
  }

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: _inter,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryEmeraldLight,
      brightness: Brightness.light,
      primary: primaryEmeraldLight,
      onPrimary: Colors.white,
      secondary: primaryEmeraldLight,
      surface: Colors.white,
      onSurface: const Color(0xFF111827),
      surfaceContainerHighest: const Color(0xFFE5E7EB),
      onSurfaceVariant: const Color(0xFF6B7280),
      outline: const Color(0xFFE5E7EB),
    ),
    textTheme: _buildTextTheme(ThemeData.light().textTheme),
    scaffoldBackgroundColor: const Color(0xFFF3F4F6),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Color(0xFF111827),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: primaryEmeraldLight,
      unselectedItemColor: Color(0xFF6B7280),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: _inter,
    colorScheme: const ColorScheme.dark(
      primary: primaryEmeraldDark,
      onPrimary: Colors.black,
      secondary: primaryEmeraldDark,
      surface: zinc900,
      onSurface: Colors.white,
      surfaceContainerHighest: zinc800,
      onSurfaceVariant: zinc400,
      outline: zinc800,
      surfaceDim: zinc950,
    ),
    textTheme: _buildTextTheme(ThemeData.dark().textTheme),
    scaffoldBackgroundColor: zinc950,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: zinc900,
      selectedItemColor: primaryEmeraldDark,
      unselectedItemColor: zinc500,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );
}
