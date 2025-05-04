import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/env.dart';

class UserProfileApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getUserPreferencesRequest() async {
    final url = Uri.parse(URLS.userProfile.userPrefrences.basic);

    return _client.get(url);
  }

  Future<Response> updateUserPrefrencesRequest(
      String language, bool darkModeEnabled) async {
    final url = Uri.parse(URLS.userProfile.userPrefrences.basic);

    return _client.put(url,
        body: {'language': language, 'darkThemeEnabled': darkModeEnabled});
  }

  Future<Response> changePasswordRequest(String currentPassword,
      String newPassword, String newPasswordRepeat) async {
    final url = Uri.parse(URLS.authorization.changePassword);

    final body = {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'newPasswordRepeat': newPasswordRepeat
    };

    return _client.post(url, body: body);
  }

  Future<Response> deleteUserRequest(String username) async {
    final url = Uri.parse(URLS.authorization.deleteAccount);
    final body = {'username': username};

    return _client.post(url, body: body);
  }

  Future<Response> getNotificationsRequest(bool getUnread) async {
    final queryParameters = {'get_unread': getUnread ? '1' : '0'};

    Uri url = Uri();
    if (isDevMode) {
      url = Uri.http(noHttpBaseApp,
          URLS.userProfile.userPrefrences.notifications, queryParameters);
    } else {
      url = Uri.https(noHttpBaseApp,
          URLS.userProfile.userPrefrences.notifications, queryParameters);
    }

    return _client.get(url);
  }

  Future<Response> setNotificationsAsReadRequest() async {
    final url = Uri.parse(URLS.userProfile.notifications);
    return _client.put(url);
  }

  Future<Response> get2FAOptionsRequest() async {
    final url = Uri.parse(DROPDOWNS.authorization.user2FA);

    return _client.get(url);
  }

  Future<Response> getUser2FARequest() async {
    final url = Uri.parse(URLS.authorization.user2FA);

    return _client.get(url);
  }

  Future<Response> updateUser2FARequest(
      String method2FA, bool enabled2FA) async {
    final url = Uri.parse(URLS.authorization.user2FA);
    final body = {'is2faEnabled': enabled2FA, 'option2fa': method2FA};

    return _client.put(url, body: body);
  }

  Future<Response> updateUserProfilePicRequest(String imagePath) async {
    final url = Uri.parse(URLS.userProfile.userPrefrences.updateProfilePic);
    final body = {'picture_path': imagePath};

    return _client.put(url, body: body);
  }

  Future<Response> getTotpQrCode() async {
    final url = Uri.parse(URLS.authorization.topt);

    return _client.get(url);
  }
}
