
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/transacao_model.dart';
import '../../services/transacao_services.dart';
import '../../styles/home_style.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TransacaoService _transacaoService = TransacaoService();

  DateTime _mesSelecionado = DateTime.now();

  String _filtroRecentes = 'Todas';
  String? _categoriaSelecionada;

  final List<String> _meses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril',
    'Maio', 'Junho', 'Julho', 'Agosto',
    'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];

  final List<String> _listaCategorias = [
    'Casa', 'Mercado', 'Transporte', 'Lazer', 'Saúde', 'Outros',
  ];


  Stream<String> _buscarNomeUsuario() {
    final usuario = FirebaseAuth.instance.currentUser;

    if (usuario == null) {
      return Stream.value('Usuário');
    }

    return FirebaseDatabase.instance
        .ref('usuarios/${usuario.uid}')
        .onValue
        .map((event) {
      final dados = event.snapshot.value;

      if (dados is Map) {
        final nomePreferido =
            dados['nomePreferido']?.toString().trim() ?? '';

        final nome = dados['nome']?.toString().trim() ?? '';

        if (nomePreferido.isNotEmpty) return nomePreferido;
        if (nome.isNotEmpty) return nome;
      }

      return 'Usuário';
    });
  }


  String _formatarMoeda(double valor) {
    final negativo = valor < 0;
    final absoluto = valor.abs();
    final partes = absoluto.toStringAsFixed(2).split('.');
    final inteiro = partes[0];
    final centavos = partes[1];

    final buffer = StringBuffer();

    for (int i = 0; i < inteiro.length; i++) {
      final posicaoReversa = inteiro.length - i;

      if (i > 0 && posicaoReversa % 3 == 0) {
        buffer.write('.');
      }

      buffer.write(inteiro[i]);
    }

    return '${negativo ? '-' : ''}R\$ ${buffer.toString()},$centavos';
  }

  IconData _iconeCategoria(String categoria) {
    switch (categoria) {
      case 'Casa':
        return Icons.home_rounded;
      case 'Mercado':
        return Icons.shopping_cart_rounded;
      case 'Transporte':
        return Icons.directions_car_rounded;
      case 'Lazer':
        return Icons.sports_esports_rounded;
      case 'Saúde':
        return Icons.favorite_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  String _formatarDataCurta(DateTime data) {
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');

    return '$dia/$mes';
  }

  // Confirmação antes de excluir
  Future<void> _confirmarExclusao(TransacaoModel item) async {
    if (item.id == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: HomeStyle.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Excluir registro?',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Deseja remover "${item.descricao}" (${_formatarMoeda(item.valor)})?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await _transacaoService.excluirTransacao(item.id!);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registro excluído com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao excluir: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Modal para editar registro
  void _abrirModalEdicao(TransacaoModel item) {
    final valorController = TextEditingController(
      text: item.valor.toStringAsFixed(2).replaceAll('.', ','),
    );

    final descricaoController = TextEditingController(
      text: item.descricao,
    );

    String tipoAtual = item.tipo;

    String categoriaAtual = _listaCategorias.contains(item.categoria)
        ? item.categoria
        : 'Outros';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: HomeStyle.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, atualizarModal) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Alterar Registro',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            atualizarModal(() {
                              tipoAtual = 'despesa';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: tipoAtual == 'despesa'
                                  ? Colors.redAccent
                                  : HomeStyle.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Despesa',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            atualizarModal(() {
                              tipoAtual = 'receita';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: tipoAtual == 'receita'
                                  ? Colors.green
                                  : HomeStyle.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'Receita',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: valorController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Valor (R\$)',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: descricaoController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Descrição',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<String>(
                    value: categoriaAtual,
                    dropdownColor: HomeStyle.surface,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Categoria',
                      labelStyle: TextStyle(color: Colors.white70),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white24),
                      ),
                    ),
                    items: _listaCategorias.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      );
                    }).toList(),
                    onChanged: (novaCat) {
                      if (novaCat != null) {
                        atualizarModal(() {
                          categoriaAtual = novaCat;
                        });
                      }
                    },
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeStyle.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        final novoValor = double.tryParse(
                          valorController.text.trim().replaceAll(',', '.'),
                        );

                        if (novoValor == null || novoValor <= 0) return;

                        final editado = TransacaoModel(
                          id: item.id,
                          tipo: tipoAtual,
                          valor: novoValor,
                          categoria: categoriaAtual,
                          descricao: descricaoController.text.trim().isEmpty
                              ? categoriaAtual
                              : descricaoController.text.trim(),
                          data: item.data,
                        );

                        Navigator.pop(context);

                        await _transacaoService.atualizarTransacao(editado);

                        if (!mounted) return;

                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text('Registro atualizado!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      child: const Text(
                        'Salvar Alterações',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeStyle.background,
      body: SafeArea(
        child: StreamBuilder<List<TransacaoModel>>(
          stream: _transacaoService.listarTransacoesStream(),
          builder: (context, snapshot) {
            final todasTransacoes = snapshot.data ?? [];

            final transacoesDoMes = todasTransacoes.where((t) {
              return t.data.month == _mesSelecionado.month &&
                  t.data.year == _mesSelecionado.year;
            }).toList();

            double totalDespesas = 0;
            double totalReceitas = 0;

            for (final t in transacoesDoMes) {
              if (t.tipo == 'despesa') {
                totalDespesas += t.valor;
              } else {
                totalReceitas += t.valor;
              }
            }

            final saldoAtual = totalReceitas - totalDespesas;

            final recentes = [...transacoesDoMes]
              ..sort((a, b) => b.data.compareTo(a.data));

            final categoriasDisponiveis = transacoesDoMes
                .map((t) => t.categoria)
                .toSet()
                .toList()
              ..sort();

            final recentesFiltradas = recentes.where((t) {
              if (_filtroRecentes == 'Receitas') {
                return t.tipo == 'receita';
              }

              if (_filtroRecentes == 'Despesas') {
                return t.tipo == 'despesa';
              }

              if (_filtroRecentes == 'Por categoria') {
                return _categoriaSelecionada == null ||
                    t.categoria == _categoriaSelecionada;
              }

              return true;
            }).toList();

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cabeçalho
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: HomeStyle.paddingLarge,
                    ),
                    height: 70,
                    decoration: const BoxDecoration(
                      gradient: HomeStyle.headerGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(HomeStyle.radiusHeader),
                        bottomRight: Radius.circular(HomeStyle.radiusHeader),
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child:
                      StreamBuilder<String>(
                        stream: _buscarNomeUsuario(),
                        builder: (context, userSnapshot) {
                          final nome = userSnapshot.data ?? 'Usuário';

                          return Text(
                            'Olá, $nome!',
                            style: HomeStyle.headerSubtitle.copyWith(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),

                    ),
                  ),

                  const SizedBox(height: HomeStyle.paddingLarge),
                  const SizedBox(height: HomeStyle.paddingMedium),

                  // Seletor de mês e ano
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HomeStyle.paddingLarge,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () async {
                        int mesTemporario = _mesSelecionado.month;
                        int anoTemporario = _mesSelecionado.year;

                        final selecionado = await showDialog<DateTime>(
                          context: context,
                          builder: (context) {
                            return StatefulBuilder(
                              builder: (context, atualizarDialog) {
                                return AlertDialog(
                                  backgroundColor: HomeStyle.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  title: const Text(
                                    'Selecionar período',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      DropdownButtonFormField<int>(
                                        value: mesTemporario,
                                        dropdownColor: HomeStyle.surface,
                                        decoration: const InputDecoration(
                                          labelText: 'Mês',
                                          labelStyle: TextStyle(
                                            color: Colors.white70,
                                          ),
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Colors.white24,
                                            ),
                                          ),
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        items: List.generate(12, (index) {
                                          return DropdownMenuItem(
                                            value: index + 1,
                                            child: Text(_meses[index]),
                                          );
                                        }),
                                        onChanged: (valor) {
                                          if (valor != null) {
                                            atualizarDialog(() {
                                              mesTemporario = valor;
                                            });
                                          }
                                        },
                                      ),

                                      const SizedBox(height: 20),

                                      DropdownButtonFormField<int>(
                                        value: anoTemporario,
                                        dropdownColor: HomeStyle.surface,
                                        decoration: const InputDecoration(
                                          labelText: 'Ano',
                                          labelStyle: TextStyle(
                                            color: Colors.white70,
                                          ),
                                          enabledBorder: UnderlineInputBorder(
                                            borderSide: BorderSide(
                                              color: Colors.white24,
                                            ),
                                          ),
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        items: List.generate(16, (index) {
                                          final ano = 2020 + index;

                                          return DropdownMenuItem(
                                            value: ano,
                                            child: Text('$ano'),
                                          );
                                        }),
                                        onChanged: (valor) {
                                          if (valor != null) {
                                            atualizarDialog(() {
                                              anoTemporario = valor;
                                            });
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: const Text(
                                        'Cancelar',
                                        style: TextStyle(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: HomeStyle.primary,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(
                                          context,
                                          DateTime(
                                            anoTemporario,
                                            mesTemporario,
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        'Confirmar',
                                        style: TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );

                        if (selecionado != null) {
                          setState(() {
                            _mesSelecionado = selecionado;
                            _categoriaSelecionada = null;
                          });
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: HomeStyle.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                '${_meses[_mesSelecionado.month - 1]} de ${_mesSelecionado.year}',
                                textAlign: TextAlign.center,
                                style: HomeStyle.yearTitle,
                              ),
                              const Positioned(
                                right: 0,
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Card de saldo, despesas e receitas
                  Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: HomeStyle.paddingLarge,
                    ),
                    padding: const EdgeInsets.all(HomeStyle.paddingXLarge),
                    decoration: BoxDecoration(
                      color: HomeStyle.surface,
                      borderRadius: BorderRadius.circular(
                        HomeStyle.radiusLarge,
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: HomeStyle.primary.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.account_balance_wallet_rounded,
                                color: HomeStyle.primary,
                                size: 30,
                              ),
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Saldo Atual',
                                    style: HomeStyle.cardLabel,
                                  ),
                                  const SizedBox(height: 5),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      _formatarMoeda(saldoAtual),
                                      style: HomeStyle.totalAmount.copyWith(
                                        color: saldoAtual < 0
                                            ? Colors.redAccent
                                            : HomeStyle.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: HomeStyle.paddingXLarge),

                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.red.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.arrow_downward_rounded,
                                      color: Colors.redAccent,
                                      size: 25,
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Despesas',
                                      style: HomeStyle.cardLabel,
                                    ),
                                    const SizedBox(height: 5),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _formatarMoeda(totalDespesas),
                                        style: HomeStyle.totalAmount,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.green.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.green.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.arrow_upward_rounded,
                                      color: Colors.greenAccent,
                                      size: 25,
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Receitas',
                                      style: HomeStyle.cardLabel,
                                    ),
                                    const SizedBox(height: 5),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _formatarMoeda(totalReceitas),
                                        style: HomeStyle.totalAmount,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: HomeStyle.paddingXLarge),
                      ],
                    ),
                  ),

                  const SizedBox(height: HomeStyle.paddingXLarge),

                  // Recentes
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: HomeStyle.paddingLarge,
                    ),
                    child: Text(
                      'Recentes',
                      style: HomeStyle.sectionTitle,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Filtros
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HomeStyle.paddingLarge,
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        'Todas',
                        'Receitas',
                        'Despesas',
                        'Por categoria',
                      ].map((filtro) {
                        final selecionado = _filtroRecentes == filtro;

                        return ChoiceChip(
                          label: Text(filtro),
                          selected: selecionado,
                          onSelected: (_) {
                            setState(() {
                              _filtroRecentes = filtro;
                              _categoriaSelecionada = null;
                            });
                          },
                          selectedColor: HomeStyle.primary,
                          backgroundColor: HomeStyle.surface,
                          labelStyle: TextStyle(
                            color: selecionado
                                ? Colors.white
                                : Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          side: BorderSide.none,
                          showCheckmark: false,
                        );
                      }).toList(),
                    ),
                  ),

                  // Seletor de categoria
                  if (_filtroRecentes == 'Por categoria')
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        HomeStyle.paddingLarge,
                        10,
                        HomeStyle.paddingLarge,
                        12,
                      ),
                      child: DropdownButtonFormField<String>(
                        value: _categoriaSelecionada,
                        hint: const Text(
                          'Todas as categorias',
                          style: TextStyle(color: Colors.white70),
                        ),
                        dropdownColor: HomeStyle.surface,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Categoria',
                          labelStyle: const TextStyle(
                            color: Colors.white70,
                          ),
                          filled: true,
                          fillColor: HomeStyle.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: categoriasDisponiveis.map((categoria) {
                          return DropdownMenuItem<String>(
                            value: categoria,
                            child: Text(categoria),
                          );
                        }).toList(),
                        onChanged: (categoria) {
                          setState(() {
                            _categoriaSelecionada = categoria;
                          });
                        },
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Lista de movimentações
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (snapshot.hasError)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(
                        horizontal: HomeStyle.paddingLarge,
                      ),
                      padding: const EdgeInsets.all(HomeStyle.paddingLarge),
                      child: const Text(
                        'Não foi possível carregar as movimentações.',
                        textAlign: TextAlign.center,
                        style: HomeStyle.cardLabel,
                      ),
                    )
                  else if (recentesFiltradas.isEmpty)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(
                          horizontal: HomeStyle.paddingLarge,
                        ),
                        padding: const EdgeInsets.all(HomeStyle.paddingLarge),
                        decoration: BoxDecoration(
                          color: HomeStyle.surface,
                          borderRadius: BorderRadius.circular(
                            HomeStyle.radiusMedium,
                          ),
                        ),
                        child: Text(
                          recentes.isEmpty
                              ? 'Nenhum registro neste mês.'
                              : 'Nenhuma movimentação encontrada neste filtro.',
                          textAlign: TextAlign.center,
                          style: HomeStyle.cardLabel,
                        ),
                      )
                    else
                      ...recentesFiltradas.map((item) {
                        final isDespesa = item.tipo == 'despesa';

                        return Container(
                          margin: const EdgeInsets.only(
                            left: HomeStyle.paddingLarge,
                            right: HomeStyle.paddingLarge,
                            bottom: 10,
                          ),
                          padding: const EdgeInsets.only(
                            left: HomeStyle.paddingMedium,
                            top: 12,
                            bottom: 12,
                            right: 4,
                          ),
                          decoration: BoxDecoration(
                            color: HomeStyle.surface,
                            borderRadius: BorderRadius.circular(
                              HomeStyle.radiusMedium,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: (isDespesa
                                      ? Colors.redAccent
                                      : Colors.greenAccent)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                    HomeStyle.radiusSmall,
                                  ),
                                ),
                                child: Icon(
                                  _iconeCategoria(item.categoria),
                                  color: isDespesa
                                      ? Colors.redAccent
                                      : Colors.greenAccent,
                                  size: HomeStyle.iconMedium,
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.descricao,
                                      style: HomeStyle.categoryTitle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.categoria} • ${_formatarDataCurta(item.data)}',
                                      style: const TextStyle(
                                        color: HomeStyle.textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              Flexible(
                                child: Text(
                                  '${isDespesa ? '-' : '+'} ${_formatarMoeda(item.valor)}',
                                  overflow: TextOverflow.ellipsis,
                                  style: HomeStyle.categoryAmount.copyWith(
                                    color: isDespesa
                                        ? Colors.redAccent
                                        : Colors.greenAccent,
                                  ),
                                ),
                              ),

                              PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.white70,
                                  size: 20,
                                ),
                                color: HomeStyle.surface,
                                onSelected: (opcao) {
                                  if (opcao == 'editar') {
                                    _abrirModalEdicao(item);
                                  } else if (opcao == 'excluir') {
                                    _confirmarExclusao(item);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'editar',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.edit_rounded,
                                          color: Colors.blueAccent,
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Alterar',
                                          style: TextStyle(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'excluir',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_rounded,
                                          color: Colors.redAccent,
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Excluir',
                                          style: TextStyle(
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
