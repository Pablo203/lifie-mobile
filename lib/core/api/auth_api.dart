import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

class AuthApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> registerRequest(
      Map<String, String> registerFormData, String timezone) {
    final url = Uri.parse(URLS.authorization.register);

    return _client.post(
      url,
      body: {
        'username': registerFormData['username'],
        'password': registerFormData['password'],
        'password2': registerFormData['password2'],
        'email': registerFormData['email'],
        'lang': 'en',
        'timezone': timezone,
        'referralLink': ''
      },
      requiresAuth: false,
    );
  }

  Future<Response> loginRequest(String username, String password, String? otp) {
    final url = Uri.parse(URLS.authorization.token);

    var body = {'username': username, 'password': password};

    if (otp != null) {
      body['otp'] = otp;
    }

    return _client.post(
      url,
      body: body,
      requiresAuth: false,
    );
  }

  Future<Response> checkUsernameRequest(String username) {
    final queryParameters = {'username': username};
    Uri url = Uri();
    if (isDevMode) {
      print(noHttpBaseApp);
      print(URLS.authorization.checkUsername);
      url = Uri.http(
          noHttpBaseApp, URLS.authorization.checkUsername, queryParameters);
    } else {
      url = Uri.https(
          noHttpBaseApp, URLS.authorization.checkUsername, queryParameters);
    }
    print(url);

    return _client.get(url, requiresAuth: false);
  }

  Future<Response> restorePasswordRequest(String email, String timezone) {
    final url = Uri.parse(URLS.authorization.passwordReset);

    final body = {'email': email, 'lang': 'pl', 'timezone': timezone};

    return _client.post(
      url,
      body: body,
      requiresAuth: false,
    );
  }

  Future<Response> refreshAccessTokenRequest(String refreshToken) async {
    final url = Uri.parse(URLS.authorization.tokenRefresh);
    final body = {'refresh': refreshToken};

    return _client.post(url, body: body);
  }
}
