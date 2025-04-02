import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:lifie_mobile/core/utils/language.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';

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
  initState() {
    super.initState();
    initLanguage();
  }

  Future<void> initLanguage() async {
    bool isSet = false;
    final insideContext = context;

    final localStorageLang = await getLanguage();
    setState(() {
      if (localStorageLang == 'pl') {
        selectedFlagPath = 'assets/img/flags/poland-flag-circular-64.png';
      } else if (localStorageLang == 'en') {
        selectedFlagPath = 'assets/img/flags/uk-flag-circular-64.png';
      }
    });

    if (localStorageLang != null && !isSet) {
      if (insideContext.mounted) {
        insideContext.setLocale(Locale(localStorageLang));
        storeLanguage(localStorageLang);
        isSet = true;
      }
      return;
    }

    final jwt = await getJWT();
    if (jwt == null && !isSet) {
      if (insideContext.mounted) {
        insideContext.setLocale(Locale('pl'));
        isSet = true;
      }
      return;
    }
    if (insideContext.mounted) {
      final userPrefrences =
          await UserProfileRepository(insideContext).getUserPreferences();
      if (userPrefrences != null && !isSet) {
        if (insideContext.mounted) {
          insideContext.setLocale(Locale(userPrefrences['language']));
          storeLanguage(userPrefrences['language']);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Map<String, String>>(
      tooltip: context.tr('__COMPONENTS__.LANGUAGE.TOOLTIP'),
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(maxWidth: 50),
      onSelected: (Map<String, String> selectedFlag) {
        context.setLocale(Locale(selectedFlag['locale']!));
        storeLanguage(selectedFlag['locale']!);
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
