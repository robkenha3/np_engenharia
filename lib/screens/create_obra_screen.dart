// [screens/create_obra_screen.dart]
// (Corrigido para usar o prefixo 'ObraApi.')

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/obra_form.dart';

// Importa as FUNÇÕES (create, read, delete) com um prefixo 'ObraApi'
import 'package:np_engenharia/data/api/obra_api.dart' as ObraApi; 
// Importa os MODELOS (class Obra)
import 'package:np_engenharia/model/obra_model.dart';


class CreateObraScreen extends StatelessWidget {
  CreateObraScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: ObraForm(
        title: 'Criar Nova Obra',
        submitButtonText: 'CRIAR',
        onSubmit: (obra) async {
          try {
            // ---- CORREÇÃO AQUI ----
            // Adicionando o prefixo da API
            await ObraApi.createObras(obra); 
            // ---- FIM DA CORREÇÃO ----

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Obra criada com sucesso!'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context, true); 
            }
          } catch (e) {
            throw Exception('Erro em createObras: $e');
          }
        },
      ),
    );
  }
}