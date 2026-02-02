// [components/item_form.dart]

import 'package:flutter/material.dart';
import 'package:np_engenharia/components/custom_form_field.dart';
import 'package:np_engenharia/components/primary_button.dart';
import 'package:np_engenharia/components/secondary_button.dart';
import 'package:np_engenharia/model/item_model.dart';

class ItemForm extends StatefulWidget {
  final String title;
  final Item? initialItem;
  final Function(Item) onSubmit;

  const ItemForm({
    Key? key,
    required this.title,
    required this.onSubmit,
    this.initialItem,
  }) : super(key: key);

  @override
  _ItemFormState createState() => _ItemFormState();
}

class _ItemFormState extends State<ItemForm> {
  late TextEditingController _nomeController;
  late TextEditingController _descricaoController;
  bool _midiaObrigatoria = false;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.initialItem?.nome);
    _descricaoController = TextEditingController(
      text: widget.initialItem?.observacao,
    );
    _midiaObrigatoria = widget.initialItem?.midiaObrigatoria ?? false;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),

            // Seu CustomFormField original (sem validator)
            CustomFormField(label: 'Nome do Item', controller: _nomeController),
            const SizedBox(height: 16),

            // Seu CustomFormField original (sem validator)
            CustomFormField(
              label: 'Descrição (opcional)',
              hintText: 'Adicionar observação...',
              controller: _descricaoController,
            ),
            const SizedBox(height: 16),

            // ---- SEU CHECKBOXLISTTILE ORIGINAL (INTACTO) ----
            CheckboxListTile(
              title: const Text('Mídia Obrigatória'),
              value: _midiaObrigatoria,
              onChanged: (bool? value) {
                if (value != null) {
                  setState(() {
                    _midiaObrigatoria = value;
                  });
                }
              },
              activeColor: const Color(0xFFC02827),
              controlAffinity:
                  ListTileControlAffinity.leading, // Checkbox na esquerda
            ),

            // ---- FIM DO SEU CHECKBOX ----
            const SizedBox(height: 16),

            // ---- BOTÃO "ENVIAR MÍDIA" REMOVIDO DAQUI ----
            /*
            OutlinedButton.icon(
              onPressed: () { ... },
              icon: const Icon(Icons.upload_file, color: Color(0xFFC02827)),
              label: const Text('Enviar mídia'),
              style: OutlinedButton.styleFrom(...),
            ),
            */
            // ---- FIM DA REMOÇÃO ----

            // O SizedBox(height: 40) original
            const SizedBox(height: 40),

            // Botão Salvar (lógica original)
            PrimaryButton(
              text: 'Salvar Item',
              onPressed: () {
                if (_nomeController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nome do item é obrigatório.'),
                      // Removido o backgroundColor: Colors.red que eu tinha adicionado
                    ),
                  );
                  return;
                }

                final item = Item(
                  nome: _nomeController.text.trim(),
                  observacao: _descricaoController.text,
                  midiaObrigatoria: _midiaObrigatoria,
                );
                widget.onSubmit(item);
              },
            ),
            const SizedBox(height: 8),

            // Botão Cancelar (original)
            SecondaryButton(
              text: 'Cancelar',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
