import 'package:lifie_mobile/core/api/user_profile_api.dart';
import 'dart:convert';

class UserProfileRepository {
  final UserProfileApi _userProfileApi = UserProfileApi();

  Future<dynamic> getUserPreferences() async {
    final response = await _userProfileApi.getUserPreferencesRequest();

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'][0];
    }
    return null;
  }
}
