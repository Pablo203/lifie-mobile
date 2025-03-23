import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Authorization {
  const Authorization();

  final String REGISTER = '$baseApiUrl/register/';
  final String TOKEN = '$baseApiUrl/token/';
  final String CHECK_USERNAME = '$apiPart/check-username/';
  final String PASSWORD_RESET = '$baseApiUrl/password-reset/';
  final String CHANGE_PASSWORD = '$baseApiUrl/change-password/';
  final String DELETE_ACCOUNT = '$baseApiUrl/delete-user/';
  final String USER_2FA = '$baseApiUrl/user-2fa/';
  final String TOPT = '$baseApiUrl/topt/';
}
