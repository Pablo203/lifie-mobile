import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/language_widget.dart';

class NoLoginAppBar extends StatefulWidget implements PreferredSizeWidget {
  const NoLoginAppBar({super.key});

  @override
  State<NoLoginAppBar> createState() => _NoLoginAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _NoLoginAppBarState extends State<NoLoginAppBar> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      actions: [LanguageWidget()],
    );
  }
}
