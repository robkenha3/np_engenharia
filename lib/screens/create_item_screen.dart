import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/item_form.dart';
import 'package:np_engenharia/data/api/item_api.dart';
import 'package:np_engenharia/model/item_model.dart';

class CreateItemScreen extends StatelessWidget {
  final String obraId;
  final String checklistId;
  final String secaoId;

  const CreateItemScreen({
    Key? key,
    required this.obraId,
    required this.checklistId,
    required this.secaoId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Guard: ensure required ids are not empty
    if (obraId.isEmpty || checklistId.isEmpty || secaoId.isEmpty) {
      // Show an error and go back
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contexto inválido para criar item.')));
        Navigator.pop(context);
      });
      return const SizedBox.shrink();
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: ItemForm(
        title: 'Adicionar Item',
        onSubmit: (newItem) async {
          try {
            final itemId = await createItem(obraId, checklistId, secaoId, newItem);
            // retornar o item criado com id (reconstruir)
            final createdItem = Item(
              id: itemId,
              nome: newItem.nome,
              observacao: newItem.observacao,
              midiaObrigatoria: newItem.midiaObrigatoria,
              status: newItem.status,
              foto: newItem.foto,
            );
            Navigator.pop(context, createdItem);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erro ao salvar item: $e')),
            );
          }
        },
      ),
    );
  }
}