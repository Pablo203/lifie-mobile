import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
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
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                logo(),
                resetPasswordText(),
                createYourAccountText(),
                Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        emailField(),
                        restoreButton(),
                      ],
                    )),
                remindedPassword()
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

  Widget resetPasswordText() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
            context.tr('__COMPONENTS__.PASSWORD_RESET_REQUEST.FORGOT_PASSWORD'),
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
          Text(
              context.tr('__COMPONENTS__.PASSWORD_RESET_REQUEST.RESET_IT_HERE'),
              style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  emailField() {
    return Container(
      margin: const EdgeInsets.only(left: 15, right: 15, bottom: 15),
      child: TextFormField(
        controller: _emailController,
        validator: validateEmail,
        decoration: InputDecoration(
          labelText: context.tr('__COMPONENTS__.PASSWORD_RESET_REQUEST.EMAIL'),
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

  restoreButton() {
    return Container(
      margin: EdgeInsets.only(left: 16, right: 16),
      child: TextButton(
        style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: const Color.fromARGB(255, 13, 110, 253),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(color: Colors.white)),
        onPressed: _restorePassword,
        child: Text(
          context.tr('__COMPONENTS__.PASSWORD_RESET_REQUEST.EMAIL_SEND'),
        ),
      ),
    );
  }

  Widget remindedPassword() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
              '${context.tr('__COMPONENTS__.PASSWORD_RESET_REQUEST.REMINDED_PASSWORD')}  '),
          InkWell(
            onTap: () => context.go('/'),
            child: Text(
              context
                  .tr('__COMPONENTS__.PASSWORD_RESET_REQUEST.LOG_INTO_ACCOUNT'),
              style: TextStyle(color: const Color.fromARGB(255, 87, 154, 255)),
            ),
          )
        ],
      ),
    );
  }

  // loginRegisterButtons() {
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
  //               onPressed: () => context.go('/'),
  //               child: Text(
  //                 context.tr('__COMPONENTS__.LOGIN.LOGIN'),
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
  //               onPressed: () => context.go('/register'),
  //               child: Text(
  //                 context.tr('__COMPONENTS__.LOGIN.CREATE_ACCOUNT'),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  void _restorePassword() {
    if (_emailController.text == '') {
      showSnackbar(
          context, context.tr('__RESPONSES__.ERRORS.REQUIRED.EMAIL'), 'error');
      return;
    }
    AuthRepository(context).restorePassword(context, _emailController.text);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}
