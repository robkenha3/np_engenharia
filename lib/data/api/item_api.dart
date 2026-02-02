import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:np_engenharia/data/api/foto_api.dart';

import '../../model/foto_model.dart';
import '../../model/item_model.dart';
import '../connection/firestore_connections.dart';

Future<List<Item>> readAllItens(
  String idObra,
  String idChecklist,
  String idSecao,
) async {
  try {
    final CollectionReference itemRef = db
        .doc(idObra)
        .collection("checklists")
        .doc(idChecklist)
        .collection("secoes")
        .doc(idSecao)
        .collection("itens");

    final QuerySnapshot itemSnapshot = await itemRef.get();

    final List<Item> itens = await Future.wait(
      itemSnapshot.docs.map((doc) async {
        Item item = Item.toObject(doc);

        List<Foto> fotos = await readAllFotos(
          idObra,
          idChecklist,
          idSecao,
          item.id,
        );

        item.foto = fotos;
        return item;
      }),
    );

    return itens;
  } catch (e) {
    print("Erro ao ler itens. Detalhes: $e");
    throw e;
  }
}

Future<String> createItem(
  String idObra,
  String idChecklist,
  String idSecao,
  Item newItem,
) async {
  try {
    final DocumentReference itemRef = await db
        .doc(idObra)
        .collection('checklists')
        .doc(idChecklist)
        .collection('secoes')
        .doc(idSecao)
        .collection('itens')
        .add(newItem.toMap());

    final String itemId = itemRef.id;
    return itemId;
  } catch (e) {
    print('Erro ao criar item. Detalhes: $e');
    throw e;
  }
}

Future<bool> updateItem(
  String idObra,
  String idChecklist,
  String idSecao,
  Item updatedItem,
) async {
  try {
    await db
        .doc(idObra)
        .collection('checklists')
        .doc(idChecklist)
        .collection('secoes')
        .doc(idSecao)
        .collection('itens')
        .doc(updatedItem.id)
        .update(updatedItem.toMap());

    return true;
  } catch (e) {
    print('Erro ao atualizar item. Detalhes: $e');
    throw e;
  }
}

Future<bool> deleteItem(
  String idObra,
  String idChecklist,
  String idSecao,
  String idItem,
) async {
  try {
    await db
        .doc(idObra)
        .collection('checklists')
        .doc(idChecklist)
        .collection('secoes')
        .doc(idSecao)
        .collection('itens')
        .doc(idItem)
        .delete();

    return true;
  } catch (e) {
    print('Erro ao deletar item. Detalhes: $e');
    throw e;
  }
}
