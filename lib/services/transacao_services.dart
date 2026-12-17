import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/transacao_model.dart';

class TransacaoService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // Referência do nó de transações do usuário logado
  DatabaseReference _getUserTransacoesRef() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Usuário não autenticado.');
    }
    return _db.ref('transacoes/${user.uid}');
  }

  // Salvar nova despesa ou receita
  Future<void> adicionarTransacao(TransacaoModel transacao) async {
    final ref = _getUserTransacoesRef().push();
    await ref.set(transacao.toMap());
  }

  // Atualizar uma transação existente
  Future<void> atualizarTransacao(TransacaoModel transacao) async {
    if (transacao.id == null) {
      throw Exception('ID da transação inválido.');
    }
    await _getUserTransacoesRef()
        .child(transacao.id!)
        .update(transacao.toMap());
  }

  // Excluir uma transação
  Future<void> excluirTransacao(String id) async {
    await _getUserTransacoesRef().child(id).remove();
  }

  // Escutar todas as transações do usuário em tempo real
  Stream<List<TransacaoModel>> listarTransacoesStream() {
    return _getUserTransacoesRef().onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return [];

      final lista = data.entries.map((entry) {
        return TransacaoModel.fromMap(
          entry.key.toString(),
          entry.value as Map<dynamic, dynamic>,
        );
      }).toList();

      // Ordena da mais recente para a mais antiga
      lista.sort((a, b) => b.data.compareTo(a.data));
      return lista;
    });
  }
}
