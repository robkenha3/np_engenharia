// [components/obra_form.dart]

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:np_engenharia/components/custom_form_field.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/components/secondary_button.dart';

import 'package:np_engenharia/data/api/foto_api.dart';

import '../model/obra_model.dart';

class ObraForm extends StatefulWidget {
  final String title;
  final String submitButtonText;
  final Future<void> Function(Obra obra) onSubmit;
  final Obra? initialObra;

  const ObraForm({
    Key? key,
    required this.title,
    required this.submitButtonText,
    required this.onSubmit,
    this.initialObra,
  }) : super(key: key);

  @override
  _ObraFormState createState() => _ObraFormState();
}

class _ObraFormState extends State<ObraForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomeController;
  late TextEditingController _localizacaoController;
  late TextEditingController _descricaoController;
  ObraStatus _selectedStatus = ObraStatus.ativa;
  
  // ---- NOVOS CONTROLADORES E ESTADO ----
  late TextEditingController _nomeClienteController;
  late TextEditingController _telefoneClienteController;
  TipoObra _selectedTipoObra = TipoObra.residencial;
  // ---- FIM DOS NOVOS CONTROLADORES ----

  PlatformFile? _selectedPlatformFile;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.initialObra?.nome);
    _localizacaoController =
        TextEditingController(text: widget.initialObra?.localizacao);
    _descricaoController = TextEditingController(); 
    _selectedStatus = widget.initialObra?.status ?? ObraStatus.ativa;
    
    // ---- INICIALIZANDO OS NOVOS CAMPOS ----
    _nomeClienteController = TextEditingController(text: widget.initialObra?.nomeCliente);
    _telefoneClienteController = TextEditingController(text: widget.initialObra?.telefoneCliente);
    _selectedTipoObra = widget.initialObra?.tipoObra ?? TipoObra.residencial;
    // ---- FIM DA INICIALIZAÇÃO ----
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _localizacaoController.dispose();
    _descricaoController.dispose();
    
    // ---- DISPOSE DOS NOVOS CONTROLADORES ----
    _nomeClienteController.dispose();
    _telefoneClienteController.dispose();
    // ---- FIM DO DISPOSE ----
    
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _selectedPlatformFile = result.files.first;
      });
    }
  }

  Future<void> submitCallback() async {
    if (_nomeController.text.isEmpty || _localizacaoController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nome e Localização são obrigatórios.')),
      );
      return;
    }

    setState(() { _isUploading = true; });

    try {
      String imageUrl = widget.initialObra?.imageUrl ?? '';

      if (_selectedPlatformFile != null) {
        try {
          imageUrl = await uploadCapaObraHybrid(
            widget.initialObra?.id ?? 'temp_id', 
            _selectedPlatformFile!,
          );
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Erro no upload da foto: $e')),
            );
          }
        }
      }

      // ---- ATUALIZANDO O OBJETO A SER SALVO ----
      final obraToSubmit = Obra(
        id: widget.initialObra?.id ?? '',
        nome: _nomeController.text.trim(),
        localizacao: _localizacaoController.text.trim(),
        status: _selectedStatus,
        imageUrl: imageUrl,
        
        // Passando os novos valores
        nomeCliente: _nomeClienteController.text.trim(),
        telefoneCliente: _telefoneClienteController.text.trim(),
        tipoObra: _selectedTipoObra,
      );
      // ---- FIM DA ATUALIZAÇÃO DO OBJETO ----

      await widget.onSubmit(obraToSubmit);

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isUploading = false; });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              CustomFormField(
                label: 'Nome da Obra',
                controller: _nomeController,
              ),
              const SizedBox(height: 16),
              CustomFormField(
                label: 'Localização',
                controller: _localizacaoController,
              ),
              const SizedBox(height: 16),

              // ---- INÍCIO DOS NOVOS CAMPOS DO FORMULÁRIO ----
              CustomFormField(
                label: 'Nome do Cliente',
                controller: _nomeClienteController,
              ),
              const SizedBox(height: 16),
              CustomFormField(
                label: 'Telefone',
                controller: _telefoneClienteController,
                hintText: '(XX) XXXXX-XXXX',
                // TODO: Adicionar máscara de telefone se desejar
              ),
              const SizedBox(height: 16),
              
              const Text(
                'Tipo de Obra',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              // Seletor de Rádio (como na sua imagem)
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() { _selectedTipoObra = TipoObra.residencial; }),
                      child: Row(
                        children: [
                          Radio<TipoObra>(
                            value: TipoObra.residencial,
                            groupValue: _selectedTipoObra,
                            onChanged: (value) {
                              setState(() { _selectedTipoObra = value!; });
                            },
                            activeColor: Color(0xFFC02827),
                          ),
                          const Text('Residencial'),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() { _selectedTipoObra = TipoObra.comercial; }),
                      child: Row(
                        children: [
                          Radio<TipoObra>(
                            value: TipoObra.comercial,
                            groupValue: _selectedTipoObra,
                            onChanged: (value) {
                              setState(() { _selectedTipoObra = value!; });
                            },
                            activeColor: Color(0xFFC02827),
                          ),
                          const Text('Comercial'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // ---- FIM DOS NOVOS CAMPOS ----

              const Text(
                'Status da Obra',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.grey.shade400),
                  color: Colors.white,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<ObraStatus>(
                    isExpanded: true,
                    value: _selectedStatus,
                    items: ObraStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.name.capitalize()),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() { _selectedStatus = value; });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Adicionar Foto de Capa',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: OutlinedButton(
                  onPressed: _isUploading ? null : _pickImage,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade400),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  child: _selectedPlatformFile != null
                      ? Text(
                          'Foto Selecionada: ${_selectedPlatformFile!.name}',
                          textAlign: TextAlign.center,
                        )
                      : const Icon(Icons.add, color: Colors.grey, size: 30),
                ),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: _isUploading ? 'SALVANDO...' : widget.submitButtonText,
                onPressed: _isUploading ? null : submitCallback,
              ),
              const SizedBox(height: 8),
              SecondaryButton(
                text: 'Cancelar',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}