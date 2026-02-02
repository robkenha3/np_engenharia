import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:np_engenharia/data/api/item_api.dart';

import '../../model/item_model.dart';
import '../../model/secao_model.dart';
import '../connection/firestore_connections.dart';

Future<String> createSecao(
  String idObra,
  String checklistId,
  Secao newSecao,
) async {
  try {
    if (newSecao.nome != "") {
      final DocumentReference secaoRef = await db
          .doc(idObra)
          .collection("checklists")
          .doc(checklistId)
          .collection("secoes")
          .add(newSecao.toMap());

      final String secaoId = secaoRef.id;
      try {
      } catch (_) {}

      print("Novo documento Secao (ID: $secaoId)");

      return secaoId;
    } else {
      print("nome da secao obrigatório!");
      throw Exception('Nome da seção é obrigatório');
    }
  } catch (e) {
    print("Erro ao criar documento. Detalhes: $e");
    throw e;
  }
}

Future<List<Secao>> readAllSecao(String idObra, String idChecklist) async {
  try {
    final secaoRef = db
        .doc(idObra)
        .collection("checklists")
        .doc(idChecklist)
        .collection("secoes");
    final QuerySnapshot secaoSnapshot = await secaoRef.get();

    final List<Secao> secoes = await Future.wait(
      secaoSnapshot.docs.map((doc) async {
        Secao secao = Secao.toObject(doc);

        List<Item> itens = await readAllItens(idObra, idChecklist, secao.id);

        secao.itens = itens;

        return secao;
      }),
    );

    return secoes;
  } catch (e) {
    print("Erro ao ler secões. Detalhes: $e");
    throw e;
  }
}

// Update
Future<bool> updateSecao(
  String idObra,
  String idChecklist,
  Secao updatedSecao,
) async {
  try {
    await db
        .doc(idObra)
        .collection('checklists')
        .doc(idChecklist)
        .collection('secoes')
        .doc(updatedSecao.id)
        .update(updatedSecao.toMap());

    return true;
  } catch (e) {
    print('Erro ao atualizar seção. Detalhes: $e');
    throw e;
  }
}

// Delete
Future<bool> deleteSecao(
  String idObra,
  String idChecklist,
  String idSecao,
) async {
  try {
    await db
        .doc(idObra)
        .collection('checklists')
        .doc(idChecklist)
        .collection('secoes')
        .doc(idSecao)
        .delete();

    print('Seção $idSecao deletada.');
    return true;
  } catch (e) {
    print('Erro ao deletar seção. Detalhes: $e');
    throw e;
  }
}