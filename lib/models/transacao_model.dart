class TransacaoModel {
  final String? id;
  final String tipo; // 'despesa' ou 'receita'
  final double valor;
  final String categoria;
  final String descricao;
  final DateTime data;

  TransacaoModel({
    this.id,
    required this.tipo,
    required this.valor,
    required this.categoria,
    required this.descricao,
    required this.data,
  });

  // Converte o objeto Dart para Mapa (para salvar no Firebase)
  Map<String, dynamic> toMap() {
    return {
      'tipo': tipo,
      'valor': valor,
      'categoria': categoria,
      'descricao': descricao,
      'data': data.millisecondsSinceEpoch,
    };
  }

  static double _parseValor(dynamic raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) {
      return double.tryParse(raw.replaceAll(',', '.').trim()) ?? 0.0;
    }
    return 0.0;
  }

  static DateTime _parseData(dynamic raw) {
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is num) return DateTime.fromMillisecondsSinceEpoch(raw.toInt());
    if (raw is String) {
      final asInt = int.tryParse(raw);
      if (asInt != null) {
        return DateTime.fromMillisecondsSinceEpoch(asInt);
      }
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    return DateTime.now();
  }

  // Converte o Mapa vindo do Firebase para objeto Dart
  factory TransacaoModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return TransacaoModel(
      id: id,
      tipo: (map['tipo'] ?? 'despesa').toString(),
      valor: _parseValor(map['valor']),
      categoria: (map['categoria'] ?? 'Outros').toString(),
      descricao: (map['descricao'] ?? '').toString(),
      data: _parseData(map['data']),
    );
  }
}