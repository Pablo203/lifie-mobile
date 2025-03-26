import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';

class UserProfileApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getUserPreferencesRequest() async {
    final url = Uri.parse(URLS.USER_PROFILE.USER_PREFRENCES.BASIC);

    return _client.get(url);
  }

  Future<Response> updateUserPrefrencesRequest(
      String language, bool darkModeEnabled) async {
    final url = Uri.parse(URLS.USER_PROFILE.USER_PREFRENCES.BASIC);

    return _client.put(url,
        body: {'language': language, 'darkThemeEnabled': darkModeEnabled});
  }

  Future<Response> changePasswordRequest(String currentPassword,
      String newPassword, String newPasswordRepeat) async {
    final url = Uri.parse(URLS.AUTHORIZATION.CHANGE_PASSWORD);

    final body = {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'newPasswordRepeat': newPasswordRepeat
    };

    return _client.post(url, body: body);
  }

  Future<Response> deleteUserRequest(String username) async {
    final url = Uri.parse(URLS.AUTHORIZATION.DELETE_ACCOUNT);
    final body = {'username': username};

    return _client.post(url, body: body);
  }

  Future<Response> getNotificationsRequest() async {
    final url = Uri.parse(URLS.USER_PROFILE.USER_PREFRENCES.NOTIFICATIONS);

    return _client.get(url);
  }

  Future<Response> get2FAOptionsRequest() async {
    final url = Uri.parse(DROPDOWNS.AUTHORIZATION.USER_2FA);

    return _client.get(url);
  }

  Future<Response> getUser2FARequest() async {
    final url = Uri.parse(URLS.AUTHORIZATION.USER_2FA);

    return _client.get(url);
  }

  Future<Response> updateUser2FARequest(
      String method2FA, bool enabled2FA) async {
    final url = Uri.parse(URLS.AUTHORIZATION.USER_2FA);
    final body = {'is2faEnabled': enabled2FA, 'option2fa': method2FA};

    return _client.put(url, body: body);
  }

  Future<Response> getTotpQrCode() async {
    final url = Uri.parse(URLS.AUTHORIZATION.TOPT);

    return _client.get(url);
  }
}
