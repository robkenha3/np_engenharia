import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:np_engenharia/components/custom_form_field.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/components/secondary_button.dart';
import 'package:np_engenharia/components/secao_card.dart';
import 'package:np_engenharia/data/api/checklist_api.dart';
import 'package:np_engenharia/data/api/secao_api.dart';
import 'package:np_engenharia/model/checklist_model.dart';
import 'package:np_engenharia/model/item_model.dart';
import 'package:np_engenharia/model/secao_model.dart';

class ChecklistForm extends StatefulWidget {
  final String title;
  final String submitButtonText;
  final Function(Checklist) onSubmit;
  final Checklist? initialChecklist;
  final String obraId;

  const ChecklistForm({
    Key? key,
    required this.title,
    required this.submitButtonText,
    required this.onSubmit,
    required this.obraId,
    this.initialChecklist,
  }) : super(key: key);

  @override
  _ChecklistFormState createState() => _ChecklistFormState();
}

class _ChecklistFormState extends State<ChecklistForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  late TextEditingController _dataController;
  DateTime _selectedDate = DateTime.now();
  List<Secao> _secoes = [];
  String? _createdChecklistId;

  bool _isAddingSecao = false;
  final _newSecaoNameController = TextEditingController();

  void _addSecao() {
    final nomeSecao = _newSecaoNameController.text.trim();

    if (nomeSecao.isNotEmpty) {
      final newSecao = Secao(nome: nomeSecao, itens: [], id: '');

      setState(() {
        _secoes.add(newSecao);
        _newSecaoNameController.clear();
        _isAddingSecao = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(
      text: widget.initialChecklist?.nome,
    );
    _dataController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(_selectedDate),
    );
    if (widget.initialChecklist != null) {
      // We're editing an existing checklist: preserve its id, date and sections' ids
      _selectedDate = widget.initialChecklist!.data;
      _dataController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
      _createdChecklistId = widget.initialChecklist!.id;

      _secoes = widget.initialChecklist!.secoes!
          .map(
            (s) => Secao(
              nome: s.nome,
              itens: List<Item>.from(s.itens ?? <Item>[]),
              id: s.id,
            ),
          )
          .toList();
    }
  }

  // Ensure the checklist (and its sections) are persisted and return the checklist id.
  Future<String?> _ensureChecklistPersisted() async {
    if (_createdChecklistId != null && _createdChecklistId!.isNotEmpty) {
      return _createdChecklistId;
    }

    if (_nomeController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nome do checklist é obrigatório.')));
      }
      return null;
    }

    Checklist newChecklist = Checklist(nome: _nomeController.text.trim(), data: _selectedDate);

    try {
      await createChecklist(widget.obraId, newChecklist);
      final checklistId = newChecklist.id;
      if (checklistId.isEmpty) return null;

      // Persist sections
      for (int i = 0; i < _secoes.length; i++) {
        final Secao secao = _secoes[i];

        if (secao.nome.trim().isEmpty) continue;

        try {
          final secaoId = await createSecao(widget.obraId, checklistId, secao);
          _secoes[i] = Secao(id: secaoId, nome: secao.nome, itens: secao.itens);
        } catch (_) {}
      }

      setState(() {
        _createdChecklistId = checklistId;
      });

      return checklistId;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao criar checklist: $e')));
      }
      return null;
    }
  }

  @override
  void dispose() {
    _newSecaoNameController.dispose();
    _nomeController.dispose();
    _dataController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dataController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
      });
    }
  }

  Widget _buildAddSecaoInput() {
    return Card(
      color: Colors.grey.shade100,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _newSecaoNameController,
                decoration: InputDecoration(
                  labelText: 'Nome da Seção',
                  floatingLabelStyle: const TextStyle(color: Colors.black),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                autofocus: true,
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                _addSecao();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC02827),
                foregroundColor: Colors.white,
              ),
              child: const Text('Adicionar'),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _newSecaoNameController.clear();
                  _isAddingSecao = false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    CustomFormField(
                      label: 'Nome do Checklist',
                      controller: _nomeController,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Data',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _dataController,
                      readOnly: true,
                      onTap: () => _selectDate(context),
                      decoration: InputDecoration(
                        suffixIcon: const Icon(Icons.calendar_today),
                        fillColor: Colors.white,
                        filled: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: BorderSide(color: Colors.grey.shade400),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0),
                          borderSide: const BorderSide(
                            color: Colors.black,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Seções',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _secoes.length,
                      itemBuilder: (context, index) {
                        return SecaoCard(
                          secao: _secoes[index],
                          obraId: widget.obraId,
                          checklistId: _createdChecklistId,
                          onDelete: () {
                            setState(() {
                              _secoes.removeAt(index);
                            });
                          },
                          ensureChecklistPersisted: _ensureChecklistPersisted,
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    if (_isAddingSecao)
                      _buildAddSecaoInput()
                    else
                      SecondaryButton(
                        text: 'Adicionar seção',
                        onPressed: () {
                          // Esta lógica está ATIVADA para mostrar o campo de input
                          setState(() {
                            _isAddingSecao = true;
                          });
                        },
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PrimaryButton(
                    text: widget.submitButtonText,
                    onPressed: () async {
                      // Ensure obraId is present
                      if (widget.obraId.isEmpty) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contexto da obra ausente.')));
                        }
                        return;
                      }
                      if (_nomeController.text.trim().isEmpty) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Nome do checklist é obrigatório.')),
                          );
                        }
                        return;
                      }

                      final isEdit = widget.initialChecklist != null;

                      // Build checklist object to submit
                      Checklist checklistToSubmit = Checklist(
                        id: isEdit ? widget.initialChecklist!.id : '',
                        nome: _nomeController.text.trim(),
                        data: _selectedDate,
                        secoes: _secoes,
                      );

                      // If editing, update existing checklist and its sections.
                      if (isEdit) {
                        final checklistId = checklistToSubmit.id;

                        if (checklistId.isEmpty) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ID do checklist inválido para atualização.')));
                          }
                          return;
                        }

                        // Ensure sections: create new ones or update existing
                        for (int i = 0; i < _secoes.length; i++) {
                          final Secao secao = _secoes[i];

                          if (secao.nome.trim().isEmpty) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Nome da seção não pode ser vazio.')),
                              );
                            }
                            return;
                          }

                          try {
                            if (secao.id.isEmpty) {
                              final secaoId = await createSecao(widget.obraId, checklistId, secao);
                              _secoes[i] = Secao(id: secaoId, nome: secao.nome, itens: secao.itens);
                            } else {
                              await updateSecao(widget.obraId, checklistId, secao);
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao salvar seção "${secao.nome}": $e')));
                            }
                          }
                        }

                        // Let the caller perform the checklist document update
                        widget.onSubmit(checklistToSubmit);
                        return;
                      }

                      // Creation flow (unchanged)
                      try {
                        String checklistId = _createdChecklistId ?? '';

                        // If checklist already persisted earlier (via ensureChecklistPersisted), reuse it
                        if (checklistId.isEmpty) {
                          await createChecklist(widget.obraId, checklistToSubmit);
                          checklistId = checklistToSubmit.id;
                        }

                        if (checklistId.isEmpty) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('O ID do Checklist não foi retornado pela API.')));
                          }
                          return;
                        }

                        // Marca que agora temos o id criado
                        _createdChecklistId = checklistId;

                        // Criar seções e propagar IDs retornados
                        for (int i = 0; i < _secoes.length; i++) {
                          final Secao secao = _secoes[i];

                          // Validação: nome da seção não pode ser vazio
                          if (secao.nome.trim().isEmpty) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Nome da seção não pode ser vazio.')),
                              );
                            }
                            return;
                          }

                            try {
                              // if section already has id, skip creation
                              if (secao.id.isNotEmpty) continue;
                              final secaoId = await createSecao(widget.obraId, checklistId, secao);
                              _secoes[i] = Secao(id: secaoId, nome: secao.nome, itens: secao.itens);
                            } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Erro ao criar seção "${secao.nome}": $e')),
                              );
                            }
                          }
                        }

                        widget.onSubmit(checklistToSubmit);

                        // Caller will handle navigation (CreateChecklistScreen will pop)
                        return;
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao criar checklist: $e')));
                        }
                        return;
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  SecondaryButton(
                    text: 'Cancelar',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
