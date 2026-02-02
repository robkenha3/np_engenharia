// [components/custom_form_field.dart]

import 'package:flutter/material.dart';

enum FormFieldType { text, password }

class CustomFormField extends StatelessWidget {
  final String label;
  final String? hintText;
  final FormFieldType type;
  final TextEditingController? controller;
  // --- NOSSAS ATUALIZAÇÕES ---
  final String? Function(String?)? validator;
  final int? maxLines;
  // --- FIM DAS ATUALIZAÇÕES ---

  const CustomFormField({
    Key? key,
    required this.label,
    this.hintText,
    this.type = FormFieldType.text,
    this.controller,
    // --- NOSSAS ATUALIZAÇÕES ---
    this.validator,
    this.maxLines,
    // --- FIM DAS ATUALIZAÇÕES ---
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: type == FormFieldType.password,
          // --- NOSSAS ATUALIZAÇÕES ---
          validator: validator,
          // Se for senha, maxLines é 1. Senão, usa o maxLines (padrão 1)
          maxLines: (type == FormFieldType.password) ? 1 : maxLines,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          // --- FIM DAS ATUALIZAÇÕES ---
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: Colors.grey.shade400),
            filled: true,
            fillColor: Colors.white,

            // Bordas (incluindo as de erro do login)
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: const BorderSide(width: 1.5),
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
        ),
      ],
    );
  }
}
