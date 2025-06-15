import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/services/register_service.dart';
import 'package:lifie_mobile/shared/widgets/no_login_appbar.dart';
import 'package:lifie_mobile/data/repositories/auth_repository.dart';
import 'package:lifie_mobile/core/utils/validators.dart';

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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                logo(),
                welcomeText(),
                createYourAccountText(),
                Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        usernameField(),
                        emailField(),
                        passwordField(),
                        passwordConfirmField(),
                        registerButton(),
                      ],
                    )),
                alreadyHaveAccount()
              ],
            ),
          ),
        ));
  }

  Widget logo() {
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 75, end: 75, bottom: 20),
      child: Image.asset('assets/img/logo.png'),
    );
  }

  Widget welcomeText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(context.tr('__COMPONENTS__.REGISTER.WELCOME'),
            style: TextStyle(fontSize: 24)),
      ],
    );
  }

  Widget createYourAccountText() {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(context.tr('__COMPONENTS__.REGISTER.CREATE_AN_ACCOUNT'),
              style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  usernameField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        controller: _usernameController,
        validator: validateUsername(context),
        decoration: InputDecoration(
          labelText: context.tr('__COMPONENTS__.REGISTER.USERNAME'),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide:
                BorderSide(color: Color.fromARGB(255, 165, 165, 165), width: 2),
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
      ),
    );
  }

  emailField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        controller: _emailController,
        validator: validateEmail(context),
        decoration: InputDecoration(
          labelText: context.tr('__COMPONENTS__.REGISTER.EMAIL'),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide:
                BorderSide(color: Color.fromARGB(255, 165, 165, 165), width: 2),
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
      ),
    );
  }

  passwordField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        obscureText: _isPasswordObscured,
        controller: _passwordController,
        validator: validatePassword(context),
        decoration: InputDecoration(
            labelText: context.tr('__COMPONENTS__.REGISTER.PASSWORD'),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(
                  color: Color.fromARGB(255, 165, 165, 165), width: 2),
            ),
            errorBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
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
        validator: validatePassword(context),
        decoration: InputDecoration(
            labelText: context.tr('__COMPONENTS__.REGISTER.PASSWORD_CONFIRM'),
            enabledBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(
                  color: Color.fromARGB(255, 165, 165, 165), width: 2),
            ),
            errorBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            focusedErrorBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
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
    return Container(
      margin: EdgeInsets.only(left: 16, right: 16, top: 8),
      child: TextButton(
        style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color.fromARGB(255, 13, 110, 253),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
            textStyle: const TextStyle(color: Colors.white)),
        onPressed: _register,
        child: Text(
          context.tr('__COMPONENTS__.LOGIN.CREATE_ACCOUNT'),
        ),
      ),
    );
  }

  Widget alreadyHaveAccount() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
              '${context.tr('__COMPONENTS__.REGISTER.ALREADY_HAVE_AN_ACCOUNT')}  '),
          InkWell(
            onTap: () => context.go('/'),
            child: Text(
              context.tr('__COMPONENTS__.REGISTER.LOGIN'),
              style: TextStyle(color: const Color.fromARGB(255, 87, 154, 255)),
            ),
          )
        ],
      ),
    );
  }

  void _register() {
    bool isDataValid = RegisterService(context).validateRegisterData(
        _usernameController.text,
        _emailController.text,
        _passwordController.text,
        _passwordConfirmController.text);

    if (!isDataValid) {
      return;
    }

    final registerForm = {
      'username': _usernameController.text,
      'password': _passwordController.text,
      'password2': _passwordConfirmController.text,
      'email': _emailController.text,
    };
    AuthRepository(context).register(context, registerForm);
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
