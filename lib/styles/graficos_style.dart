
import 'package:flutter/material.dart';

class GraficosStyle {
  // Cores principais
  static const Color background = Color(0xFF121418);
  static const Color surface = Color(0xFF1E222B);
  static const Color border = Color(0xFF2A2E3D);

  // Azul principal
  static const Color primary = Color(0xFF3B82F6);
  static const Color primaryDark = Color(0xFF1E3A8A);
  static const Color primaryMedium = Color(0xFF1D4ED8);

  // Textos
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.white70;
  static const Color textMuted = Colors.grey;

  // Cores financeiras
  static const Color income = Color(0xFF22A06B);
  static const Color expense = Color(0xFFD9443A);
  static const Color warning = Color(0xFFE0A030);

  // Cores dos gráficos
  static const List<Color> chartColors = [
    Color(0xFF4F7BE0),
    Color(0xFFE0A040),
    Color(0xFF2BA3A0),
    Color(0xFFD45BA0),
    Color(0xFF8DBA4E),
    Color(0xFF8A8F98),
  ];

  // Gradientes
  static const LinearGradient headerGradient = LinearGradient(
    colors: [primaryDark, primaryMedium],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient actionButtonGradient = LinearGradient(
    colors: [primary, primaryMedium],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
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

  // Estilos de texto
  static const TextStyle headerTitle = TextStyle(
    color: textPrimary,
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle headerSubtitle = TextStyle(
    color: textSecondary,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle cardLabel = TextStyle(
    color: textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle cardValue = TextStyle(
    color: textPrimary,
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle totalAmount = TextStyle(
    color: textPrimary,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle chartPlaceholder = TextStyle(
    color: textMuted,
    fontSize: 12,
  );

  static const TextStyle categoryTitle = TextStyle(
    color: textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle categoryAmount = TextStyle(
    color: textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle periodChipSelected = TextStyle(
    color: Colors.white,
    fontWeight: FontWeight.bold,
    fontSize: 13,
  );

  static const TextStyle periodChipUnselected = TextStyle(
    color: textMuted,
    fontWeight: FontWeight.bold,
    fontSize: 13,
  );

  // Decoração padrão dos cards
  static BoxDecoration cardDecoration = BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(radiusMedium),
    border: Border.all(color: border),
  );

  // Decoração dos botões
  static BoxDecoration selectedButtonDecoration = BoxDecoration(
    gradient: actionButtonGradient,
    borderRadius: BorderRadius.circular(radiusSmall),
  );

  // Tema dos gráficos
  static const Color chartGrid = Color(0xFF2A2E3D);
  static const Color chartLabels = Colors.white70;
}
