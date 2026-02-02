import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/item_form.dart';
import 'package:np_engenharia/data/api/item_api.dart';
import 'package:np_engenharia/model/item_model.dart';

class EditItemScreen extends StatelessWidget {
  final String obraId;
  final String checklistId;
  final String secaoId;
  final Item item;

  const EditItemScreen({
    Key? key,
    required this.obraId,
    required this.checklistId,
    required this.secaoId,
    required this.item,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: ItemForm(
        title: 'Editar Item',
        initialItem: item,
        onSubmit: (updatedItem) async {
          try {
            final Item toUpdate = Item(
              id: item.id,
              nome: updatedItem.nome,
              observacao: updatedItem.observacao,
              midiaObrigatoria: updatedItem.midiaObrigatoria,
              status: updatedItem.status,
              foto: updatedItem.foto,
            );

            await updateItem(obraId, checklistId, secaoId, toUpdate);
            Navigator.pop(context, toUpdate);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erro ao atualizar item: $e')),
            );
          }
        },
      ),
    );
  }
}
