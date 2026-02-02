// [screens/view_checklist_screen.dart]

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/item_checklist_card.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/model/checklist_model.dart';
import 'package:np_engenharia/model/item_model.dart';
import 'package:np_engenharia/model/user_model.dart';
import 'package:np_engenharia/screens/feedback_history_screen.dart'; // IMPORTAR A NOVA TELA

class ViewChecklistScreen extends StatefulWidget {
  final Checklist checklist;
  final String obraId;
  final UserModel user;

  const ViewChecklistScreen({
    Key? key,
    required this.checklist,
    required this.obraId,
    required this.user,
  }) : super(key: key);

  @override
  State<ViewChecklistScreen> createState() => _ViewChecklistScreenState();
}

class _ViewChecklistScreenState extends State<ViewChecklistScreen> {
  late Checklist _checklist;

  @override
  void initState() {
    super.initState();
    _checklist = widget.checklist;
    _checklist.secoes ??= [];
    for (var secao in _checklist.secoes!) {
      secao.itens ??= [];
    }
  }

  void _handleUpdateItem(Item updatedItem, String secaoId) {
    setState(() {
      try {
        final secaoIndex = _checklist.secoes!.indexWhere(
          (s) => s.id == secaoId,
        );
        if (secaoIndex == -1) return;

        final itemIndex = _checklist.secoes![secaoIndex].itens!.indexWhere(
          (i) => i.id == updatedItem.id,
        );
        if (itemIndex == -1) return;

        _checklist.secoes![secaoIndex].itens![itemIndex] = updatedItem;
      } catch (e) {
        print("Erro ao atualizar UI do item: $e");
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: '',
        actions: [
          IconButton(
            icon: const Icon(Icons.mail_outline),
            // ---- MUDANÇA AQUI ----
            onPressed: () {
              // Navega para a nova tela de histórico
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FeedbackHistoryScreen(
                    user: widget.user,
                    checklist: _checklist,
                  ),
                ),
              );
            },
            // ---- FIM DA MUDANÇA ----
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Checklist',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            Text(
              DateFormat('dd/MM/yyyy').format(_checklist.data),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Seções',
                      style: TextStyle(
                        color: Color(0xFFC02827),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_checklist.secoes == null || _checklist.secoes!.isEmpty)
                      const Center(child: Text('Nenhuma seção encontrada.')),

                    ...(_checklist.secoes ?? []).map((secao) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              secao.nome,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (secao.itens == null || secao.itens!.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text(
                                  'Nenhum item nesta seção.',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),

                            ...(secao.itens ?? []).map(
                              (item) => ItemChecklistCard(
                                item: item,
                                obraId: widget.obraId,
                                checklistId: _checklist.id,
                                secaoId: secao.id,
                                user: widget.user,
                                onUpdate: (updatedItem) {
                                  _handleUpdateItem(updatedItem, secao.id);
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // Botão "Concluir" (ainda sem ação)
      /*bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: PrimaryButton(
          text: 'Concluir Checklist',
          onPressed: () {
            // TODO: Implementar lógica de conclusão
          },
        ),
      ),*/
    );
  }
}
