import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/features/auth/models/register_models.dart';

class RegisterService {
  BuildContext repoContext;

  RegisterService(this.repoContext);

  bool _checkForSql(RegisterFormData formValues) {
    final forbiddenPatterns =
        RegExp(r'(SELECT|INSERT|DELETE|UPDATE|DROP|--|;|--)');

    if (forbiddenPatterns.hasMatch(formValues.username)) return true;
    if (forbiddenPatterns.hasMatch(formValues.password)) return true;
    if (forbiddenPatterns.hasMatch(formValues.password2)) return true;
    if (forbiddenPatterns.hasMatch(formValues.email)) return true;
    return false;
  }

  bool _validateUsername(String username) {
    return RegExp(r'^[a-zA-Z0-9_@+.\-]{1,150}$').hasMatch(username);
  }

  bool _validateEmail(String email) {
    return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
  }

  bool _validatePassword(String password) {
    if (password.length < 8) {
      showSnackbar(repoContext,
          repoContext.tr('__ERRORS__.REGISTER.PASSWORD_TOO_SHORT'), 'error');
      return false;
    }
    if (password.length > 128) {
      showSnackbar(repoContext,
          repoContext.tr('__ERRORS__.REGISTER.PASSWORD_TOO_LONG'), 'error');
      return false;
    }
    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*\W)[A-Za-z\d\W]{8,128}$')
        .hasMatch(password)) {
      showSnackbar(
          repoContext,
          repoContext
              .tr('__ERRORS__.REGISTER.PASSWORD_NOT_MEETING_REQUIREMENTS'),
          'error');
      return false;
    }
    return true;
  }

  bool validateRegisterData(
      String username, String email, String password, String password2) {
    final RegisterFormData formData = RegisterFormData(
        username: username,
        email: email,
        password: password,
        password2: password2);

    if (_checkForSql(formData)) {
      print('_checkForSql');
      return false;
    }

    if (!_validateUsername(username)) {
      showSnackbar(repoContext,
          repoContext.tr('__ERRORS__.REGISTER.WRONG_USERNAME'), 'error');
      return false;
    }

    if (!_validateEmail(email)) {
      showSnackbar(repoContext,
          repoContext.tr('__ERRORS__.REGISTER.WRONG_EMAIL'), 'error');
      return false;
    }

    if (!_validatePassword(password)) {
      print('_validatePassword');
      return false;
    }

    if (password != password2) {
      showSnackbar(repoContext,
          repoContext.tr('__ERRORS__.REGISTER.PASSWORDS_DONT_MATCH'), 'error');
      return false;
    }

    return true;
  }
}
