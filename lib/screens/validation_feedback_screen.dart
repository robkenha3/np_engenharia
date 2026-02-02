// [screens/validation_feedback_screen.dart]

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_app_bar.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/components/secondary_button.dart';
import 'package:np_engenharia/data/api/item_api.dart'; 
import 'package:np_engenharia/model/item_model.dart';
import 'package:np_engenharia/model/user_model.dart';

class ValidationFeedbackScreen extends StatefulWidget {
  final UserModel user;
  final Item item;
  final String obraId;
  final String checklistId;
  final String secaoId;

  const ValidationFeedbackScreen({
    Key? key,
    required this.user,
    required this.item,
    required this.obraId,
    required this.checklistId,
    required this.secaoId,
  }) : super(key: key);

  @override
  State<ValidationFeedbackScreen> createState() =>
      _ValidationFeedbackScreenState();
}

class _ValidationFeedbackScreenState extends State<ValidationFeedbackScreen> {
  final TextEditingController _feedbackController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false; 

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  // --- MUDANÇA AQUI ---
  Future<void> _approveItem() async {
    setState(() { _isLoading = true; });

    try {
      final approvedItem = Item(
        id: widget.item.id,
        nome: widget.item.nome,
        status: widget.item.status, 
        observacao: widget.item.observacao,
        midiaObrigatoria: widget.item.midiaObrigatoria,
        foto: widget.item.foto,
        validationStatus: ValidationStatus.aprovado,
        validationFeedback: _feedbackController.text.trim().isEmpty 
                              ? "Aprovado" 
                              : _feedbackController.text.trim(),
        managerName: widget.user.nome, 
        validationDate: DateTime.now(),
      );
      
      await updateItem(
        widget.obraId, 
        widget.checklistId, 
        widget.secaoId, 
        approvedItem
      );
      
      if (mounted) {
        // Retorna o item ATUALIZADO para a tela anterior (ViewItemScreen)
        Navigator.pop(context, approvedItem); 
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item Aprovado!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao aprovar item: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  // --- MUDANÇA AQUI ---
  Future<void> _rejectItem() async {
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, adicione um feedback para rejeitar o item.'),
          backgroundColor: Colors.red,
        ),
      );
      _formKey.currentState?.validate(); 
      return;
    }

    setState(() { _isLoading = true; });

    try {
      final rejectedItem = Item(
        id: widget.item.id,
        nome: widget.item.nome,
        status: widget.item.status, 
        observacao: widget.item.observacao,
        midiaObrigatoria: widget.item.midiaObrigatoria,
        foto: widget.item.foto,
        validationStatus: ValidationStatus.rejeitado,
        validationFeedback: _feedbackController.text.trim(), 
        managerName: widget.user.nome, 
        validationDate: DateTime.now(),
      );

      await updateItem(
        widget.obraId, 
        widget.checklistId, 
        widget.secaoId, 
        rejectedItem
      );

      if (mounted) {
        // Retorna o item ATUALIZADO para a tela anterior (ViewItemScreen)
        Navigator.pop(context, rejectedItem); 
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Item Rejeitado.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao rejeitar item: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: '', 
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.item.nome,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Item enviado para validação.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
              const SizedBox(height: 24),
              const Text(
                'Feedback',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _feedbackController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Descreva o motivo da rejeição...',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Colors.black, width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                    borderSide: const BorderSide(color: Colors.red, width: 1.5),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'O feedback é obrigatório para rejeitar.';
                  }
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                text: _isLoading ? 'SALVANDO...' : 'Aprovar Item',
                onPressed: _isLoading ? null : _approveItem, 
              ),
              const SizedBox(height: 8),
              SecondaryButton(
                text: _isLoading ? 'SALVANDO...' : 'Rejeitar Item',
                onPressed: _isLoading ? null : _rejectItem, 
              ),
            ],
          ),
        ),
      ),
    );
  }
}