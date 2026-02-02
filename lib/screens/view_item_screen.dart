// [screens/view_item_screen.dart]

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/components/secondary_button.dart'; 
import 'package:np_engenharia/data/api/item_api.dart';
import 'package:np_engenharia/data/api/foto_api.dart';
import 'package:np_engenharia/model/item_model.dart';
import 'package:np_engenharia/model/foto_model.dart';
import 'package:np_engenharia/model/user_model.dart'; 
import 'package:np_engenharia/screens/validation_feedback_screen.dart'; 
import 'package:file_picker/file_picker.dart';

class ViewItemScreen extends StatefulWidget {
  final Item item;
  final String obraId;
  final String checklistId;
  final String secaoId;
  final UserModel user; 

  const ViewItemScreen({
    Key? key,
    required this.item,
    required this.obraId,
    required this.checklistId,
    required this.secaoId,
    required this.user, 
  }) : super(key: key);

  @override
  _ViewItemScreenState createState() => _ViewItemScreenState();
}

class _ViewItemScreenState extends State<ViewItemScreen> {
  late ItemStatus _selectedStatus;
  late TextEditingController _observacaoController;
  late List<Foto> _fotos;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.item.status;
    _observacaoController = TextEditingController(text: widget.item.observacao);
    _fotos = widget.item.foto ?? [];
  }

  @override
  void dispose() {
    _observacaoController.dispose();
    super.dispose();
  }

  // Função de upload (INTACTA)
  Future<void> _pickAndUploadPhoto() async {
    if (_isLoading) return;
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null && result.files.isNotEmpty) {
      final PlatformFile platformFile = result.files.first;
      if (platformFile.bytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Conteúdo do arquivo não disponível.')),
          );
        }
        return;
      }
      setState(() { _isLoading = true; });
      try {
        final String fileName = platformFile.name;
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Fazendo upload de $fileName...')),
          );
        }
        final String newUrl = await uploadFotoItem(
          idObra: widget.obraId,
          idChecklist: widget.checklistId,
          idSecao: widget.secaoId,
          idItem: widget.item.id,
          file: platformFile,
        );
        final Foto newFotoWithId = await createFoto(
          idObra: widget.obraId,
          idChecklist: widget.checklistId,
          idSecao: widget.secaoId,
          idItem: widget.item.id,
          url: newUrl,
          nomeArquivo: fileName,
        );
        if (mounted) {
          setState(() {
            _fotos.add(newFotoWithId);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Foto salva com sucesso!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Erro ao enviar foto: $e')));
        }
      } finally {
        if (mounted) {
          setState(() { _isLoading = false; });
        }
      }
    }
  }

  // Helpers de Cor (INTACTOS)
  Color _getBackgroundColor(ItemStatus status) {
    switch (status) {
      case ItemStatus.sim: return Colors.green.shade100;
      case ItemStatus.nao: return Colors.red.shade100;
      case ItemStatus.pendente: return Colors.orange.shade100;
      case ItemStatus.naoSeAplica: return Colors.grey.shade200;
    }
  }
  Color _getForegroundColor(ItemStatus status) {
    switch (status) {
      case ItemStatus.sim: return Colors.green.shade700;
      case ItemStatus.nao: return Colors.red.shade700;
      case ItemStatus.pendente: return Colors.orange.shade700;
      case ItemStatus.naoSeAplica: return Colors.grey.shade700;
    }
  }
  String _getStatusText(ItemStatus status) {
    switch (status) {
      case ItemStatus.sim: return 'Sim';
      case ItemStatus.nao: return 'Não';
      case ItemStatus.pendente: return 'Pendente';
      case ItemStatus.naoSeAplica: return 'N/A';
    }
  }

  // Lógica de Pop-ups (INTACTA)
  Future<void> _showValidationPopup() async { 
    await showDialog( 
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Icon(Icons.check_circle_outline, color: Color(0xFFC02827), size: 50),
        content: const Text(
          'Item enviado para validação!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  void _showAccessRestrictedPopup() {
     showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Icon(Icons.lock_outline, color: Color(0xFFC02827), size: 50),
        content: const Text(
          'Acesso restrito ao gerente',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // ---- MUDANÇA NA NAVEGAÇÃO (Reportar) ----
  Future<void> _handleReportButton() async { // <-- MUDANÇA (Adicionado async)
    if (widget.user.cargo == 'gerente') {
      
      // ESPERA pelo resultado da tela de Feedback
      final result = await Navigator.push( // <-- MUDANÇA (Adicionado await)
        context,
        MaterialPageRoute(
          builder: (context) => ValidationFeedbackScreen(
            user: widget.user,
            item: widget.item,
            obraId: widget.obraId,
            checklistId: widget.checklistId,
            secaoId: widget.secaoId,
          ),
        ),
      );

      // Se o gerente salvou (Aprovou/Rejeitou), a tela C retornou um Item.
      // Agora, vamos fechar a tela B e enviar o item de volta para a tela A.
      if (result is Item) {
        if (mounted) {
          Navigator.pop(context, result);
        }
      }
      
    } else {
      _showAccessRestrictedPopup();
    }
  }
  // ---- FIM DA MUDANÇA ----

  // Função _saveItem (INTACTA)
  Future<void> _saveItem() async {
    if (_isLoading) return;

    if (widget.item.midiaObrigatoria &&
        _selectedStatus == ItemStatus.sim &&
        _fotos.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mídia é obrigatória para o status "Sim".'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return; 
    }

    setState(() { _isLoading = true; });

    try {
      ValidationStatus newValidationStatus;
      
      if (_selectedStatus == ItemStatus.sim) {
        newValidationStatus = ValidationStatus.pendente;
      } else {
        newValidationStatus = ValidationStatus.naoAplicavel;
      }

      final updatedItem = Item(
        id: widget.item.id,
        nome: widget.item.nome,
        midiaObrigatoria: widget.item.midiaObrigatoria,
        foto: _fotos,
        status: _selectedStatus, 
        observacao: _observacaoController.text.trim(),
        
        validationStatus: newValidationStatus, 
        validationFeedback: (newValidationStatus == ValidationStatus.naoAplicavel) 
                            ? null 
                            : widget.item.validationFeedback,
        managerName: (newValidationStatus == ValidationStatus.naoAplicavel) 
                            ? null 
                            : widget.item.managerName,
        validationDate: (newValidationStatus == ValidationStatus.naoAplicavel) 
                            ? null 
                            : widget.item.validationDate,
      );

      await updateItem(
        widget.obraId,
        widget.checklistId,
        widget.secaoId,
        updatedItem,
      );

      if (mounted) {
        if (_selectedStatus == ItemStatus.sim) {
          await _showValidationPopup(); 
        }
        Navigator.pop(context, updatedItem);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao salvar item: $e')));
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  // Função de deletar foto (INTACTA)
  Future<void> _deletePhoto(Foto fotoToDelete) async {
    if (_isLoading) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Foto?'),
        content: const Text('Deseja realmente excluir esta foto?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() { _isLoading = true; });
    try {
      await deleteFotoFromFirestore(
        idObra: widget.obraId,
        idChecklist: widget.checklistId,
        idSecao: widget.secaoId,
        idItem: widget.item.id,
        idFoto: fotoToDelete.id,
      );
      if (mounted) {
        setState(() { _fotos.removeWhere((f) => f.id == fotoToDelete.id); });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Foto excluída com sucesso!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao excluir foto: $e')));
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  // Galeria de fotos (INTACTA)
  Widget _buildPhotoGallery() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: OutlinedButton(
              onPressed: _pickAndUploadPhoto,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.grey.shade400),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
              ),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add, color: Colors.grey, size: 30),
            ),
          ),
          const SizedBox(width: 16),
          ..._fotos.map((foto) {
            final imageUrl = foto.url ?? '';
            return Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Container(
                      width: 100,
                      height: 100,
                      color: Colors.grey.shade300,
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image, size: 30),
                            )
                          : const Icon(Icons.image, size: 30, color: Colors.grey),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: InkWell(
                      onTap: () => _deletePhoto(foto),
                      child: const CircleAvatar(
                        radius: 10,
                        backgroundColor: Colors.red,
                        child: Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // Widget build (INTACTO)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(title: ''),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.nome,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // Seletor de Status (INTACTO)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Status',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Container(
                    height: 40, 
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    decoration: BoxDecoration(
                      color: _getBackgroundColor(_selectedStatus), 
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<ItemStatus>(
                        value: _selectedStatus,
                        icon: Icon(
                          Icons.arrow_drop_down,
                          color: _getForegroundColor(_selectedStatus),
                        ),
                        selectedItemBuilder: (BuildContext context) {
                          return ItemStatus.values.map((ItemStatus status) {
                            return Center(
                              child: Text(
                                _getStatusText(status),
                                style: TextStyle(
                                  color: _getForegroundColor(_selectedStatus),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            );
                          }).toList();
                        },
                        dropdownColor: Colors.white,
                        onChanged: (ItemStatus? newValue) {
                          if (newValue != null) {
                            setState(() { _selectedStatus = newValue; });
                          }
                        },
                        items: ItemStatus.values.map((ItemStatus status) {
                          return DropdownMenuItem<ItemStatus>(
                            value: status,
                            child: Text(
                              _getStatusText(status),
                              style: const TextStyle(color: Colors.black),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Observação (INTACTA)
              const Text(
                'Observação',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _observacaoController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Adicionar observação...',
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Colors.black, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Seção de Fotos (INTACTA)
              Text(
                'Adicionar Foto ${widget.item.midiaObrigatoria ? "(Obrigatório)" : ""}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildPhotoGallery(),
            ],
          ),
        ),
      ),
      // Bottom Bar (INTACTO)
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrimaryButton(
              text: _isLoading ? 'SALVANDO...' : 'Salvar Item',
              onPressed: _isLoading ? null : _saveItem,
            ),
            const SizedBox(height: 8),
            SecondaryButton(
              text: 'Reportar Item',
              onPressed: (_selectedStatus == ItemStatus.sim && !_isLoading) 
                  ? _handleReportButton 
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}