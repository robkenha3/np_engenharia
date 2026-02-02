// [components/item_checklist_card.dart]
// (Com a nova lógica visual para mostrar o status de validação)

import 'package:flutter/material.dart';
import 'package:np_engenharia/model/item_model.dart';
import 'package:np_engenharia/model/user_model.dart'; 
import 'package:np_engenharia/screens/view_item_screen.dart';

class ItemChecklistCard extends StatelessWidget {
  final Item item;
  final String obraId;
  final String checklistId;
  final String secaoId;
  final UserModel user; 
  final Function(Item)? onUpdate;

  const ItemChecklistCard({
    Key? key,
    required this.item,
    required this.obraId,
    required this.checklistId,
    required this.secaoId,
    required this.user, 
    this.onUpdate,
  }) : super(key: key);

  // Helper para a cor de FUNDO do status (Inspeção)
  Color _getBackgroundColor(ItemStatus status) {
    switch (status) {
      case ItemStatus.sim:
        return Colors.green.shade100;
      case ItemStatus.nao:
        return Colors.red.shade100;
      case ItemStatus.pendente:
        return Colors.orange.shade100;
      case ItemStatus.naoSeAplica:
        return Colors.grey.shade200;
    }
  }

  // Helper para a cor do TEXTO do status (Inspeção)
  Color _getForegroundColor(ItemStatus status) {
    switch (status) {
      case ItemStatus.sim:
        return Colors.green.shade700;
      case ItemStatus.nao:
        return Colors.red.shade700;
      case ItemStatus.pendente:
        return Colors.orange.shade700;
      case ItemStatus.naoSeAplica:
        return Colors.grey.shade700;
    }
  }
  String _getStatusText(ItemStatus status) {
    switch (status) {
      case ItemStatus.sim:
        return 'Sim';
      case ItemStatus.nao:
        return 'Não';
      case ItemStatus.pendente:
        return 'Pendente';
      case ItemStatus.naoSeAplica:
        return 'N/A';
    }
  }

  // ---- NOVO WIDGET AUXILIAR ----
  // Constrói o widget de status correto baseado na VALIDAÇÃO
  Widget _buildStatusWidget(Item item) {
    switch (item.validationStatus) {
      
      // 1. APROVADO PELO GERENTE
      case ValidationStatus.aprovado:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.shade100, // Fundo verde suave
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade700, size: 16),
              const SizedBox(width: 4),
              Text(
                'Aprovado',
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );

      // 2. REJEITADO PELO GERENTE
      case ValidationStatus.rejeitado:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.red.shade100, // Fundo vermelho suave
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cancel, color: Colors.red.shade700, size: 16),
              const SizedBox(width: 4),
              Text(
                'Rejeitado',
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );

      // 3. PENDENTE (ENGENHEIRO MARCOU 'SIM')
      case ValidationStatus.pendente:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.blue.shade100, // Fundo azul suave
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.hourglass_top, color: Colors.blue.shade700, size: 16),
              const SizedBox(width: 4),
              Text(
                'Pendente',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );

      // 4. NÃO APLICÁVEL (Engenheiro marcou Nao, Pendente, N/A)
      // Mostra o status da inspeção (o visual antigo)
      case ValidationStatus.naoAplicavel:
      default:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getBackgroundColor(item.status),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _getStatusText(item.status),
            style: TextStyle(
              color: _getForegroundColor(item.status),
              fontWeight: FontWeight.bold,
            ),
          ),
        );
    }
  }
  // ---- FIM DO NOVO WIDGET ----


  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey.shade100,
      margin: const EdgeInsets.symmetric(vertical: 4),
      elevation: 2, 
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ViewItemScreen(
                item: item,
                obraId: obraId,
                checklistId: checklistId,
                secaoId: secaoId,
                user: user, 
              ),
            ),
          );
          
          if (result is Item) {
            onUpdate?.call(result);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.nome,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (item.observacao != null &&
                        item.observacao!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          item.observacao!,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              
              // ---- MUDANÇA AQUI ----
              // Substituímos o Container antigo por esta função
              _buildStatusWidget(item),
              // ---- FIM DA MUDANÇA ----
            ],
          ),
        ),
      ),
    );
  }
}