import 'package:cloud_firestore/cloud_firestore.dart';

import 'secao_model.dart';

class Checklist {
  String id;
  final String nome;
  final DateTime data;
  List<Secao>? secoes;

  Checklist({
    this.id = "",
    required this.nome,
    required this.data,
    this.secoes,
  });

  factory Checklist.toObject(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Checklist(
      id: doc.id,
      nome: (data["nome"] ?? "") as String,
      data: (data["data"] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {"nome": nome, "data": data};
  }
}
