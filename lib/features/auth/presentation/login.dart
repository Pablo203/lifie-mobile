import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/auth_repository.dart';

import 'package:lifie_mobile/shared/widgets/no_login_appbar.dart';
import 'package:lifie_mobile/core/utils/validators.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final AuthRepository authRepository;

  bool _isObscured = true;
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();

  bool showOtpField = false;

  @override
  void initState() {
    super.initState();
    authRepository = AuthRepository(context);
    authRepository.otpRequired.addListener(() {
      setState(() {
        showOtpField = authRepository.otpRequired.value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: const NoLoginAppBar(),
        body: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: const EdgeInsetsDirectional.only(
                    start: 50, top: 5, end: 50, bottom: 35),
                child: Image.asset('assets/img/logo.png'),
              ),
              usernameField(),
              passwordField(),
              if (showOtpField) otpField(),
              loginButton(),
              registerRestoreButtons()
            ],
          ),
        ));
  }

  usernameField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        controller: _loginController,
        validator: validateUsername,
        decoration: InputDecoration(
          labelText: context.tr('__COMPONENTS__.LOGIN.USERNAME'),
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
        obscureText: _isObscured,
        controller: _passwordController,
        validator: validatePassword,
        decoration: InputDecoration(
            labelText: context.tr('__COMPONENTS__.LOGIN.PASSWORD'),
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
                    _isObscured = !_isObscured;
                  });
                },
                icon: Icon(
                    _isObscured ? Icons.visibility : Icons.visibility_off))),
      ),
    );
  }

  otpField() {
    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      child: showOtpField
          ? Container(
              margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
              child: TextFormField(
                controller: _otpController,
                validator: validateOtp,
                decoration: InputDecoration(
                  labelText:
                      context.tr('__COMPONENTS__.LOGIN.ONE_TIME_PASSWORD'),
                  enabledBorder: OutlineInputBorder(
                    borderSide:
                        BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                        color: Color.fromARGB(255, 165, 165, 165), width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.red, width: 2),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.red, width: 2),
                  ),
                ),
              ),
            )
          : SizedBox.shrink(),
    );
  }

  loginButton() {
    return Container(
      margin: EdgeInsets.only(left: 16, right: 16),
      child: TextButton(
        style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color.fromARGB(255, 13, 110, 253),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
            textStyle: const TextStyle(color: Colors.white)),
        onPressed: () => authRepository.login(context, _loginController.text,
            _passwordController.text, _otpController.text),
        child: Text(
          context.tr('__COMPONENTS__.LOGIN.LOGIN'),
        ),
      ),
    );
  }

  registerRestoreButtons() {
    return Container(
      margin: const EdgeInsets.only(top: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: Container(
              margin: EdgeInsets.only(left: 16, right: 8),
              child: TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color.fromARGB(255, 13, 110, 253),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    textStyle: const TextStyle(color: Colors.white)),
                onPressed: () => context.go('/register'),
                child: Text(
                  context.tr('__COMPONENTS__.LOGIN.CREATE_ACCOUNT'),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(left: 8, right: 16),
              child: TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color.fromARGB(255, 13, 110, 253),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    textStyle: const TextStyle(color: Colors.white)),
                onPressed: () => context.go('/password-reset-request'),
                child: Text(
                  context.tr('__COMPONENTS__.LOGIN.RESTORE_PASSWORD'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
