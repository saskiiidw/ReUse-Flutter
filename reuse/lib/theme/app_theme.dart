import 'package:flutter/material.dart';

/// Skema warna dan tema Material 3 — port 1:1 dari `Color.kt` & `Theme.kt`.
/// Dynamic color dinonaktifkan sesuai §3.11.
class AppTheme {
  AppTheme._();

  // Primary Brand Direction Colors
  static const Color deepBlue = Color(0xFF1565C0);
  static const Color primaryBlue = Color(0xFF1976D2);
  static const Color lightBlue = Color(0xFF42A5F5);

  /// Selective Blue Gradient (untuk LogoHeader / brand accent)
  static const LinearGradient brandBlueGradient = LinearGradient(
    colors: [deepBlue, primaryBlue, lightBlue],
  );

  // Material 3 Light Roles
  static const Color _primaryLight = Color(0xFF1976D2);
  static const Color _onPrimaryLight = Colors.white;
  static const Color _primaryContainerLight = Color(0xFFDCE3F9);
  static const Color _onPrimaryContainerLight = Color(0xFF001944);

  static const Color _secondaryLight = Color(0xFF555F71);
  static const Color _onSecondaryLight = Colors.white;
  static const Color _secondaryContainerLight = Color(0xFFD9E3F8);
  static const Color _onSecondaryContainerLight = Color(0xFF121C2B);

  static const Color _surfaceLight = Color(0xFFF8F9FF);
  static const Color _onSurfaceLight = Color(0xFF191C20);
  static const Color _surfaceVariantLight = Color(0xFFE0E2EC);
  static const Color _onSurfaceVariantLight = Color(0xFF43474E);
  static const Color _outlineLight = Color(0xFF74777F);

  // Material 3 Dark Roles
  static const Color _primaryDark = Color(0xFF9ECAFF);
  static const Color _onPrimaryDark = Color(0xFF00326B);
  static const Color _primaryContainerDark = Color(0xFF004895);
  static const Color _onPrimaryContainerDark = Color(0xFFDCE3F9);

  static const Color _secondaryDark = Color(0xFFBDC7DC);
  static const Color _onSecondaryDark = Color(0xFF273141);
  static const Color _secondaryContainerDark = Color(0xFF3E4758);
  static const Color _onSecondaryContainerDark = Color(0xFFD9E3F8);

  static const Color _surfaceDark = Color(0xFF111318);
  static const Color _onSurfaceDark = Color(0xFFE2E2E9);
  static const Color _surfaceVariantDark = Color(0xFF43474E);
  static const Color _onSurfaceVariantDark = Color(0xFFC4C6D0);
  static const Color _outlineDark = Color(0xFF8E9099);

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: _primaryLight,
    onPrimary: _onPrimaryLight,
    primaryContainer: _primaryContainerLight,
    onPrimaryContainer: _onPrimaryContainerLight,
    secondary: _secondaryLight,
    onSecondary: _onSecondaryLight,
    secondaryContainer: _secondaryContainerLight,
    onSecondaryContainer: _onSecondaryContainerLight,
    surface: _surfaceLight,
    onSurface: _onSurfaceLight,
    surfaceContainerHighest: _surfaceVariantLight,
    onSurfaceVariant: _onSurfaceVariantLight,
    outline: _outlineLight,
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
  );

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: _primaryDark,
    onPrimary: _onPrimaryDark,
    primaryContainer: _primaryContainerDark,
    onPrimaryContainer: _onPrimaryContainerDark,
    secondary: _secondaryDark,
    onSecondary: _onSecondaryDark,
    secondaryContainer: _secondaryContainerDark,
    onSecondaryContainer: _onSecondaryContainerDark,
    surface: _surfaceDark,
    onSurface: _onSurfaceDark,
    surfaceContainerHighest: _surfaceVariantDark,
    onSurfaceVariant: _onSurfaceVariantDark,
    outline: _outlineDark,
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
  );

  static ThemeData get lightTheme => _buildTheme(lightColorScheme);

  static ThemeData get darkTheme => _buildTheme(darkColorScheme);

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
