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
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              logo(),
              welcomeBackText(),
              loginToAccountText(),
              usernameField(),
              passwordField(),
              if (showOtpField) otpField(),
              forgotPassword(),
              loginButton(),
              createAccount()
              // registerRestoreButtons()
            ],
          ),
        ));
  }

  Widget logo() {
    return Container(
      margin: const EdgeInsetsDirectional.only(
          start: 75, top: 85, end: 75, bottom: 20),
      child: Image.asset('assets/img/logo.png'),
    );
  }

  Widget welcomeBackText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(context.tr('__COMPONENTS__.LOGIN.WELCOME_BACK'),
            style: TextStyle(fontSize: 24)),
      ],
    );
  }

  Widget loginToAccountText() {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(context.tr('__COMPONENTS__.LOGIN.LOG_INTO_ACCOUNT'),
              style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget usernameField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        controller: _loginController,
        validator: validateUsername,
        decoration: InputDecoration(
          labelText: context.tr('__COMPONENTS__.LOGIN.USERNAME'),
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

  Widget passwordField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 4),
      child: TextFormField(
        obscureText: _isObscured,
        controller: _passwordController,
        validator: validatePassword,
        decoration: InputDecoration(
            labelText: context.tr('__COMPONENTS__.LOGIN.PASSWORD'),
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
                    _isObscured = !_isObscured;
                  });
                },
                icon: Icon(
                    _isObscured ? Icons.visibility : Icons.visibility_off))),
      ),
    );
  }

  Widget otpField() {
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

  Widget loginButton() {
    return Container(
      margin: EdgeInsets.only(left: 16, right: 16, top: 4),
      child: TextButton(
        style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color.fromARGB(255, 13, 110, 253),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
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

  Widget forgotPassword() {
    return InkWell(
      onTap: () => context.go('/password-reset-request'),
      child: Container(
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.all(8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(context.tr('__COMPONENTS__.LOGIN.FORGOT_PASSWORD')),
          ],
        ),
      ),
    );
  }

  Widget createAccount() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('${context.tr('__COMPONENTS__.LOGIN.DONT_HAVE_ACCOUNT')}  '),
          InkWell(
            onTap: () => context.go('/register'),
            child: Text(
              context.tr('__COMPONENTS__.LOGIN.CREATE_ACCOUNT'),
              style: TextStyle(color: const Color.fromARGB(255, 87, 154, 255)),
            ),
          )
        ],
      ),
    );
  }

  // Widget registerRestoreButtons() {
  //   return Container(
  //     margin: const EdgeInsets.only(top: 15),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  //       children: [
  //         Expanded(
  //           child: Container(
  //             margin: EdgeInsets.only(left: 16, right: 8),
  //             child: TextButton(
  //               style: TextButton.styleFrom(
  //                   foregroundColor: Colors.white,
  //                   backgroundColor: const Color.fromARGB(255, 13, 110, 253),
  //                   shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(6),
  //                   ),
  //                   textStyle: const TextStyle(color: Colors.white)),
  //               onPressed: () => context.go('/register'),
  //               child: Text(
  //                 context.tr('__COMPONENTS__.LOGIN.CREATE_ACCOUNT'),
  //               ),
  //             ),
  //           ),
  //         ),
  //         Expanded(
  //           child: Container(
  //             margin: EdgeInsets.only(left: 8, right: 16),
  //             child: TextButton(
  //               style: TextButton.styleFrom(
  //                   foregroundColor: Colors.white,
  //                   backgroundColor: const Color.fromARGB(255, 13, 110, 253),
  //                   shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(6),
  //                   ),
  //                   textStyle: const TextStyle(color: Colors.white)),
  //               onPressed: () => context.go('/password-reset-request'),
  //               child: Text(
  //                 context.tr('__COMPONENTS__.LOGIN.RESTORE_PASSWORD'),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
