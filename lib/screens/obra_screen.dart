// [screens/obra_screen.dart]

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/model/obra_model.dart';
import 'package:np_engenharia/components/checklist_card.dart';
import 'package:np_engenharia/model/user_model.dart';
import '../data/api/checklist_api.dart';
import '../model/checklist_model.dart';
import 'create_checklist_screen.dart';

class ObraScreen extends StatefulWidget {
  final Obra obra;
  final UserModel user;

  const ObraScreen({Key? key, required this.obra, required this.user})
    : super(key: key);

  @override
  State<ObraScreen> createState() => _ObraScreenState();
}

class _ObraScreenState extends State<ObraScreen> {
  late Future<List<Checklist>> _checklistsFuture;

  @override
  void initState() {
    super.initState();
    _loadChecklists();
  }

  void _loadChecklists() {
    setState(() {
      _checklistsFuture = readAllChecklists(widget.obra.id);
    });
  }

  Future<void> _confirmDelete(Checklist checklist) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Checklist?'),
        content: Text(
          'Deseja realmente excluir o checklist "${checklist.nome}"? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await deleteChecklistItem(widget.obra.id, checklist.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Checklist "${checklist.nome}" excluído.'),
              backgroundColor: Colors.green,
            ),
          );
        }
        _loadChecklists();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao excluir checklist: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // Helpers (Copiados para manter consistência)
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
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.obra.nome,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.obra.localizacao,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
            const SizedBox(height: 12),

            // Tags
            Row(
              children: [
                _buildTag(
                  _getTipoObraText(widget.obra.tipoObra),
                  _getTipoObraColor(widget.obra.tipoObra),
                ),
                const SizedBox(width: 8),
                _buildTag(
                  _getStatusText(widget.obra.status),
                  _getStatusColor(widget.obra.status),
                ),
              ],
            ),

            // ---- MUDANÇA AQUI: DADOS DO CLIENTE (COM ÍCONES) ----
            if (widget.obra.nomeCliente.isNotEmpty ||
                widget.obra.telefoneCliente.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    if (widget.obra.nomeCliente.isNotEmpty)
                      Row(
                        children: [
                          const Icon(
                            Icons.person,
                            size: 20,
                            color: Color(0xFFC02827),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Cliente: ${widget.obra.nomeCliente}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    if (widget.obra.nomeCliente.isNotEmpty &&
                        widget.obra.telefoneCliente.isNotEmpty)
                      const SizedBox(height: 8), // Espaço entre nome e telefone
                    if (widget.obra.telefoneCliente.isNotEmpty)
                      Row(
                        children: [
                          const Icon(
                            Icons.phone,
                            size: 20,
                            color: Color(0xFFC02827),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Tel: ${widget.obra.telefoneCliente}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],

            // ---- FIM DA MUDANÇA ----
            const SizedBox(height: 24),
            const Text(
              'Checklists',
              style: TextStyle(
                color: Color(0xFFC02827),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<Checklist>>(
                future: _checklistsFuture,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<Checklist>> snapshot,
                    ) {
                      if (snapshot.hasError) {
                        return Center(child: Text('Erro: ${snapshot.error}'));
                      }
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text(
                            'Nenhum checklist encontrado.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        );
                      }

                      final checklists = snapshot.data!;

                      return ListView.builder(
                        itemCount: checklists.length,
                        itemBuilder: (context, index) {
                          final checklist = checklists[index];
                          return ChecklistCard(
                            checklist: checklist,
                            idObra: widget.obra.id,
                            user: widget.user,
                            onEdited: (updated) {
                              _loadChecklists();
                            },
                            onDeletedRequest: () {
                              _confirmDelete(checklist);
                            },
                          );
                        },
                      );
                    },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: PrimaryButton(
          text: 'Adicionar novo checklist',
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CreateChecklistScreen(obraId: widget.obra.id),
              ),
            );

            if (result is Checklist) {
              _loadChecklists();
            }
          },
        ),
      ),
    );
  }
}
