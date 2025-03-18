import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LanguageWidget extends StatefulWidget {
  const LanguageWidget({super.key});

  @override
  State<LanguageWidget> createState() => _LanguageWidgetState();
}

class _LanguageWidgetState extends State<LanguageWidget> {
  String selectedFlagPath = 'assets/img/flags/poland-flag-circular-64.png';
  String selectedLanguage = "Polski";

  final List<Map<String, String>> flags = [
    {
      'name': 'Polski',
      'path': 'assets/img/flags/poland-flag-circular-64.png',
      'locale': 'pl'
    },
    {
      'name': 'English',
      'path': 'assets/img/flags/uk-flag-circular-64.png',
      'locale': 'en'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Map<String, String>>(
      tooltip: context.tr('__COMPONENTS__.LANGUAGE.TOOLTIP'),
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(maxWidth: 50),
      onSelected: (Map<String, String> selectedFlag) {
        context.setLocale(Locale(selectedFlag['locale']!));
        setState(() {
          selectedFlagPath = selectedFlag['path']!;
          selectedLanguage = selectedFlag['name']!;
        });
      },
      itemBuilder: (BuildContext context) {
        return flags.map((flag) {
          return PopupMenuItem<Map<String, String>>(
              padding: EdgeInsets.only(left: 9),
              textStyle: TextStyle(),
              value: flag,
              child: Image.asset(flag['path']!, width: 32, height: 32));
        }).toList();
      },
      child: Container(
        margin: const EdgeInsets.all(5),
        child: Image.asset(selectedFlagPath, width: 40, height: 40),
      ),
    );
  }
}
