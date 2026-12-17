
import 'package:flutter/material.dart';

class UsuarioStyle {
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

  // Cores de ações
  static const Color success = Color(0xFF22A06B);
  static const Color danger = Color(0xFFD9443A);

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

  // Avatar
  static const double avatarRadius = 32.0;

  static const TextStyle avatarText = TextStyle(
    color: textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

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

  static const TextStyle userName = TextStyle(
    color: textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle fieldLabel = TextStyle(
    color: textMuted,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle fieldValue = TextStyle(
    color: textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle buttonText = TextStyle(
    color: textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.bold,
  );

  // Decoração padrão dos cards
  static BoxDecoration cardDecoration = BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.circular(radiusMedium),
    border: Border.all(color: border),
  );

  // Decoração do avatar
  static BoxDecoration avatarDecoration = const BoxDecoration(
    gradient: headerGradient,
    shape: BoxShape.circle,
  );

  // Decoração dos campos
  static InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: textMuted),
      filled: true,
      fillColor: background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusSmall),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusSmall),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusSmall),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusSmall),
        borderSide: const BorderSide(color: danger),
      ),
    );
  }

  // Botão de salvar
  static ButtonStyle primaryButton = FilledButton.styleFrom(
    backgroundColor: primary,
    foregroundColor: textPrimary,
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSmall),
    ),
  );

  // Botão de cancelar
  static ButtonStyle secondaryButton = OutlinedButton.styleFrom(
    foregroundColor: textSecondary,
    side: const BorderSide(color: border),
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSmall),
    ),
  );

  // Botão de sair
  static ButtonStyle logoutButton = OutlinedButton.styleFrom(
    foregroundColor: danger,
    side: const BorderSide(color: danger),
    padding: const EdgeInsets.symmetric(vertical: 14),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSmall),
    ),
  );
}
