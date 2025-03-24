import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';

class SecurityTab extends StatefulWidget {
  const SecurityTab({super.key});

  @override
  State<SecurityTab> createState() => _SecurityTabState();
}

class _SecurityTabState extends State<SecurityTab> {
  final _securityFormKey = GlobalKey<FormState>();
  List<Map<String, String>> security2FAMethods = [];
  String method2FA = '';
  bool enabled2FACheckboxValue = false;

  T? cast<T>(x) => x is T ? x : null;

  @override
  void initState() {
    super.initState();
    fetch2FAOptions(context);
    fetchUser2FA();
  }

  Future<void> fetch2FAOptions(BuildContext context) async {
    final List<Map<String, String>> fetchedMethods = [];
    final methods2FA = await UserProfileRepository().get2FAOptions();

    for (final method in methods2FA) {
      final optionName = cast<String>(method['name']);
      if (optionName != null) {
        fetchedMethods.add({'id': method['id'], 'name': optionName});
      }
    }

    setState(() {
      security2FAMethods = fetchedMethods;
    });
  }

  Future<void> fetchUser2FA() async {
    final user2FAResponse = await UserProfileRepository().getUser2FA();

    setState(() {
      method2FA = user2FAResponse['option_2fa'];
      enabled2FACheckboxValue = user2FAResponse['is_2fa_enabled'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: EdgeInsets.only(left: 8, right: 8, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('__COMPONENTS__.USER_PROFILE.SECURITY_SETTINGS'),
            ),
            Container(
              margin: EdgeInsets.only(top: 12),
              child: Form(
                  key: _securityFormKey,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 70,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: method2FA,
                          decoration: InputDecoration(
                            labelText: context
                                .tr('__COMPONENTS__.USER_PROFILE.2FA_METHOD'),
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 26, horizontal: 12),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: Color.fromARGB(255, 215, 215, 215)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: Color.fromARGB(255, 165, 165, 165),
                                  width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.red, width: 2),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.red, width: 2),
                            ),
                          ),
                          items: security2FAMethods
                              .map((security2FAMethod) => DropdownMenuItem(
                                    value: security2FAMethod['id'],
                                    child: Text(
                                      context.tr(security2FAMethod['name']!),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                  ))
                              .toList(),
                          onChanged: (String? value) {
                            setState(() {
                              method2FA = value!;
                            });
                          },
                        ),
                      ),
                      FormField<bool>(
                        builder: (state) {
                          return Row(
                            children: <Widget>[
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    context.tr(
                                        '__COMPONENTS__.USER_PROFILE.ENABLE_2FA'),
                                    softWrap: true,
                                  ),
                                  Checkbox(
                                      value: enabled2FACheckboxValue,
                                      onChanged: (value) {
                                        setState(() {
                                          enabled2FACheckboxValue = value!;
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
                UserProfileRepository().saveSecurityForm(
                    context, method2FA, enabled2FACheckboxValue);
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue, foregroundColor: Colors.white),
              child: Text(context.tr('__COMPONENTS__.USER_PROFILE.SAVE')),
            ),
          ],
        ));
  }
}
