import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';

class DeleteAccountTab extends StatefulWidget {
  const DeleteAccountTab({super.key});

  @override
  State<DeleteAccountTab> createState() => _DeleteAccountTabState();
}

class _DeleteAccountTabState extends State<DeleteAccountTab> {
  final _accountDeleteFormKey = GlobalKey<FormState>();
  final _usernameControler = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('__COMPONENTS__.USER_PROFILE.DELETE_ACCOUNT'),
          ),
          Container(
            margin: EdgeInsets.only(bottom: 12, top: 12),
            child: Form(
                key: _accountDeleteFormKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _usernameControler,
                      decoration: InputDecoration(
                        labelText:
                            context.tr('__COMPONENTS__.USER_PROFILE.USERNAME'),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 215, 215, 215)),
                        ),
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide(
                              color: Color.fromARGB(255, 165, 165, 165),
                              width: 2),
                        ),
                        errorBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                        focusedErrorBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide(color: Colors.red, width: 2),
                        ),
                      ),
                    ),
                  ],
                )),
          ),
          ElevatedButton(
            onPressed: () {
              UserProfileRepository(context)
                  .deleteUser(context, _usernameControler.text);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: Text(context.tr('__COMPONENTS__.USER_PROFILE.DELETE')),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _usernameControler.dispose();
    super.dispose();
  }
}
