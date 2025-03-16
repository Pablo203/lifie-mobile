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
  String selectedFlagPath = 'assets/img/flags/poland-flag-circular-64.png';
  String selectedLanguage = "Polski";

  final List<Map<String, String>> flags = [
    {'name': 'Polski', 'path': 'assets/img/flags/poland-flag-circular-64.png'},
    {'name': 'English', 'path': 'assets/img/flags/uk-flag-circular-64.png'},
  ];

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
