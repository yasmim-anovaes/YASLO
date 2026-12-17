
import 'package:flutter/material.dart';

class MenuInferior extends StatelessWidget {
  final int paginaSelecionada;
  final Function(int) aoSelecionar;

  const MenuInferior({
    super.key,
    required this.paginaSelecionada,
    required this.aoSelecionar,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: paginaSelecionada == 3 ? 2 : paginaSelecionada,
      onTap: (index) {
        aoSelecionar(index == 2 ? 3 : index);
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFF0874A5),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      selectedFontSize: 11,
      unselectedFontSize: 10,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          label: 'Início',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Análise',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Usuário',
        ),
      ],
    );
  }
}
