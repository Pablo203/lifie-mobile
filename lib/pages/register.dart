import 'package:flutter/material.dart';
import 'package:lifie_mobile/pages/login.dart';
import 'package:lifie_mobile/pages/password_reset_request.dart';
import 'package:lifie_mobile/widgets/no_login_appbar.dart';
import 'package:lifie_mobile/services/register_service.dart';
import 'package:lifie_mobile/services/authorization_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool _isPasswordObscured = true;
  bool _isPasswordConfirmObscured = true;

  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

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
                      usernameField(),
                      emailField(),
                      passwordField(),
                      passwordConfirmField(),
                      registerButton(),
                      loginRestoreButtons(),
                    ],
                  )),
            ],
          ),
        ));
  }

  usernameField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        controller: _usernameController,
        validator: validateUsername,
        decoration: const InputDecoration(
          labelText: 'Username',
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

  passwordField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        obscureText: _isPasswordObscured,
        controller: _passwordController,
        validator: validatePassword,
        decoration: InputDecoration(
            labelText: 'Password',
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(
                  color: Color.fromARGB(255, 165, 165, 165), width: 2),
            ),
            errorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _isPasswordObscured = !_isPasswordObscured;
                  });
                },
                icon: Icon(_isPasswordObscured
                    ? Icons.visibility
                    : Icons.visibility_off))),
      ),
    );
  }

  passwordConfirmField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        obscureText: _isPasswordConfirmObscured,
        controller: _passwordConfirmController,
        validator: validatePassword,
        decoration: InputDecoration(
            labelText: 'Confirm password',
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(
                  color: Color.fromARGB(255, 165, 165, 165), width: 2),
            ),
            errorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _isPasswordConfirmObscured = !_isPasswordConfirmObscured;
                  });
                },
                icon: Icon(_isPasswordConfirmObscured
                    ? Icons.visibility
                    : Icons.visibility_off))),
      ),
    );
  }

  registerButton() {
    return TextButton(
      style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: const Color.fromARGB(255, 13, 110, 253),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          textStyle: const TextStyle(color: Colors.white)),
      onPressed: _register,
      child: const Text(
        'Register',
      ),
    );
  }

  loginRestoreButtons() {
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
            onPressed: redirectToRestorePassword,
            child: const Text(
              'Restore password',
            ),
          ),
        ],
      ),
    );
  }

  redirectToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  redirectToRestorePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PasswordResetPage()),
    );
  }

  void _register() {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text == _passwordConfirmController.text) {
        final registerForm = {
          'username': _usernameController.text,
          'password': _passwordController.text,
          'password2': _passwordConfirmController.text,
          'email': _emailController.text,
        };
        register(context, registerForm);
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Passwords doesn\'t match!'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }
}
