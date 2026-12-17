
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../styles/graficos_style.dart';
import '../../models/transacao_model.dart';
import '../../services/transacao_services.dart';


enum Periodo { dia, semana, mes }

class Categoria {
  final String nome;
  final double valor;
  final Color cor;
  const Categoria(this.nome, this.valor, this.cor);
}

class PontoHistorico {
  final String rotulo;
  final double renda;
  final double gastos;
  const PontoHistorico(this.rotulo, this.renda, this.gastos);
}


class DadosPeriodo {
  final String titulo;
  final double renda;
  final List<Categoria> categorias;
  final List<PontoHistorico> historico;
  final List<TransacaoModel> transacoes;

  const DadosPeriodo(
      this.titulo,
      this.renda,
      this.categorias,
      this.historico, [
        this.transacoes = const [],
      ]);

  double get total =>
      categorias.fold(0, (s, c) => s + c.valor);
}


const _cores = [
  Color(0xFF4F7BE0), Color(0xFFE0A040), Color(0xFF2BA3A0),
  Color(0xFFD45BA0), Color(0xFF8DBA4E), Color(0xFF8A8F98),
];


final _brl = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$', decimalDigits: 0);

// DADOS DE EXEMPLO
DadosPeriodo dadosExemplo(Periodo p) {
  List<Categoria> cats(List<double> valores) => [
    for (var i = 0; i < valores.length; i++)
      if (valores[i] > 0)
        Categoria(
          [
            'Moradia',
            'Alimentação',
            'Transporte',
            'Lazer',
            'Saúde',
            'Outros'
          ][i],
          valores[i],
          _cores[i],
        ),
  ];

  switch (p) {
    case Periodo.dia:
      return DadosPeriodo(
        'Hoje',
        173,
        cats([0, 62, 18, 45, 0, 12]),
        const [
          PontoHistorico('Seg', 173, 120),
          PontoHistorico('Ter', 173, 95),
          PontoHistorico('Qua', 173, 210),
          PontoHistorico('Qui', 173, 80),
          PontoHistorico('Sex', 173, 137),
        ],
      );

    case Periodo.semana:
      return DadosPeriodo(
        'Esta semana',
        1213,
        cats([0, 260, 120, 190, 85, 40]),
        const [
          PontoHistorico('S1', 1213, 1650),
          PontoHistorico('S2', 1213, 820),
          PontoHistorico('S3', 1213, 910),
          PontoHistorico('S4', 1213, 695),
        ],
      );

    case Periodo.mes:
      return DadosPeriodo(
        'Novembro 2026',
        5200,
        cats([1650, 980, 520, 410, 290, 230]),
        const [
          PontoHistorico('Jul', 5000, 4300),
          PontoHistorico('Ago', 5000, 5250),
          PontoHistorico('Set', 5200, 4100),
          PontoHistorico('Out', 5200, 4600),
          PontoHistorico('Nov', 5200, 4080),
        ],
      );
  }
}

// TELA DE GRÁFICOS
class GraficosPage extends StatefulWidget {
  const GraficosPage({super.key});

  @override
  State<GraficosPage> createState() => _GraficosPageState();
}


class _GraficosPageState extends State<GraficosPage> {
  Periodo _periodo = Periodo.mes;
  int? _tocada;
  final TransacaoService _transacaoService = TransacaoService();

  DateTime _inicioDoPeriodo(Periodo periodo) {
    final agora = DateTime.now();

    switch (periodo) {
      case Periodo.dia:
        return DateTime(agora.year, agora.month, agora.day);

      case Periodo.semana:
        return DateTime(
          agora.year,
          agora.month,
          agora.day - (agora.weekday - 1),
        );

      case Periodo.mes:
        return DateTime(agora.year, agora.month, 1);
    }
  }

  List<TransacaoModel> _filtrarTransacoes(List<TransacaoModel> transacoes,) {
    final inicio = _inicioDoPeriodo(_periodo);
    final agora = DateTime.now();

    return transacoes.where((transacao) {
      return !transacao.data.isBefore(inicio) &&
          !transacao.data.isAfter(agora);
    }).toList();
  }

  double _somarPorTipo(List<TransacaoModel> transacoes,
      String tipo,) {
    return transacoes
        .where((transacao) => transacao.tipo == tipo)
        .fold(0.0, (total, transacao) => total + transacao.valor);
  }


  List<Categoria> _agruparPorCategoria(List<TransacaoModel> transacoes,) {
    final totais = <String, double>{};

    for (final transacao in transacoes) {
      if (transacao.tipo == 'despesa') {
        totais[transacao.categoria] =
            (totais[transacao.categoria] ?? 0) + transacao.valor;
      }
    }

    final categorias = totais.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return [
      for (var i = 0; i < categorias.length; i++)
        Categoria(
          categorias[i].key,
          categorias[i].value,
          _cores[i % _cores.length],
        ),
    ];
  }


  DadosPeriodo _montarDadosPeriodo(List<TransacaoModel> transacoes) {
    final filtradas = _filtrarTransacoes(transacoes);

    final renda = _somarPorTipo(filtradas, 'receita');
    final categorias = _agruparPorCategoria(filtradas);

    final inicio = _inicioDoPeriodo(_periodo);
    final historico = <PontoHistorico>[];

    if (_periodo == Periodo.dia) {
      // Divide o dia em seis períodos de quatro horas.
      for (var i = 0; i < 6; i++) {
        final inicioFaixa = inicio.add(Duration(hours: i * 4));
        final fimFaixa = inicioFaixa.add(const Duration(hours: 4));

        final itens = filtradas.where((t) =>
        !t.data.isBefore(inicioFaixa) &&
            t.data.isBefore(fimFaixa)).toList();

        historico.add(
          PontoHistorico(
            '${(i * 4).toString().padLeft(2, '0')}h',
            _somarPorTipo(itens, 'receita'),
            _somarPorTipo(itens, 'despesa'),
          ),
        );
      }
    } else if (_periodo == Periodo.semana) {
      // Mostra os valores de cada dia da semana.
      const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

      for (var i = 0; i < 7; i++) {
        final inicioDia = inicio.add(Duration(days: i));
        final fimDia = inicioDia.add(const Duration(days: 1));

        final itens = filtradas.where((t) =>
        !t.data.isBefore(inicioDia) &&
            t.data.isBefore(fimDia)).toList();

        historico.add(
          PontoHistorico(
            dias[i],
            _somarPorTipo(itens, 'receita'),
            _somarPorTipo(itens, 'despesa'),
          ),
        );
      }
    } else {
      // Agrupa o mês em semanas.
      final diasNoMes = DateTime(
        inicio.year,
        inicio.month + 1,
        0,
      ).day;

      final quantidadeSemanas = (diasNoMes + 6) ~/ 7;

      for (var i = 0; i < quantidadeSemanas; i++) {
        final inicioSemana = inicio.add(Duration(days: i * 7));
        final fimSemana = inicioSemana.add(const Duration(days: 7));

        final itens = filtradas.where((t) =>
        !t.data.isBefore(inicioSemana) &&
            t.data.isBefore(fimSemana)).toList();

        historico.add(
          PontoHistorico(
            'Sem ${i + 1}',
            _somarPorTipo(itens, 'receita'),
            _somarPorTipo(itens, 'despesa'),
          ),
        );
      }
    }

    return DadosPeriodo(
      _periodo == Periodo.dia
          ? 'Hoje'
          : _periodo == Periodo.semana
          ? 'Esta semana'
          : 'Este mês',
      renda,
      categorias,
      historico,
      filtradas,
    );
  }



@override
  Widget build(BuildContext context) {
return StreamBuilder<List<TransacaoModel>>(
stream: _transacaoService.listarTransacoesStream(),
builder: (context, snapshot) {
if (snapshot.hasError) {
return const Center(
child: Text('Erro ao carregar as transações.'),
);
}

if (!snapshot.hasData) {
return const Center(
child: CircularProgressIndicator(),
);
}

final d = _montarDadosPeriodo(snapshot.data!);

    final ordenadas = [...d.categorias]
      ..sort((a, b) => b.valor.compareTo(a.valor));

    final maior = ordenadas.isNotEmpty
        ? ordenadas.first
        : const Categoria('Sem gastos', 0, Colors.grey);
    final saldo = d.renda - d.total;

    final pct = d.renda > 0
        ? (d.total / d.renda * 100).round()
        : 0;

    final destaque = _tocada != null &&
        _tocada! >= 0 &&
        _tocada! < d.categorias.length
        ? d.categorias[_tocada!]
        : maior;

    final movimentacoes = [...d.transacoes]
      ..sort((a, b) => b.data.compareTo(a.data));

    return Scaffold(
      backgroundColor: GraficosStyle.background,

      // Cabeçalho seguindo o padrão da Home
      appBar: AppBar(
        title: const Text(
          'Análise financeira',
          style: GraficosStyle.headerTitle,
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: GraficosStyle.headerGradient,
          ),
        ),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(
          GraficosStyle.paddingLarge,
        ),
        children: [

          // SELETOR DE PERÍODO
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: GraficosStyle.surface,
              borderRadius: BorderRadius.circular(
                GraficosStyle.radiusMedium,
              ),
              border: Border.all(
                color: GraficosStyle.border,
              ),
            ),
            child: SegmentedButton<Periodo>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: Periodo.dia,
                  label: Text('Dia'),
                  icon: Icon(Icons.today_rounded, size: 17),
                ),
                ButtonSegment(
                  value: Periodo.semana,
                  label: Text('Semana'),
                  icon: Icon(Icons.date_range_rounded, size: 17),
                ),
                ButtonSegment(
                  value: Periodo.mes,
                  label: Text('Mês'),
                  icon: Icon(Icons.calendar_month_rounded, size: 17),
                ),
              ],
              selected: {_periodo},
              onSelectionChanged: (s) {
                setState(() {
                  _periodo = s.first;
                  _tocada = null;
                });
              },
              style: ButtonStyle(
                backgroundColor:
                WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return GraficosStyle.primary;
                  }
                  return Colors.transparent;
                }),
                foregroundColor:
                WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return GraficosStyle.textSecondary;
                }),
                side: WidgetStatePropertyAll(
                  BorderSide.none,
                ),
                textStyle: const WidgetStatePropertyAll(
                  TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // PERÍODO ANALISADO
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                color: GraficosStyle.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                d.titulo,
                style: GraficosStyle.headerSubtitle,
              ),
            ],
          ),

          const SizedBox(height: 18),

          // RESUMO FINANCEIRO
          Row(
            children: [
              Expanded(
                child: _resumo(
                  'Renda',
                  _brl.format(d.renda),
                  GraficosStyle.textPrimary,
                  Icons.account_balance_wallet_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _resumo(
                  'Gastos',
                  _brl.format(d.total),
                  GraficosStyle.expense,
                  Icons.trending_down_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _resumo(
                  saldo >= 0 ? 'Sobrou' : 'Faltou',
                  _brl.format(saldo.abs()),
                  saldo >= 0
                      ? GraficosStyle.income
                      : GraficosStyle.expense,
                  saldo >= 0
                      ? Icons.trending_up_rounded
                      : Icons.warning_rounded,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // CONSUMO DA RENDA
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quanto da sua renda você utilizou?',
                  style: GraficosStyle.sectionTitle,
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total utilizado',
                      style: GraficosStyle.cardLabel,
                    ),
                    Text(
                      '$pct%',
                      style: GraficosStyle.totalAmount.copyWith(
                        fontSize: 23,
                        color: pct > 90
                            ? GraficosStyle.expense
                            : pct > 75
                            ? GraficosStyle.warning
                            : GraficosStyle.income,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: SizedBox(
                    height: 13,
                    child: Row(
                      children: [
                        for (final c in ordenadas)
                          Expanded(
                            flex: (c.valor * 100).round().clamp(1, 1000000),
                            child: Container(color: c.cor),
                          ),

                        if (saldo > 0)
                          Expanded(
                            flex: (saldo * 100).round().clamp(1, 1000000),
                            child: Container(
                              color: GraficosStyle.border,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // GASTOS POR CATEGORIA
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gastos por categoria',
                  style: GraficosStyle.sectionTitle,
                ),

                const SizedBox(height: 12),

                SizedBox(
                  height: 240,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 65,

                          pieTouchData: PieTouchData(
                            touchCallback: (event, response) {
                              setState(() {
                                _tocada =
                                event.isInterestedForInteractions
                                    ? response
                                    ?.touchedSection
                                    ?.touchedSectionIndex
                                    : null;
                              });
                            },
                          ),

                          sections: [
                            for (var i = 0;
                            i < d.categorias.length;
                            i++)
                              PieChartSectionData(
                                value: d.categorias[i].valor,
                                showTitle: false,
                                color: d.categorias[i].cor.withOpacity(
                                  _tocada == null || _tocada == i
                                      ? 1
                                      : 0.35,
                                ),
                                radius: _tocada == i ? 35 : 29,
                              ),
                          ],
                        ),
                      ),

                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            destaque.nome,
                            style: GraficosStyle.cardLabel.copyWith(
                              color: GraficosStyle.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _brl.format(destaque.valor),
                            style: GraficosStyle.cardValue.copyWith(
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            d.renda > 0
                                ? '${(destaque.valor / d.renda * 100).round()}% da renda'
                                : '0% da renda',
                            style: GraficosStyle.chartPlaceholder,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // DESTAQUE DO MAIOR GASTO
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: GraficosStyle.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(
                      GraficosStyle.radiusSmall,
                    ),
                    border: Border.all(
                      color: GraficosStyle.primary.withOpacity(0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: GraficosStyle.warning,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: const TextStyle(
                              color: GraficosStyle.textSecondary,
                              fontSize: 12,
                            ),
                            children: [
                              const TextSpan(
                                text: 'Seu maior gasto foi com ',
                              ),
                              TextSpan(
                                text: maior.nome,
                                style: const TextStyle(
                                  color: GraficosStyle.textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: d.total > 0
                                    ? ': ${(maior.valor / d.total * 100).round()}% do total.'
                                    : ': 0% do total.',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // RANKING POR CATEGORIA
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ranking de gastos',
                  style: GraficosStyle.sectionTitle,
                ),

                const SizedBox(height: 5),

                const Text(
                  'Distribuição em relação à sua renda',
                  style: GraficosStyle.chartPlaceholder,
                ),

                const SizedBox(height: 18),

                for (final c in ordenadas)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 17),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 5,
                              backgroundColor: c.cor,
                            ),

                            const SizedBox(width: 9),

                            Expanded(
                              child: Text(
                                c.nome,
                                overflow: TextOverflow.ellipsis,
                                style: GraficosStyle.categoryTitle,
                              ),
                            ),

                            Text(
                              '${_brl.format(c.valor)} · ${d.renda > 0 ? (c.valor / d.renda * 100).round() : 0}%',
                              style: GraficosStyle.categoryAmount.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 9),

                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: d.renda > 0
                                ? (c.valor / d.renda).clamp(0.0, 1.0)
                                : 0,
                            minHeight: 8,
                            color: c.cor,
                            backgroundColor: GraficosStyle.background,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // MOVIMENTAÇÕES DO PERÍODO
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Movimentações do período',
                  style: GraficosStyle.sectionTitle,
                ),

                const SizedBox(height: 5),

                const Text(
                  'Receitas e despesas registradas',
                  style: GraficosStyle.chartPlaceholder,
                ),

                const SizedBox(height: 16),

                if (movimentacoes.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 25),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            color: GraficosStyle.textSecondary,
                            size: 35,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Nenhuma movimentação neste período.',
                            style: GraficosStyle.chartPlaceholder,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (var i = 0; i < movimentacoes.length; i++) ...[
                    Builder(
                      builder: (context) {
                        final t = movimentacoes[i];
                        final receita = t.tipo == 'receita';
                        final cor = receita
                            ? GraficosStyle.income
                            : GraficosStyle.expense;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: cor.withOpacity(0.12),
                                child: Icon(
                                  receita
                                      ? Icons.arrow_downward_rounded
                                      : Icons.arrow_upward_rounded,
                                  color: cor,
                                  size: 19,
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.descricao.isEmpty
                                          ? t.categoria
                                          : t.descricao,
                                      style: GraficosStyle.categoryTitle,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${t.categoria} • ${DateFormat('dd/MM/yyyy').format(t.data)}',
                                      style: GraficosStyle.chartPlaceholder,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(width: 8),

                              Text(
                                '${receita ? '+' : '-'}${_brl.format(t.valor)}',
                                style: GraficosStyle.categoryAmount.copyWith(
                                  color: cor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    if (i < movimentacoes.length - 1)
                      Divider(color: GraficosStyle.border),
                  ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // RENDA X GASTOS
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Renda x gastos',
                  style: GraficosStyle.sectionTitle,
                ),

                const SizedBox(height: 5),

                const Text(
                  'Compare seus ganhos e despesas',
                  style: GraficosStyle.chartPlaceholder,
                ),

                const SizedBox(height: 18),

                SizedBox(
                  height: 240,
                  child: BarChart(
                    BarChartData(
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: GraficosStyle.chartGrid,
                            strokeWidth: 1,
                          );
                        },
                      ),

                      borderData: FlBorderData(show: false),

                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),

                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 42,
                            getTitlesWidget: (v, _) {
                              return Text(
                                v >= 1000
                                    ? '${(v / 1000).toStringAsFixed(1)}k'
                                    : v.toInt().toString(),
                                style: GraficosStyle.chartPlaceholder,
                              );
                            },
                          ),
                        ),

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) {
                              final indice = v.toInt();

                              if (indice < 0 ||
                                  indice >= d.historico.length) {
                                return const SizedBox.shrink();
                              }

                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  d.historico[indice].rotulo,
                                  style: GraficosStyle.chartPlaceholder,
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      barGroups: [
                        for (var i = 0; i < d.historico.length; i++)
                          BarChartGroupData(
                            x: i,
                            barsSpace: 5,
                            barRods: [
                              BarChartRodData(
                                toY: d.historico[i].renda,
                                color: GraficosStyle.income,
                                width: 12,
                                borderRadius: BorderRadius.circular(4),
                              ),

                              BarChartRodData(
                                toY: d.historico[i].gastos,
                                width: 12,
                                borderRadius: BorderRadius.circular(4),
                                color: d.historico[i].gastos >
                                    d.historico[i].renda
                                    ? GraficosStyle.expense
                                    : GraficosStyle.primary,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: GraficosStyle.income,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Renda',
                      style: GraficosStyle.chartPlaceholder,
                    ),
                    const SizedBox(width: 18),
                    Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: GraficosStyle.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Gastos',
                      style: GraficosStyle.chartPlaceholder,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
},
);
}

  // CARD PADRÃO
  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(
        GraficosStyle.paddingMedium,
      ),
      decoration: GraficosStyle.cardDecoration,
      child: child,
    );
  }

  // CARDS DO RESUMO FINANCEIRO
  Widget _resumo(
      String rotulo,
      String valor,
      Color cor,
      IconData icone,
      ) {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icone,
            color: cor,
            size: 19,
          ),

          const SizedBox(height: 10),

          Text(
            rotulo,
            style: GraficosStyle.cardLabel,
          ),

          const SizedBox(height: 5),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: GraficosStyle.cardValue.copyWith(
                color: cor,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

