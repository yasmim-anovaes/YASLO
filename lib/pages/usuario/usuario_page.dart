import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import '../../styles/usuario_style.dart';
import '../autenticacao/inicio_page.dart';

class UsuarioPage extends StatefulWidget {
  const UsuarioPage({super.key});

  @override
  State<UsuarioPage> createState() => _UsuarioPageState();
}

class _UsuarioPageState extends State<UsuarioPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  final Map<String, String> _dados = {
    'Nome': '',
    'E-mail': '',
    'Telefone': '',
    'Renda mensal (R\$)': '',
  };

  bool _carregando = true;
  bool _salvando = false;
  bool _editando = false;

  final _form = GlobalKey<FormState>();

  late final Map<String, TextEditingController> _ctrl = {
    for (final e in _dados.entries)
      e.key: TextEditingController(text: e.value),
  };

  @override
  void initState() {
    super.initState();
    _carregarDadosUsuario();
  }

  @override
  void dispose() {
    for (final c in _ctrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  DatabaseReference? _refUsuario() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    return _db.child('usuarios').child(uid);
  }

  Future<void> _carregarDadosUsuario() async {
    final user = _auth.currentUser;
    final ref = _refUsuario();

    if (user == null || ref == null) {
      if (mounted) {
        setState(() => _carregando = false);
      }
      return;
    }

    try {
      final snap = await ref.get();
      final map = snap.value is Map
          ? Map<dynamic, dynamic>.from(snap.value as Map)
          : <dynamic, dynamic>{};

      debugPrint('NOME COMPLETO: ${map['nome']}');
      debugPrint('NOME PREFERIDO: ${map['nomePreferido']}');

      final nome = (
          map['nomePreferido'] ??
              map['nome'] ??
              user.displayName ??
              ''
      ).toString();
      final email = (map['email'] ?? user.email ?? '').toString();
      final telefone = (map['telefone'] ?? '').toString();
      final renda = (map['rendaMensal'] ?? '').toString();

      if (!mounted) return;
      setState(() {
        _dados['Nome'] = nome;
        _dados['E-mail'] = email;
        _dados['Telefone'] = telefone;
        _dados['Renda mensal (R\$)'] = renda;

        for (final k in _dados.keys) {
          _ctrl[k]!.text = _dados[k]!;
        }
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível carregar os dados.')),
      );
    }
  }

  Future<String?> _solicitarSenhaAtual() async {
    final controller = TextEditingController();

    final senha = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: UsuarioStyle.surface,
        title: const Text(
          'Confirmar identidade',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: UsuarioStyle.inputDecoration(
            'Digite sua senha atual',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context, controller.text);
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (senha == null || senha.isEmpty) return null;

    return senha;
  }


  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;

    final ref = _refUsuario();
    final user = _auth.currentUser;

    if (ref == null || user == null) return;

    final nome = _ctrl['Nome']!.text.trim();
    final email = _ctrl['E-mail']!.text.trim();
    final telefone = _ctrl['Telefone']!.text.trim();
    final rendaTexto = _ctrl['Renda mensal (R\$)']!
        .text.trim().replaceAll(',', '.');

    final emailAtual = user.email ?? '';

    setState(() => _salvando = true);

    try {
      // Atualiza o nome, telefone e renda.
      await ref.update({
        'nome': nome,
        'nomePreferido': nome,
        'telefone': telefone,
        'rendaMensal': rendaTexto,
      });

      // Altera o nome de exibição no Authentication.
      await user.updateDisplayName(nome);

      // Verifica se o e-mail foi alterado.
      if (email != emailAtual) {
        final senha = await _solicitarSenhaAtual();

        if (senha == null) {
          if (mounted) {
            setState(() => _salvando = false);
          }
          return;
        }

        final credencial = EmailAuthProvider.credential(
          email: emailAtual,
          password: senha,
        );

        await user.reauthenticateWithCredential(credencial);

        await user.verifyBeforeUpdateEmail(email);

        if (mounted) {
          setState(() {
            _dados['Nome'] = nome;
            _dados['Telefone'] = telefone;
            _dados['Renda mensal (R\$)'] = rendaTexto;
            _editando = false;
            _salvando = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Enviamos um link de confirmação para o novo e-mail.',
              ),
            ),
          );
        }

        return;
      }

      // Mantém o e-mail atual no banco.
      await ref.update({'email': emailAtual});

      if (!mounted) return;

      setState(() {
        _dados['Nome'] = nome;
        _dados['E-mail'] = emailAtual;
        _dados['Telefone'] = telefone;
        _dados['Renda mensal (R\$)'] = rendaTexto;
        _editando = false;
        _salvando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dados atualizados com sucesso!'),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() => _salvando = false);

      String mensagem;

      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          mensagem = 'A senha atual está incorreta.';
          break;
        case 'email-already-in-use':
          mensagem = 'Este e-mail já está cadastrado.';
          break;
        case 'invalid-email':
          mensagem = 'O novo e-mail é inválido.';
          break;
        case 'requires-recent-login':
          mensagem = 'Faça login novamente para continuar.';
          break;
        default:
          mensagem = 'Erro ao atualizar a conta: ${e.message}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensagem)),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _salvando = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar: $e')),
      );
    }
  }



  Future<void> _sair() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: UsuarioStyle.surface,
        title: const Text(
          'Sair da conta?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Tem certeza de que deseja encerrar sua sessão?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: UsuarioStyle.danger,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Sim, sair'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      await _auth.signOut();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const InicioPage(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao sair da conta: $e')),
      );
    }
  }


  IconData _iconeDoCampo(String chave) {
    if (chave == 'Nome') return Icons.person_outline_rounded;
    if (chave == 'E-mail') return Icons.email_outlined;
    if (chave == 'Telefone') return Icons.phone_outlined;
    return Icons.account_balance_wallet_outlined;
  }

  String? _validarCampo(String chave, String? v) {
    final valor = v?.trim() ?? '';
    if (valor.isEmpty) return 'Preencha este campo';

    if (chave == 'E-mail' && !valor.contains('@')) {
      return 'Informe um e-mail válido';
    }

    if (chave.startsWith('Renda')) {
      final numero = double.tryParse(valor.replaceAll(',', '.'));
      if (numero == null || numero < 0) {
        return 'Informe um valor válido';
      }
    }

    return null;
  }

  Widget _card(Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(UsuarioStyle.paddingMedium),
      decoration: UsuarioStyle.cardDecoration,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nome = _dados['Nome']!.isEmpty ? 'Usuário' : _dados['Nome']!;

    final iniciais = nome
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0])
        .join()
        .toUpperCase();

    return Scaffold(
      backgroundColor: UsuarioStyle.background,
      appBar: AppBar(
        title: const Text('Minha conta', style: UsuarioStyle.headerTitle),
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: UsuarioStyle.headerGradient),
        ),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(UsuarioStyle.paddingLarge),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: UsuarioStyle.surface,
              borderRadius: BorderRadius.circular(UsuarioStyle.radiusLarge),
              border: Border.all(color: UsuarioStyle.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    gradient: UsuarioStyle.headerGradient,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: UsuarioStyle.avatarRadius,
                    backgroundColor: UsuarioStyle.primaryDark,
                    child: Text(iniciais, style: UsuarioStyle.avatarText),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  nome,
                  textAlign: TextAlign.center,
                  style: UsuarioStyle.userName,
                ),
                const SizedBox(height: 5),
                Text(
                  _dados['E-mail']!,
                  textAlign: TextAlign.center,
                  style: UsuarioStyle.headerSubtitle,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: UsuarioStyle.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        color: UsuarioStyle.primary,
                        size: 15,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Minha conta',
                        style: TextStyle(
                          color: UsuarioStyle.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Informações pessoais',
                  style: UsuarioStyle.sectionTitle,
                ),
              ),
              if (!_editando)
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      for (final k in _dados.keys) {
                        _ctrl[k]!.text = _dados[k]!;
                      }
                      _editando = true;
                    });
                  },
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('Editar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: UsuarioStyle.primary,
                    side: const BorderSide(color: UsuarioStyle.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_editando)
                  Form(
                    key: _form,
                    child: Column(
                      children: [
                        for (final k in _dados.keys)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: TextFormField(
                              controller: _ctrl[k],
                              readOnly: k == 'E-mail',
                              style: const TextStyle(
                                color: UsuarioStyle.textPrimary,
                              ),
                              decoration: UsuarioStyle.inputDecoration(k),
                              keyboardType: k.startsWith('Renda')
                                  ? TextInputType.number
                                  : k == 'E-mail'
                                  ? TextInputType.emailAddress
                                  : k == 'Telefone'
                                  ? TextInputType.phone
                                  : TextInputType.text,
                              validator: (v) => _validarCampo(k, v),
                            ),
                          ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                style: UsuarioStyle.primaryButton,
                                onPressed: _salvando ? null : _salvar,
                                icon: const Icon(Icons.check_rounded),
                                label: Text(
                                  _salvando ? 'Salvando...' : 'Salvar',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                style: UsuarioStyle.secondaryButton,
                                onPressed: _salvando
                                    ? null
                                    : () => setState(() => _editando = false),
                                child: const Text('Cancelar'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      for (final e in _dados.entries)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: UsuarioStyle.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  _iconeDoCampo(e.key),
                                  color: UsuarioStyle.primary,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      e.key,
                                      style: UsuarioStyle.fieldLabel,
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      e.key.startsWith('Renda') &&
                                          e.value.isNotEmpty
                                          ? 'R\$ ${e.value}'
                                          : e.value.isEmpty
                                          ? 'Não informado'
                                          : e.value,
                                      style: UsuarioStyle.fieldValue,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Conta e segurança',
            style: UsuarioStyle.sectionTitle,
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: UsuarioStyle.surface,
              borderRadius: BorderRadius.circular(
                UsuarioStyle.radiusMedium,
              ),
              border: Border.all(color: UsuarioStyle.border),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: UsuarioStyle.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: UsuarioStyle.danger,
                ),
              ),
              title: const Text(
                'Sair da conta',
                style: TextStyle(
                  color: UsuarioStyle.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: const Text(
                'Encerrar sua sessão no aplicativo',
                style: TextStyle(
                  color: UsuarioStyle.textMuted,
                  fontSize: 12,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: UsuarioStyle.textMuted,
              ),
              onTap: _sair,
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}