import 'package:flutter/material.dart';
import 'package:np_engenharia/model/secao_model.dart';
import 'package:np_engenharia/model/item_model.dart';
import 'package:np_engenharia/screens/create_item_screen.dart';
import 'package:np_engenharia/screens/edit_item_screen.dart';
import 'package:np_engenharia/data/api/secao_api.dart';
import 'package:np_engenharia/data/api/item_api.dart';

class SecaoCard extends StatefulWidget {
  final Secao secao;
  final String? obraId;
  final String? checklistId;
  final VoidCallback? onDelete;
  final Future<String?> Function()? ensureChecklistPersisted;

  const SecaoCard({Key? key, required this.secao, this.obraId, this.checklistId, this.onDelete, this.ensureChecklistPersisted}) : super(key: key);

  @override
  _SecaoCardState createState() => _SecaoCardState();
}

class _SecaoCardState extends State<SecaoCard> {
  late List<Item> items;

  @override
  void initState() {
    super.initState();
    items = List<Item>.from(widget.secao.itens ?? <Item>[]);
  }

  Future<void> _confirmDeleteSecao() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir seção?'),
        content: Text('Deseja realmente excluir a seção "${widget.secao.nome}"? Isso também removerá os itens.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir')),
        ],
      ),
    );

    if (confirmed != true) return;

    final oId = widget.obraId;
    final cId = widget.checklistId;

    if (oId == null || oId.isEmpty || cId == null || cId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contexto ausente para excluir seção.')));
      }
      return;
    }

    try {
      await deleteSecao(oId, cId, widget.secao.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seção excluída com sucesso.')));
      }
      // Notifica o pai para remover a seção da lista
      widget.onDelete?.call();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao excluir seção: $e')));
      }
    }
  }

  Future<void> _confirmDeleteItem(Item item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir item?'),
        content: Text('Deseja realmente excluir o item "${item.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Excluir')),
        ],
      ),
    );

    if (confirmed != true) return;

    final oId = widget.obraId;
    final cId = widget.checklistId;

    if (oId == null || oId.isEmpty || cId == null || cId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contexto ausente para excluir item.')));
      }
      return;
    }

    try {
      await deleteItem(oId, cId, widget.secao.id, item.id);
      if (mounted) {
        setState(() {
          items.removeWhere((i) => i.id == item.id);
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Item excluído com sucesso.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao excluir item: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey.shade100,
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(widget.secao.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${items.length} itens criados'),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Color.fromARGB(255, 0, 0, 0)),
          onPressed: _confirmDeleteSecao,
        ),
        children: [
          for (final item in items)
            ListTile(
              title: Text(item.nome),
              dense: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () {
                      if (widget.obraId == null || widget.checklistId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text('Contexto ausente para editar item.'),
                        ));
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditItemScreen(
                            obraId: widget.obraId!,
                            checklistId: widget.checklistId!,
                            secaoId: widget.secao.id,
                            item: item,
                          ),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Color.fromARGB(255, 0, 0, 0), size: 20),
                    onPressed: () => _confirmDeleteItem(item),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: OutlinedButton(
              onPressed: () async {
                String? oId = widget.obraId;
                String? cId = widget.checklistId;

                // If checklist ID is missing try to persist the checklist using the provided callback
                if ((cId == null || cId.isEmpty) && widget.ensureChecklistPersisted != null) {
                  final persistedId = await widget.ensureChecklistPersisted!();
                  if (persistedId != null && persistedId.isNotEmpty) {
                    cId = persistedId;
                  }
                }

                // If secao id is still empty, try to read sections from backend and match by name
                String? secaoId = widget.secao.id;
                if ((secaoId == null || secaoId.isEmpty) && cId != null && cId.isNotEmpty && widget.obraId != null) {
                  try {
                    final secoes = await readAllSecao(widget.obraId!, cId);
                    final match = secoes.firstWhere(
                      (s) => s.nome.trim() == widget.secao.nome.trim(),
                      orElse: () => Secao(id: '', nome: '', itens: []),
                    );
                    if (match.id.isNotEmpty) {
                      secaoId = match.id;
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao buscar seções: $e')));
                    }
                  }
                }

                if (oId == null || oId.isEmpty || cId == null || cId.isEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Não foi possível criar item: contexto ausente (obra/checklist).'),
                    ));
                  }
                  return;
                }

                // Use the resolved secaoId if available, otherwise fallback to widget.secao.id
                final useSecaoId = (secaoId != null && secaoId.isNotEmpty) ? secaoId : widget.secao.id;

                if (useSecaoId == null || useSecaoId.isEmpty) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível criar item: seção inexistente.')));
                  }
                  return;
                }

                final created = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateItemScreen(obraId: oId!, checklistId: cId!, secaoId: useSecaoId),
                  ),
                );

                if (created != null && created is Item) {
                  if (mounted) {
                    setState(() {
                      items.add(created);
                    });
                  }
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFC02827),
                side: const BorderSide(color: Color(0xFFC02827)),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.add, size: 18),
                  SizedBox(width: 8),
                  Text('Adicionar item', style: TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
