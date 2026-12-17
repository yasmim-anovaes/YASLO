import 'package:flutter/material.dart';

class HomeStyle {
  // Cores
  static const Color background = Color(0xFF121418);
  static const Color surface = Color(0xFF1E222B);
  static const Color border = Color(0xFF2A2E3D);

  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1E3A8A);
  static const Color primaryMedium = Color(0xFF1D4ED8);

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textMuted = Colors.grey;

  // Gradientes
  static const LinearGradient headerGradient = LinearGradient(
    colors: [primaryDark, primaryMedium],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient actionButtonGradient = LinearGradient(
    colors: [primary, primaryMedium],
  );

  // Espaçamentos
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 20.0;
  static const double paddingXLarge = 24.0;

  // Raios de borda
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 20.0;
  static const double radiusHeader = 28.0;

  // Ícones
  static const double iconMedium = 22.0;
  static const double iconLarge = 24.0;

  // Estilos de Texto
  static const TextStyle headerSubtitle = TextStyle(
    color: textSecondary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle headerActionLabel = TextStyle(
    color: textSecondary,
    fontSize: 11,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle periodChipSelected = TextStyle(
    color: textPrimary,
    fontWeight: FontWeight.bold,
    fontSize: 13,
  );

  static const TextStyle periodChipUnselected = TextStyle(
    color: textMuted,
    fontWeight: FontWeight.bold,
    fontSize: 13,
  );

  static const TextStyle yearTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static const TextStyle cardLabel = TextStyle(
    color: textMuted,
    fontSize: 14,
  );

  static const TextStyle totalAmount = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static const TextStyle categoryTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle categoryAmount = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );

  static const TextStyle chartPlaceholder = TextStyle(
    color: textMuted,
    fontSize: 12,
  );
}