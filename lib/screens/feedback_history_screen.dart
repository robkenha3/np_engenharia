// [screens/feedback_history_screen.dart]
// (Com o layout do card de feedback atualizado)

import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; 
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/model/checklist_model.dart';
import 'package:np_engenharia/model/item_model.dart'; 
import 'package:np_engenharia/model/user_model.dart';

class FeedbackHistoryScreen extends StatefulWidget {
  final UserModel user;
  final Checklist checklist;

  const FeedbackHistoryScreen({
    Key? key,
    required this.user,
    required this.checklist,
  }) : super(key: key);

  @override
  State<FeedbackHistoryScreen> createState() => _FeedbackHistoryScreenState();
}

class _FeedbackHistoryScreenState extends State<FeedbackHistoryScreen> {
  List<Item> _feedbackItems = [];

  @override
  void initState() {
    super.initState();
    _loadFeedbackItems();
  }

  void _loadFeedbackItems() {
    List<Item> allFeedbackItems = [];

    if (widget.checklist.secoes != null) {
      for (var secao in widget.checklist.secoes!) {
        if (secao.itens != null) {
          for (var item in secao.itens!) {
            if (item.validationStatus == ValidationStatus.aprovado ||
                item.validationStatus == ValidationStatus.rejeitado) {
              allFeedbackItems.add(item);
            }
          }
        }
      }
    }

    allFeedbackItems.sort((a, b) {
      if (a.validationDate == null && b.validationDate == null) return 0;
      if (a.validationDate == null) return 1;
      if (b.validationDate == null) return -1;
      return b.validationDate!.compareTo(a.validationDate!);
    });

    setState(() {
      _feedbackItems = allFeedbackItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''), // Título da AppBar removido
      body: SingleChildScrollView( 
        padding: const EdgeInsets.all(24.0), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Histórico de feedbacks',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24), 
            
            if (_feedbackItems.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Text(
                    'Nenhum feedback de validação encontrado para este checklist.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _feedbackItems.length,
                itemBuilder: (context, index) {
                  final item = _feedbackItems[index];
                  return _buildFeedbackCard(context, item: item);
                },
              ),
          ],
        ),
      ),
    );
  }

  // ---- MUDANÇA VISUAL AQUI (NOVO LAYOUT DO CARD) ----
  Widget _buildFeedbackCard(
    BuildContext context, {
    required Item item, 
  }) {
    // 1. Define as cores (verde para aprovado, vermelho para rejeitado)
    final bool isApproved = item.validationStatus == ValidationStatus.aprovado;
    final color = isApproved ? Colors.green : const Color(0xFFC02827);
    final statusText = isApproved ? "Aprovado" : "Rejeitado";

    // 2. Formata a data
    final String date = item.validationDate != null
        ? DateFormat('dd/MM/yyyy').format(item.validationDate!)
        : 'Data indisponível';

    // 3. Define as cores (como no item_checklist_card.dart)
    final Color backgroundColor = isApproved ? Colors.green.shade100 : Colors.red.shade100;
    final Color foregroundColor = isApproved ? Colors.green.shade700 : Colors.red.shade700;
    
    // 4. Constrói o card no layout "normal" (Row)
    return Card(
      color: Colors.grey.shade100, // Cor de fundo do card (igual ao item)
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start, // Alinha o status no topo
          children: [
            // Parte Esquerda (Detalhes)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nome do Item
                  Text(
                    item.nome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Feedback do Gerente
                  Text(
                    '"${item.validationFeedback ?? 'Sem comentários.'}"',
                    style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 8),
                  // Nome do Gerente e Data
                  Text(
                    "Por: ${item.managerName ?? 'Gerente'} em $date",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Parte Direita (Tag de Status)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: foregroundColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12, // Tamanho de fonte menor para a tag
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ---- FIM DA MUDANÇA VISUAL ----
}