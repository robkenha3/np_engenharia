// [components/custom_app_bar.dart]

import 'package:flutter/material.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions; // <-- CAMPO ADICIONADO

  const CustomAppBar({
    Key? key,
    required this.title,
    this.showBackButton = true,
    this.actions, // <-- CAMPO ADICIONADO
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      backgroundColor: Colors.transparent,
      centerTitle: true,
      automaticallyImplyLeading: showBackButton,
      iconTheme: const IconThemeData(size: 30),
      actions: actions, // <-- CAMPO ADICIONADO
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
