import 'package:flutter/material.dart';

import '../../models/transacao_model.dart';

import '../../services/transacao_services.dart';

import '../../styles/registro_style.dart';

class RegistroPage extends StatefulWidget {
  final VoidCallback voltarParaHome;

  const RegistroPage({
    super.key,
    required this.voltarParaHome,
  });

  @override

  State<RegistroPage> createState() => _RegistroPageState();

}

class _RegistroPageState extends State<RegistroPage> {

  final TransacaoService _transacaoService = TransacaoService();

  final TextEditingController _valorController = TextEditingController();

  final TextEditingController _descricaoController = TextEditingController();

  bool isDespesa = true;

  int categoriaSelecionada = 0;

  DateTime _dataSelecionada = DateTime.now();

  bool _salvando = false;

  final categorias = [

    {'nome': 'Casa', 'icone': Icons.home_rounded},

    {'nome': 'Mercado', 'icone': Icons.shopping_cart_rounded},

    {'nome': 'Transporte', 'icone': Icons.directions_car_rounded},

    {'nome': 'Lazer', 'icone': Icons.sports_esports_rounded},

    {'nome': 'Saúde', 'icone': Icons.favorite_rounded},

    {'nome': 'Outros', 'icone': Icons.category_rounded},

  ];

  @override

  void dispose() {

    _valorController.dispose();

    _descricaoController.dispose();

    super.dispose();

  }

  String _formatarData(DateTime data) {

    final dia = data.day.toString().padLeft(2, '0');

    final mes = data.month.toString().padLeft(2, '0');

    final ano = data.year.toString();

    return '$dia/$mes/$ano';

  }


  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? escolhida = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('pt', 'BR'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF3B82F6),
              onPrimary: Colors.white,
              surface: Color(0xFF1E222B),
              onSurface: Colors.white,
            ),
            dialogBackgroundColor: const Color(0xFF1E222B),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: Color(0xFF3B82F6),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (escolhida != null) {
      setState(() {
        _dataSelecionada = escolhida;
      });
    }
  }


  Future<void> _salvarRegistro() async {

    if (_salvando) return;

    final textoValor = _valorController.text.trim().replaceAll(',', '.');

    final valor = double.tryParse(textoValor);

    if (valor == null || valor <= 0) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(

          content: Text('Informe um valor válido maior que zero.'),

          backgroundColor: Colors.red,

        ),

      );

      return;

    }

    setState(() => _salvando = true);

    try {

      final categoriaNome = categorias[categoriaSelecionada]['nome'] as String;

      final descricaoTexto = _descricaoController.text.trim();

      final novaTransacao = TransacaoModel(

        tipo: isDespesa ? 'despesa' : 'receita',

        valor: valor,

        categoria: categoriaNome,

        descricao: descricaoTexto.isEmpty ? categoriaNome : descricaoTexto,

        data: _dataSelecionada,

      );

      await _transacaoService.adicionarTransacao(novaTransacao);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(

            '${isDespesa ? 'Despesa' : 'Receita'} salva com sucesso!',

          ),

          backgroundColor: Colors.green,

        ),

      );

      _valorController.clear();

      _descricaoController.clear();

      setState(() {

        _dataSelecionada = DateTime.now();

        categoriaSelecionada = 0;

      });

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text('Erro ao salvar: $e'),

          backgroundColor: Colors.red,

        ),

      );

    } finally {

      if (mounted) {

        setState(() => _salvando = false);

      }

    }

  }

  @override

  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: RegistroStyle.backgroundDark,

      body: Column(

        children: [

          _buildHeader(context),

          Expanded(

            child: SingleChildScrollView(

              padding: const EdgeInsets.all(20),

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  _buildTypeSelector(),

                  const SizedBox(height: 20),

                  _buildAmountCard(),

                  const SizedBox(height: 24),

                  const Text('Categoria', style: RegistroStyle.cardTitle),

                  const SizedBox(height: 12),

                  _buildCategoryGrid(),

                  const SizedBox(height: 24),

                  const Text('Detalhes', style: RegistroStyle.cardTitle),

                  const SizedBox(height: 12),

                  _buildDetailsCard(context),

                  const SizedBox(height: 28),

                  SizedBox(

                    width: double.infinity,

                    child: ElevatedButton(

                      style: RegistroStyle.primaryButtonStyle,

                      onPressed: _salvando ? null : _salvarRegistro,

                      child: _salvando

                          ? const SizedBox(

                        height: 20,

                        width: 20,

                        child: CircularProgressIndicator(

                          color: Colors.white,

                          strokeWidth: 2,

                        ),

                      )

                          : const Text('Salvar Registro'),

                    ),

                  ),

                ],

              ),

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildHeader(BuildContext context) {

    return Container(

      width: double.infinity,

      padding: EdgeInsets.only(

        top: MediaQuery.of(context).padding.top + 16,

        bottom: 24,

        left: 12,

        right: 20,

      ),

      decoration: RegistroStyle.headerDecoration,

      child: Row(

        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [

          Row(

            children: [

              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: widget.voltarParaHome,
              ),

              const Text('Novo Registro', style: RegistroStyle.headerTitle),

            ],

          ),

          GestureDetector(

            onTap: () => setState(() => _dataSelecionada = DateTime.now()),

            child: Container(

              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

              decoration: BoxDecoration(

                color: Colors.white.withValues(alpha: 0.15),

                borderRadius: BorderRadius.circular(20),

              ),

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildTypeSelector() {

    return Row(

      children: [

        Expanded(

          child: GestureDetector(

            onTap: () => setState(() => isDespesa = true),

            child: Container(

              padding: const EdgeInsets.symmetric(vertical: 12),

              decoration: BoxDecoration(

                color: isDespesa

                    ? RegistroStyle.accentBlue

                    : RegistroStyle.cardDark,

                borderRadius: BorderRadius.circular(24),

              ),

              alignment: Alignment.center,

              child: Text(

                'Despesa',

                style: TextStyle(

                  color: isDespesa

                      ? RegistroStyle.textPrimary

                      : RegistroStyle.textSecondary,

                  fontWeight: FontWeight.w600,

                ),

              ),

            ),

          ),

        ),

        const SizedBox(width: 12),

        Expanded(

          child: GestureDetector(

            onTap: () => setState(() => isDespesa = false),

            child: Container(

              padding: const EdgeInsets.symmetric(vertical: 12),

              decoration: BoxDecoration(

                color: !isDespesa

                    ? RegistroStyle.accentBlue

                    : RegistroStyle.cardDark,

                borderRadius: BorderRadius.circular(24),

              ),

              alignment: Alignment.center,

              child: Text(

                'Receita',

                style: TextStyle(

                  color: !isDespesa

                      ? RegistroStyle.textPrimary

                      : RegistroStyle.textSecondary,

                  fontWeight: FontWeight.w600,

                ),

              ),

            ),

          ),

        ),

      ],

    );

  }

  Widget _buildAmountCard() {

    return Container(

      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: RegistroStyle.cardDecoration,

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Text(

            isDespesa ? 'Valor da Despesa' : 'Valor da Receita',

            style: RegistroStyle.sectionLabel,

          ),

          const SizedBox(height: 8),

          Row(

            children: [

              const Text('R\$ ', style: RegistroStyle.amountInputText),

              Expanded(

                child: TextField(

                  controller: _valorController,

                  keyboardType: const TextInputType.numberWithOptions(decimal: true),

                  style: RegistroStyle.amountInputText,

                  decoration: const InputDecoration(

                    hintText: '0,00',

                    hintStyle: TextStyle(

                      color: RegistroStyle.textSecondary,

                      fontSize: 32,

                      fontWeight: FontWeight.bold,

                    ),

                    border: InputBorder.none,

                    isDense: true,

                    contentPadding: EdgeInsets.zero,

                  ),

                ),

              ),

            ],

          ),

        ],

      ),

    );

  }

  Widget _buildCategoryGrid() {

    return Container(

      padding: const EdgeInsets.all(16),

      decoration: RegistroStyle.cardDecoration,

      child: GridView.builder(

        shrinkWrap: true,

        physics: const NeverScrollableScrollPhysics(),

        itemCount: categorias.length,

        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(

          crossAxisCount: 3,

          mainAxisSpacing: 14,

          crossAxisSpacing: 14,

          childAspectRatio: 1.1,

        ),

        itemBuilder: (context, index) {

          final isSelected = categoriaSelecionada == index;

          final item = categorias[index];

          return GestureDetector(

            onTap: () => setState(() => categoriaSelecionada = index),

            child: Column(

              mainAxisAlignment: MainAxisAlignment.center,

              children: [

                Container(

                  width: 48,

                  height: 48,

                  decoration: RegistroStyle.iconBoxDecoration(

                    isSelected: isSelected,

                  ),

                  child: Icon(

                    item['icone'] as IconData,

                    color: isSelected

                        ? RegistroStyle.textPrimary

                        : RegistroStyle.accentBlue,

                  ),

                ),

                const SizedBox(height: 6),

                Text(

                  item['nome'] as String,

                  style: TextStyle(

                    color: isSelected

                        ? RegistroStyle.textPrimary

                        : RegistroStyle.textSecondary,

                    fontSize: 12,

                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,

                  ),

                ),

              ],

            ),

          );

        },

      ),

    );

  }

  Widget _buildDetailsCard(BuildContext context) {

    return Container(

      padding: const EdgeInsets.all(16),

      decoration: RegistroStyle.cardDecoration,

      child: Column(

        children: [

          TextField(

            controller: _descricaoController,

            style: const TextStyle(color: RegistroStyle.textPrimary),

            decoration: RegistroStyle.textFieldDecoration(

              hint: 'Descrição (ex: Conta de luz)',

              icon: Icons.edit_note_rounded,

            ),

          ),

          const SizedBox(height: 12),

          TextField(

            readOnly: true,

            style: const TextStyle(color: RegistroStyle.textPrimary),

            decoration: RegistroStyle.textFieldDecoration(

              hint: _formatarData(_dataSelecionada),

              icon: Icons.event_rounded,

            ),

            onTap: () => _selecionarData(context),

          ),

        ],

      ),

    );

  }

}
