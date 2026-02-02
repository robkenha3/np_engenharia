// [screens/edit_obra_screen.dart]
// (Corrigido para usar o prefixo 'ObraApi.')

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';

// Importa as FUNÇÕES (create, read, delete) com um prefixo 'ObraApi'
import 'package:np_engenharia/data/api/obra_api.dart' as ObraApi;
// Importa os MODELOS (class Obra)
import 'package:np_engenharia/model/obra_model.dart';

import '../components/obra_form.dart';

class EditObraScreen extends StatelessWidget {
  final Obra obra;

  const EditObraScreen({Key? key, required this.obra}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: ObraForm(
        title: 'Editar Obra',
        initialObra: obra,
        submitButtonText: 'SALVAR',
        onSubmit: (updatedObra) async {
          try {
            // ---- CORREÇÃO AQUI ----
            // Adicionando o prefixo da API
            await ObraApi.updateObras(updatedObra);
            // ---- FIM DA CORREÇÃO ----

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Obra atualizada com sucesso!'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context, true);
            }
          } catch (e) {
            throw Exception('Erro em updateObras: $e');
          }
        },
      ),
    );
  }
}