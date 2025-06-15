import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';
import 'package:lifie_mobile/core/utils/logger.dart';

class SecurityTab extends StatefulWidget {
  const SecurityTab({super.key});

  @override
  State<SecurityTab> createState() => _SecurityTabState();
}

class _SecurityTabState extends State<SecurityTab> {
  final _securityFormKey = GlobalKey<FormState>();
  final _logger = AppLogger();
  List<Map<String, String>> security2FAMethods = [];
  String? method2FA;
  bool enabled2FACheckboxValue = false;

  T? cast<T>(x) => x is T ? x : null;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      fetch2FAOptions(context),
      fetchUser2FA(),
    ]);
  }

  Future<void> fetch2FAOptions(BuildContext context) async {
    try {
      final List<Map<String, String>> fetchedMethods = [];
      final methods2FA = await UserProfileRepository(context).get2FAOptions();

      for (final method in methods2FA) {
        final optionName = cast<String>(method['name']);
        final optionId = cast<String>(method['id']);
        if (optionName != null && optionId != null) {
          fetchedMethods.add({'id': optionId, 'name': optionName});
        }
      }

      if (mounted) {
        setState(() {
          security2FAMethods = fetchedMethods;
          if (method2FA != null &&
              !fetchedMethods.any((m) => m['id'] == method2FA)) {
            method2FA = null;
          }
        });
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to fetch 2FA options', e, stackTrace);
    }
  }

  Future<void> fetchUser2FA() async {
    try {
      final user2FAResponse = await UserProfileRepository(context).getUser2FA();

      if (mounted) {
        setState(() {
          method2FA = user2FAResponse['option_2fa'];
          enabled2FACheckboxValue = user2FAResponse['is_2fa_enabled'] ?? false;
        });
      }
    } catch (e, stackTrace) {
      _logger.error('Failed to fetch user 2FA settings', e, stackTrace);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('__COMPONENTS__.USER_PROFILE.SECURITY_SETTINGS'),
            ),
            Container(
              margin: const EdgeInsets.only(top: 12),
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
                            enabledBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                              borderSide: BorderSide(
                                  color: Color.fromARGB(255, 215, 215, 215)),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                              borderSide: BorderSide(
                                  color: Color.fromARGB(255, 165, 165, 165),
                                  width: 2),
                            ),
                            errorBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                              borderSide:
                                  BorderSide(color: Colors.red, width: 2),
                            ),
                            focusedErrorBorder: const OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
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
                              method2FA = value;
                            });
                          },
                        ),
                      ),
                      SizedBox(height: 8),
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
                if (method2FA != null) {
                  UserProfileRepository(context).saveSecurityForm(
                      context, method2FA!, enabled2FACheckboxValue);
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green, foregroundColor: Colors.white),
              child: Text(context.tr('__COMPONENTS__.USER_PROFILE.SAVE')),
            ),
          ],
        ));
  }
}
