// [components/obra_card.dart]

import 'package:flutter/material.dart';
import 'package:np_engenharia/model/obra_model.dart';
import 'package:np_engenharia/model/user_model.dart';
import 'package:np_engenharia/screens/edit_obra_screen.dart';
import 'package:np_engenharia/screens/obra_screen.dart';

class ObraCard extends StatelessWidget {
  final Obra obra;
  final UserModel user;
  final VoidCallback? onObraUpdated;
  final VoidCallback? onDeletedRequest;

  const ObraCard({
    Key? key,
    required this.obra,
    required this.user,
    this.onObraUpdated,
    this.onDeletedRequest,
  }) : super(key: key);

  Color _getStatusColor(ObraStatus status) {
    switch (status) {
      case ObraStatus.ativa:
        return Colors.green;
      case ObraStatus.paralisada:
        return Colors.orange;
      case ObraStatus.concluida:
        return Colors.blue;
    }
  }

  String _getStatusText(ObraStatus status) {
    switch (status) {
      case ObraStatus.ativa:
        return 'Ativa';
      case ObraStatus.paralisada:
        return 'Paralisada';
      case ObraStatus.concluida:
        return 'Concluída';
    }
  }

  Color _getTipoObraColor(TipoObra tipo) {
    switch (tipo) {
      case TipoObra.residencial:
        return Colors.teal;
      case TipoObra.comercial:
        return Colors.indigo;
    }
  }

  String _getTipoObraText(TipoObra tipo) {
    switch (tipo) {
      case TipoObra.residencial:
        return 'Residencial';
      case TipoObra.comercial:
        return 'Comercial';
    }
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12, // Ajustado para caber melhor
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = Colors.grey.shade600;

    return Card(
      color: Colors.grey.shade100,
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ObraScreen(obra: obra, user: user),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagem
            Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                image: obra.imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(obra.imageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: obra.imageUrl.isEmpty ? Colors.grey.shade300 : null,
              ),
              child: obra.imageUrl.isEmpty
                  ? const Center(
                      child: Icon(
                        Icons.construction,
                        color: Colors.grey,
                        size: 50,
                      ),
                    )
                  : null,
            ),
            // Conteúdo
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Tags
                      Row(
                        children: [
                          _buildTag(
                            _getTipoObraText(obra.tipoObra),
                            _getTipoObraColor(obra.tipoObra),
                          ),
                          const SizedBox(width: 8),
                          _buildTag(
                            _getStatusText(obra.status),
                            _getStatusColor(obra.status),
                          ),
                        ],
                      ),
                      // Ações
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit_outlined, color: iconColor),
                            onPressed: () async {
                              final bool? result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EditObraScreen(obra: obra),
                                ),
                              );
                              if (result == true && onObraUpdated != null) {
                                onObraUpdated!();
                              }
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline, color: iconColor),
                            onPressed: onDeletedRequest,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Nome da Obra
                  Text(
                    obra.nome,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Localização
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: Colors.grey.shade600,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          obra.localizacao,
                          style: TextStyle(color: Colors.grey.shade600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  // ---- MUDANÇA AQUI: MOSTRAR CLIENTE NO CARD ----
                  if (obra.nomeCliente.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          color: Colors.grey.shade600,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            "Cliente: ${obra.nomeCliente}",
                            style: TextStyle(color: Colors.grey.shade600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  // ---- FIM DA MUDANÇA ----
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
