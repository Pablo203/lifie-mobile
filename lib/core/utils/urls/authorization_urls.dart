import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Authorization {
  const Authorization();

  final String changePassword = '$baseApiUrl/change-password/';
  final String checkUsername = '$apiPart/check-username/';
  final String deleteAccount = '$baseApiUrl/delete-user/';
  final String passwordReset = '$baseApiUrl/password-reset/';
  final String register = '$baseApiUrl/register/';
  final String token = '$baseApiUrl/token/';
  final String tokenRefresh = '$baseApiUrl/token/refresh/';
  final String topt = '$baseApiUrl/topt/';
  final String user2FA = '$baseApiUrl/user-2fa/';
}
