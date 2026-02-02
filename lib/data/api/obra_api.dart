// [data/api/obra_api.dart]
// (Agora com TODAS as funções: Create, Read, Update, Delete)

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:np_engenharia/model/obra_model.dart';
import 'package:np_engenharia/model/checklist_model.dart';

// Instância do Firestore
final FirebaseFirestore _db = FirebaseFirestore.instance;
final CollectionReference _obrasCollection = _db.collection('obras');


// ---- FUNÇÃO (Create) QUE ESTAVA FALTANDO ----
Future<String> createObras(Obra obra) async {
  try {
    final docRef = await _obrasCollection.add(obra.toMap());
    return docRef.id;
  } catch (e) {
    throw Exception('Erro ao criar obra: $e');
  }
}

// ---- FUNÇÃO (Update) QUE ESTAVA FALTANDO ----
Future<void> updateObras(Obra obra) async {
  try {
    await _obrasCollection.doc(obra.id).update(obra.toMap());
  } catch (e) {
    throw Exception('Erro ao atualizar obra: $e');
  }
}

// ---- FUNÇÃO (Read) QUE JÁ EXISTIA ----
Future<List<Obra>> readAllObras() async {
  QuerySnapshot querySnapshot;
  List<Obra> obras = [];
  try {
    querySnapshot = await _obrasCollection.get();
    if (querySnapshot.docs.isNotEmpty) {
      for (var doc in querySnapshot.docs) {
        Obra obra = Obra.toObject(doc as DocumentSnapshot);
        
        // Buscar subcoleção de checklists
        QuerySnapshot checklistSnapshot = await _obrasCollection.doc(obra.id).collection('checklists').get();
        if (checklistSnapshot.docs.isNotEmpty) {
          // ESTA LINHA VAI FUNCIONAR AGORA
          obra.checklists = checklistSnapshot.docs.map((doc) => Checklist.toObject(doc as DocumentSnapshot)).toList();
        } else {
          // ESTA LINHA VAI FUNCIONAR AGORA
          obra.checklists = [];
        }
        obras.add(obra);
      }
    }
    return obras;
  } catch (e) {
    throw Exception('Erro ao buscar obras: $e');
  }
}

// ---- FUNÇÃO (Delete) QUE JÁ EXISTIA ----
Future<void> deleteObras(String obraId) async {
  try {
    // TODO: Adicionar lógica para deletar subcoleções (checklists, secoes, etc.)
    await _obrasCollection.doc(obraId).delete();
  } catch (e) {
    throw Exception('Erro ao deletar obra: $e');
  }
}