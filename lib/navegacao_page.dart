
import 'package:flutter/material.dart';

import 'widgets/menu_inferior.dart';
import 'pages/home/home_page.dart';
import 'pages/graficos/graficos_page.dart';
import 'pages/registro/registro_page.dart';
import 'pages/usuario/usuario_page.dart';

class NavegacaoPage extends StatefulWidget {
  const NavegacaoPage({super.key});

  @override
  State<NavegacaoPage> createState() => _NavegacaoPageState();
}

class _NavegacaoPageState extends State<NavegacaoPage> {
  int _paginaSelecionada = 0;

  final List<int> _historico = [];

  late final List<Widget> _paginas = [
    const HomePage(),
    const GraficosPage(),
    RegistroPage(
      voltarParaHome: _voltarParaHome,
    ),
    const UsuarioPage(),
  ];

  void _selecionarPagina(int index) {
    if (index == _paginaSelecionada) return;

    setState(() {
      _historico.add(_paginaSelecionada);
      _paginaSelecionada = index;
    });
  }

  Future<bool> _voltar() async {
    if (_historico.isNotEmpty) {
      setState(() {
        _paginaSelecionada = _historico.removeLast();
      });
      return false;
    }

    if (_paginaSelecionada != 0) {
      setState(() {
        _paginaSelecionada = 0;
      });
      return false;
    }

    // Se já estiver na página inicial, permite sair do aplicativo.
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _voltar,
      child: Scaffold(
        body: IndexedStack(
          index: _paginaSelecionada,
          children: _paginas,
        ),
        bottomNavigationBar: MenuInferior(
          paginaSelecionada: _paginaSelecionada,
          aoSelecionar: _selecionarPagina,
        ),
        floatingActionButton: _paginaSelecionada == 0
            ? FloatingActionButton(
          onPressed: () {
            _selecionarPagina(2);
          },
          backgroundColor: const Color(0xFF0874A5),
          foregroundColor: Colors.white,
          elevation: 6,
          shape: const CircleBorder(),
          child: const Icon(
            Icons.add,
            size: 32,
          ),
        )
            : null,

        floatingActionButtonLocation:
        FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  void _voltarParaHome() {
    if (!mounted) return;

    setState(() {
      _paginaSelecionada = 0;
      _historico.clear();
    });
  }

}
