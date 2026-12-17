import 'package:flutter/material.dart';

class RegistroStyle {
  // Paleta de Cores (baseada na imagem)
  static const Color backgroundDark = Color(0xFF121418);
  static const Color cardDark = Color(0xFF1E222B);
  static const Color inputDark = Color(0xFF161920);

  static const Color primaryBlueStart = Color(0xFF1D4ED8);
  static const Color primaryBlueEnd = Color(0xFF2563EB);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color bottomNavBlue = Color(0xFF0077B6);

  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9CA3AF);

  // Decoração do Header Superior Azul
  static const BoxDecoration headerDecoration = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [primaryBlueStart, primaryBlueEnd],
    ),
    borderRadius: BorderRadius.only(
      bottomLeft: Radius.circular(28),
      bottomRight: Radius.circular(28),
    ),
  );

  // Decoração dos Cards Principais
  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardDark,
    borderRadius: BorderRadius.circular(20),
  );

  // Decoração de Ícone Quadrado Arredondado
  static BoxDecoration iconBoxDecoration({bool isSelected = false}) {
    return BoxDecoration(
      color: isSelected ? accentBlue : accentBlue.withOpacity(0.15),
      borderRadius: BorderRadius.circular(14),
    );
  }

  // Estilos de Texto
  static const TextStyle headerTitle = TextStyle(
    color: textPrimary,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle sectionLabel = TextStyle(
    color: textSecondary,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle amountInputText = TextStyle(
    color: textPrimary,
    fontSize: 32,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle cardTitle = TextStyle(
    color: textPrimary,
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  // Decoração dos Campos de Formulário
  static InputDecoration textFieldDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
      prefixIcon: Icon(icon, color: accentBlue, size: 20),
      filled: true,
      fillColor: inputDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: accentBlue, width: 1.5),
      ),
    );
  }

  // Estilo do Botão Principal de Salvar
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: accentBlue,
    foregroundColor: textPrimary,
    minimumSize: const Size(double.infinity, 54),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    elevation: 0,
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  );
}
