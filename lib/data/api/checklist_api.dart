import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:np_engenharia/data/api/secao_api.dart';

import '../../model/checklist_model.dart';
import '../../model/secao_model.dart';
import '../connection/firestore_connections.dart';

Future<void> createChecklist(String idObra, Checklist newChecklist) async {
  try {
    final DocumentReference checklistRef = await db
        .doc(idObra)
        .collection("checklists")
        .add(newChecklist.toMap());

    newChecklist.id = checklistRef.id;

    print("Novo documento Checklist (ID: ${newChecklist.id})");
  } catch (e) {
    print("Erro ao criar documento. Detalhes: $e");
    throw e;
  }
}

// Read
Future<List<Checklist>> readAllChecklists(String obraId) async {
  try {
    final checkListRef = db.doc(obraId).collection("checklists");
    final QuerySnapshot checklistSnapshot = await checkListRef.get();

    final List<Checklist> checklists = await Future.wait(
      checklistSnapshot.docs.map((ChecklistDoc) async {
        Checklist checklist = Checklist.toObject(ChecklistDoc);

        List<Secao> secoes = await readAllSecao(obraId, checklist.id);

        checklist.secoes = secoes;

        return checklist;
      }),
    );

    return checklists;
  } catch (e) {
    print("Erro ao ler checklists. Detalhes: $e");
    throw e;
  }
}

// Update
Future<bool> updateChecklistItem(
  String obraId,
  Checklist updatedChecklist,
) async {
  try {
    await db
        .doc(obraId)
        .collection("checklists")
        .doc(updatedChecklist.id)
        .update(updatedChecklist.toMap());

    print("Checklist ID ${updatedChecklist.id} atualizado com sucesso.");
    return true;
  } catch (e) {
    print("Erro ao atualizar checklist. Detalhes: $e");
    throw e;
  }
}

// Delete
Future<bool> deleteChecklistItem(String idObra, String idItemChecklist) async {
  try {
    await db.doc(idObra).collection("checklists").doc(idItemChecklist).delete();
    return true;
  } catch (e) {
    print("Erro ao deletar checklist. Detalhes: $e");
    throw e;
  }
}
