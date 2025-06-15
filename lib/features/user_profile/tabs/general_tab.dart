import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';

class GeneralTab extends StatefulWidget {
  final bool darkModeCheckboxValue;
  final String userLanguage;
  const GeneralTab(
      {super.key,
      required this.userLanguage,
      required this.darkModeCheckboxValue});

  @override
  State<GeneralTab> createState() => _GeneralTabState();
}

class _GeneralTabState extends State<GeneralTab> {
  final _generalFormKey = GlobalKey<FormState>();

  List<Map<String, String>> languages = [];

  bool darkModeEnabled = false;
  String selectedLanguage = '';

  @override
  void initState() {
    super.initState();
    darkModeEnabled = widget.darkModeCheckboxValue;
    selectedLanguage = widget.userLanguage;
  }

  @override
  Widget build(BuildContext context) {
    languages = [
      {
        'id': 'pl',
        'name': context.tr('__LANGUAGES__.PL'),
      },
      {
        'id': 'en',
        'name': context.tr('__LANGUAGES__.EN'),
      },
    ];
    return Container(
        margin: EdgeInsets.only(left: 8, right: 8, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr(
                  '__COMPONENTS__.USER_PROFILE.GENERAL_MODULE_CONFIGURATION'),
            ),
            Container(
              margin: EdgeInsets.only(top: 12),
              child: Form(
                  key: _generalFormKey,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        decoration: InputDecoration(
                          labelText: context.tr(
                              '__COMPONENTS__.USER_PROFILE.DEFAULT_LANGUAGE'),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(
                                color: Color.fromARGB(255, 215, 215, 215)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(
                                color: Color.fromARGB(255, 165, 165, 165),
                                width: 2),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: Colors.red, width: 2),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: Colors.red, width: 2),
                          ),
                        ),
                        value: selectedLanguage,
                        items: languages
                            .map((language) => DropdownMenuItem(
                                  value: language['id'],
                                  child: Text(language['name']!),
                                ))
                            .toList(),
                        onChanged: (String? value) {
                          setState(() {
                            selectedLanguage = value!;
                          });
                        },
                      ),
                      SizedBox(height: 8),
                      FormField<bool>(
                        builder: (state) {
                          return Row(
                            children: <Widget>[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(context.tr(
                                      '__COMPONENTS__.USER_PROFILE.DARK_MODE_ENABLED')),
                                  Checkbox(
                                      value: darkModeEnabled,
                                      onChanged: (value) {
                                        setState(() {
                                          darkModeEnabled = value!;
                                          state.didChange(value);
                                        });
                                      }),
                                ],
                              ),
                              Text(
                                state.errorText ?? '',
                              )
                            ],
                          );
                        },
                      ),
                    ],
                  )),
            ),
            ElevatedButton(
              onPressed: () {
                UserProfileRepository(context).saveGeneralForm(
                    context, selectedLanguage, darkModeEnabled);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, foregroundColor: Colors.white),
              child: Text(context.tr('__COMPONENTS__.USER_PROFILE.SAVE')),
            ),
          ],
        ));
  }
}
