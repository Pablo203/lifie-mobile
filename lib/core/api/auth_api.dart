import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthApi {
  Future<Response> registerRequest(
      Map<String, String> registerFormData, String timezone) {
    final url = Uri.parse(URLS.AUTHORIZATION.REGISTER);

    return http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: json.encode({
        'username': registerFormData['username'],
        'password': registerFormData['password'],
        'password2': registerFormData['password2'],
        'email': registerFormData['email'],
        'lang': 'en',
        'timezone': timezone
      }),
    );
  }

  Future<Response> tokenRequest(String username, String password, String? otp) {
    final url = Uri.parse(URLS.AUTHORIZATION.TOKEN);

    var body = {'username': username, 'password': password};

    if (otp != null) {
      body['otp'] = otp;
    }

    return http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: json.encode(body),
    );
  }

  Future<Response> checkUsernameRequest(String username) {
    final url = Uri.http('127.0.0.1:8000', URLS.AUTHORIZATION.CHECK_USERNAME,
        {'username': username});

    return http.get(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    );
  }

  Future<Response> restorePasswordRequest(String email, String timezone) {
    final url = Uri.parse(URLS.AUTHORIZATION.PASSWORD_RESET);

    final body = {'email': email, 'lang': 'pl', 'timezone': timezone};

    return http.post(url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: body);
  }
}
