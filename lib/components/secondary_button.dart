// [components/secondary_button.dart]
// (Permitindo que onPressed seja nulo, para desabilitar o botão)

import 'package:flutter/material.dart';

class SecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // <-- MUDANÇA AQUI
  final double? width;
  final double height;

  const SecondaryButton({
    Key? key,
    required this.text,
    required this.onPressed, // <-- MANTIDO (mas o tipo é nulo)
    this.width,
    this.height = 52.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed, // <-- Agora aceita nulo
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFFC02827),
          // Cor do botão desabilitado
          disabledBackgroundColor: Colors.grey.shade200,
          disabledForegroundColor: Colors.grey.shade400,
          side: BorderSide(
            color: onPressed != null
                ? const Color(0xFFC02827)
                : Colors.grey.shade400, // Borda cinza se desabilitado
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        child: Text(text),
      ),
    );
  }
}
