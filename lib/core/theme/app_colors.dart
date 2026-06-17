import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primaryLight = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF4FC3F7);
  static const Color secondaryLight = Color(0xFF2E7D32);
  static const Color secondaryDark = Color(0xFF66BB6A);
  static const Color accentLight = Color(0xFFF57C00);
  static const Color accentDark = Color(0xFFFFB74D);
  static const Color urgenteLight = Color(0xFFD32F2F);
  static const Color urgenteDark = Color(0xFFEF5350);
  static const Color pendienteLight = Color(0xFFFBC02D);
  static const Color pendienteDark = Color(0xFFFFD54F);
  static const Color progresoLight = Color(0xFF1565C0);
  static const Color progresoDark = Color(0xFF42A5F5);
  static const Color resueltoLight = Color(0xFF2E7D32);
  static const Color resueltoDark = Color(0xFF81C784);
  static const Color surfaceDark = Color(0xFF0D1B2A);
  static const Color surfaceVariantDark = Color(0xFF1B2838);
  static const Color surfaceVariantLight = Color(0xFFF5F5F5);
  static const Color textPrimaryLight = Color(0xFF1A1A1A);
  static const Color textSecondaryLight = Color(0xFF666666);
  static const Color textOnDark = Color(0xFFE0E0E0);

  static const Color sistemasLight = Color(0xFF1565C0);
  static const Color sistemasDark = Color(0xFF64B5F6);
  static const Color mantenimientoLight = Color(0xFF2E7D32);
  static const Color mantenimientoDark = Color(0xFF81C784);
  static const Color internetLight = Color(0xFF00838F);
  static const Color internetDark = Color(0xFF4DD0E1);

  static Color textSecondary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF90A4AE)
          : const Color(0xFF666666);

  static Color textTertiary(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFB0B0B0)
          : const Color(0xFF999999);

  static Color iconInactive(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF78909C)
          : const Color(0xFF9E9E9E);
}
