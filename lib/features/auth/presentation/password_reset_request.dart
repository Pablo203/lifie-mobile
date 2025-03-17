import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/auth_repository.dart';
import 'package:lifie_mobile/shared/widgets/no_login_appbar.dart';
import 'package:lifie_mobile/core/utils/validators.dart';

class PasswordResetPage extends StatefulWidget {
  const PasswordResetPage({super.key});

  @override
  State<PasswordResetPage> createState() => _PasswordResetPageState();
}

class _PasswordResetPageState extends State<PasswordResetPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: const NoLoginAppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsetsDirectional.only(
                    start: 50, top: 5, end: 50, bottom: 35),
                child: Image.asset('assets/img/logo.png'),
              ),
              Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      emailField(),
                      restoreButton(),
                      loginRegisterButtons()
                    ],
                  ))
            ],
          ),
        ));
  }

  emailField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        controller: _emailController,
        validator: validateEmail,
        decoration: const InputDecoration(
          labelText: 'Email',
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide:
                BorderSide(color: Color.fromARGB(255, 165, 165, 165), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.red, width: 2),
          ),
        ),
      ),
    );
  }

  loginRegisterButtons() {
    return Container(
      margin: const EdgeInsets.only(top: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color.fromARGB(255, 13, 110, 253),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                textStyle: const TextStyle(color: Colors.white)),
            onPressed: () => context.go('/'),
            child: const Text(
              'Login',
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color.fromARGB(255, 13, 110, 253),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                textStyle: const TextStyle(color: Colors.white)),
            onPressed: () => context.go('/register'),
            child: const Text(
              'Register',
            ),
          ),
        ],
      ),
    );
  }

  restoreButton() {
    return TextButton(
      style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: const Color.fromARGB(255, 13, 110, 253),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          textStyle: const TextStyle(color: Colors.white)),
      onPressed: _restorePassword,
      child: const Text(
        'Reset password',
      ),
    );
  }

  void _restorePassword() {
    if (_formKey.currentState!.validate()) {
      AuthRepository().restorePassword(context, _emailController.text);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}
