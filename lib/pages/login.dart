import 'package:flutter/material.dart';
import 'package:lifie_mobile/widgets/no_login_appbar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/authorization_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isObscured = true;
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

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
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(left: 15, bottom: 5),
                  child: const Text(
                    'Login',
                    textAlign: TextAlign.start,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
                child: TextField(
                  controller: _loginController,
                  decoration: const InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: Color.fromARGB(255, 165, 165, 165), width: 2),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(left: 15, bottom: 5),
                  child: const Text(
                    'Password',
                    textAlign: TextAlign.start,
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
                child: TextField(
                  obscureText: _isObscured,
                  controller: _passwordController,
                  decoration: InputDecoration(
                      enabledBorder: const OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Color.fromARGB(255, 215, 215, 215)),
                      ),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(
                            color: Color.fromARGB(255, 165, 165, 165),
                            width: 2),
                      ),
                      suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _isObscured = !_isObscured;
                            });
                          },
                          icon: Icon(_isObscured
                              ? Icons.visibility
                              : Icons.visibility_off))),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color.fromARGB(255, 13, 110, 253),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 10),
                    textStyle: const TextStyle(color: Colors.white)),
                onPressed: login,
                child: const Text(
                  'Login',
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor:
                              const Color.fromARGB(255, 13, 110, 253),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 10),
                          textStyle: const TextStyle(color: Colors.white)),
                      onPressed: login,
                      child: const Text(
                        'Register',
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor:
                              const Color.fromARGB(255, 13, 110, 253),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 10),
                          textStyle: const TextStyle(color: Colors.white)),
                      onPressed: login,
                      child: const Text(
                        'Restore password',
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ));
  }

  Future<void> login() async {
    final url = Uri.parse('http://127.0.0.1:8000/api/token/');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: json.encode({
          'username': _loginController.text,
          'password': _passwordController.text,
          'otp': null,
        }),
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        storeJWT(data['access']);
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
