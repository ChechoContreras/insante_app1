// lib/utils/theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // ── Colores institucionales INSANTE ───────────────────
  static const Color primaryBlue      = Color(0xFF003087);
  static const Color primaryBlueDark  = Color(0xFF001F5B);
  static const Color primaryBlueMid   = Color(0xFF1A4DA0);
  static const Color accentYellow     = Color(0xFFF5C400);
  static const Color accentYellowDark = Color(0xFFD4A800);
  static const Color alertRed         = Color(0xFFCC0000);
  static const Color alertOrange      = Color(0xFFE65C00);
  static const Color successGreen     = Color(0xFF2E7D32);
  static const Color lightBackground  = Color(0xFFF5F5E8);
  static const Color cardWhite        = Color(0xFFFFFFFF);
  static const Color dividerGray      = Color(0xFFDDDDDD);
  static const Color textDark         = Color(0xFF1A1A1A);
  static const Color textMid          = Color(0xFF555555);
  static const Color textLight        = Color(0xFF888888);

  // Prioridad colores
  static const Color prioAlta   = Color(0xFFCC0000);
  static const Color prioMedia  = Color(0xFFE65C00);
  static const Color prioBaja   = Color(0xFF2E7D32);

  // ── Aliases ───────────────────────────────────────────
  static const Color primary        = primaryBlue;
  static const Color primaryLight   = primaryBlueMid;
  static const Color accent         = accentYellow;
  static const Color accentLight    = accentYellowDark;
  static const Color danger         = alertRed;
  static const Color warning        = alertOrange;
  static const Color success        = successGreen;
  static const Color surface        = lightBackground;
  static const Color cardBg         = cardWhite;
  static const Color divider        = dividerGray;
  static const Color textPrimary    = textDark;
  static const Color textSecondary  = textMid;

  // Aliases cortos usados en otras vistas
  static const Color navy   = primaryBlue;
  static const Color cream  = lightBackground;
  static const Color gold   = accentYellow;
  static const Color alert  = alertRed;

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBlue,
      primary: primaryBlue,
      secondary: accentYellow,
      error: alertRed,
      surface: cardWhite,
    ),
    scaffoldBackgroundColor: lightBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryBlue,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: primaryBlue,
        side: const BorderSide(color: primaryBlue),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: dividerGray),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: dividerGray),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryBlue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: alertRed),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      labelStyle: const TextStyle(color: textMid),
    ),
    cardTheme: CardThemeData(
      color: cardWhite,
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: primaryBlue.withOpacity(0.1),
      selectedColor: primaryBlue,
      labelStyle: const TextStyle(fontSize: 12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: primaryBlue,
      selectedItemColor: accentYellow,
      unselectedItemColor: Colors.white60,
      selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      unselectedLabelStyle: TextStyle(fontSize: 11),
      type: BottomNavigationBarType.fixed,
    ),
    dividerTheme: const DividerThemeData(color: dividerGray, thickness: 1),
    fontFamily: 'Roboto',
  );

  // getter 'theme' como alias de lightTheme
  static ThemeData get theme => lightTheme;

  // ── Helpers de prioridad ──────────────────────────────
  static Color priorityColor(String? prioridad) {
    switch (prioridad) {
      case 'alta':  return prioAlta;
      case 'media': return prioMedia;
      case 'baja':  return prioBaja;
      default:      return prioBaja;
    }
  }

  static IconData priorityIcon(String? prioridad) {
    switch (prioridad) {
      case 'alta':  return Icons.priority_high;
      case 'media': return Icons.remove;
      case 'baja':  return Icons.arrow_downward;
      default:      return Icons.circle_outlined;
    }
  }

  static String priorityLabel(String? prioridad) {
    switch (prioridad) {
      case 'alta':  return 'URGENTE';
      case 'media': return 'MEDIA';
      case 'baja':  return 'NORMAL';
      default:      return '';
    }
  }
}