import 'package:flutter/material.dart';
import 'package:lifie_mobile/pages/login.dart';
import 'package:lifie_mobile/pages/register.dart';
import 'package:lifie_mobile/widgets/no_login_appbar.dart';
import 'package:lifie_mobile/services/authorization_service.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:http/http.dart' as http;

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
            onPressed: redirectToLogin,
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
            onPressed: redirectToRegister,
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
      restorePassword(context, _emailController.text);
    }
  }

  Future<void> restorePassword(BuildContext context, String email) async {
    final url = Uri.parse('http://127.0.0.1:8000/api/password-reset/');

    try {
      final String currentTimeZone = await FlutterTimezone.getLocalTimezone();

      final body = {'email': email, 'lang': 'pl', 'timezone': currentTimeZone};

      final response = await http.post(url,
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          body: body);

      if (response.statusCode == 200) {
        if (context.mounted) {
          showManualCloseDialog(context);
        }
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  redirectToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  redirectToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterPage()),
    );
  }

  void showManualCloseDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          content: const SizedBox(
            height: 110,
            child: Column(
              children: [
                Icon(Icons.check_circle_outline_outlined,
                    color: Colors.green, size: 50),
                SizedBox(
                  height: 20,
                ),
                Text("Email with reset link was sent to your email"),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}
