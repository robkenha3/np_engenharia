// [components/checklist_card.dart]

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:np_engenharia/model/checklist_model.dart';
import 'package:np_engenharia/model/user_model.dart'; // IMPORTAR
import 'package:np_engenharia/screens/edit_checklist_screen.dart';
import 'package:np_engenharia/screens/view_checklist_screen.dart';

class ChecklistCard extends StatelessWidget {
  final Checklist checklist;
  final String idObra;
  final UserModel user; // ADICIONAR
  final ValueChanged<Checklist>? onEdited;
  final VoidCallback? onDeletedRequest;

  const ChecklistCard({
    Key? key,
    required this.checklist,
    required this.idObra,
    required this.user, // ADICIONAR
    this.onEdited,
    this.onDeletedRequest,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final iconColor = Colors.grey.shade600;

    return Card(
      color: Colors.grey.shade100,
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: const Icon(
          Icons.list_alt,
          color: Color.fromARGB(255, 0, 0, 0),
        ),
        title: Text(
          checklist.nome,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Data: ${DateFormat('dd/MM/yyyy').format(checklist.data)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit_outlined, color: iconColor),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditChecklistScreen(
                      checklist: checklist,
                      idObra: idObra,
                    ),
                  ),
                );

                if (result is Checklist) {
                  onEdited?.call(result);
                }
              },
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, color: iconColor),
              onPressed: onDeletedRequest,
            ),
          ],
        ),
        onTap: () {
          // ---- MUDANÇA AQUI ----
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ViewChecklistScreen(
                checklist: checklist,
                obraId: idObra,
                user: user, // Passar o user
              ),
            ),
          );
          // ---- FIM DA MUDANÇA ----
        },
      ),
    );
  }
}
