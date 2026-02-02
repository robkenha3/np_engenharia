import 'package:flutter/material.dart';
import 'package:np_engenharia/components/checklist_form.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';

class CreateChecklistScreen extends StatelessWidget {
  final String obraId;
  const CreateChecklistScreen({Key? key, required this.obraId})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: ChecklistForm(
        title: 'Criar Novo Checklist',
        submitButtonText: 'SALVAR CHECKLIST',
        onSubmit: (checklist) {
          Navigator.pop(context, checklist);
        },
        obraId: obraId,
      ),
    );
  }
}
