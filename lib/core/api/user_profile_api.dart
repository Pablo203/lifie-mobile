import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class UserProfileApi {
  Future<Response> getUserPreferencesRequest() async {
    final url = Uri.parse(URLS.USER_PROFILE.USER_PREFRENCES.BASIC);
    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> updateUserPrefrencesRequest(
      String language, bool darkModeEnabled) async {
    final url = Uri.parse(URLS.USER_PROFILE.USER_PREFRENCES.BASIC);
    final jwt = await getJWT();

    final body =
        jsonEncode({'language': language, 'darkThemeEnabled': darkModeEnabled});

    return http.put(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
  }

  Future<Response> changePasswordRequest(String currentPassword,
      String newPassword, String newPasswordRepeat) async {
    final url = Uri.parse(URLS.AUTHORIZATION.CHANGE_PASSWORD);
    final jwt = await getJWT();
    final body = jsonEncode({
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'newPasswordRepeat': newPasswordRepeat
    });

    return http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
  }

  Future<Response> deleteUserRequest(String username) async {
    final url = Uri.parse(URLS.AUTHORIZATION.DELETE_ACCOUNT);
    final jwt = await getJWT();
    final body = jsonEncode({'username': username});

    return http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
  }

  Future<Response> getNotificationsRequest() async {
    final url = Uri.parse(URLS.USER_PROFILE.USER_PREFRENCES.NOTIFICATIONS);
    final jwt = await getJWT();
    return http.get(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $jwt'
    });
  }

  Future<Response> get2FAOptionsRequest() async {
    final url = Uri.parse(DROPDOWNS.AUTHORIZATION.USER_2FA);
    final jwt = await getJWT();

    return http.get(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $jwt'
    });
  }

  Future<Response> getUser2FARequest() async {
    final url = Uri.parse(URLS.AUTHORIZATION.USER_2FA);
    final jwt = await getJWT();

    return http.get(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $jwt'
    });
  }

  Future<Response> updateUser2FARequest(
      String method2FA, bool enabled2FA) async {
    final url = Uri.parse(URLS.AUTHORIZATION.USER_2FA);
    final jwt = await getJWT();

    final body =
        jsonEncode({'is2faEnabled': enabled2FA, 'option2fa': method2FA});

    return http.put(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
  }

  Future<Response> getTotpQrCode() async {
    final url = Uri.parse(URLS.AUTHORIZATION.TOPT);
    final jwt = await getJWT();

    return http.get(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $jwt'
    });
  }
}
