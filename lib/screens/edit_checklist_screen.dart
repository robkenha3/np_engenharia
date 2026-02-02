import 'package:flutter/material.dart';
import 'package:np_engenharia/components/checklist_form.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/model/checklist_model.dart';
import 'package:np_engenharia/data/api/checklist_api.dart';

class EditChecklistScreen extends StatelessWidget {
  final Checklist checklist;
  final String idObra;

  const EditChecklistScreen({
    Key? key,
    required this.checklist,
    required this.idObra,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: ChecklistForm(
        title: 'Editar Checklist',
        submitButtonText: 'SALVAR ALTERAÇÕES',
        initialChecklist: checklist,
        onSubmit: (updatedChecklist) async {
          try {
            // chama a API de update
            await updateChecklistItem(idObra, updatedChecklist);
            // Retorna o checklist atualizado ao chamador (ObraScreen) para forçar reload
            if (Navigator.canPop(context)) Navigator.pop(context, updatedChecklist);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao salvar alterações: $e')));
          }
        },
        obraId: idObra,
      ),
    );
  }
}
