import 'package:cloud_firestore/cloud_firestore.dart';

import 'item_model.dart';

class Secao {
  final String id;
  final String nome;
  List<Item>? itens;

  Secao({this.id = "", required this.nome, this.itens});

  factory Secao.toObject(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Secao(id: doc.id, nome: data["nome"] ?? "");
  }

  Map<String, dynamic> toMap() {
    return {"nome": nome};
  }
}
