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
}
