import 'package:flutter/material.dart';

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
      actions: [
        PopupMenuButton<Map<String, String>>(
          onSelected: (Map<String, String> selectedFlag) {
            setState(() {
              selectedFlagPath = selectedFlag['path']!;
              selectedLanguage = selectedFlag['name']!;
            });
          },
          itemBuilder: (BuildContext context) {
            return flags.map((flag) {
              return PopupMenuItem<Map<String, String>>(
                value: flag,
                child: Row(
                  children: [
                    Image.asset(flag['path']!, width: 24, height: 24),
                    const SizedBox(width: 10),
                    Text(flag['name']!),
                  ],
                ),
              );
            }).toList();
          },
          child: Row(
            children: [
              Container(
                margin: const EdgeInsets.all(7),
                child: Image.asset(selectedFlagPath, width: 40, height: 40),
              ),
              const Icon(Icons.arrow_drop_down),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ],
    );
  }
}
