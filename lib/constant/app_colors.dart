
import 'package:flutter/material.dart';

class AppColors {
  // Brand colors
  static const Color primary = Color(0xFF5695FE);
  static const Color primaryDark = Color(0xFF2563EB);
  static const Color accentCyan = Color(0xFF2BC8F1);

  static const Color primaryTxt = Color(0xFFFFFFFF);
  static const Color secTxt = Color(0xFF94A3B8);
  static const Color secBtn = Color(0xFF19203A);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, accentCyan],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Dark navy theme
  static const Color darkBg = Color(0xFF080D1A);
  static const Color darkSurface = Color(0xFF12192B);
  static const Color darkSurfaceElevated = Color(0xFF1A2540);
  static const Color darkBorder = Color(0xFF24324D);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Light theme
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0C1327);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Status colors
  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Shared UI dimensions
  static const double cardRadius = 16;
  static const double buttonRadius = 14;
  static const double chipRadius = 20;
}
