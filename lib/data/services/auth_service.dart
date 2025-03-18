import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  Future<bool> getIsLogged() async {
    final jwt = await getJWT();
    return jwt != null;
  }

  Future<void> storeUsername(String username) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
  }

  Future<String?> getUsername() async {
    var sharedPreferences = await SharedPreferences.getInstance();
    SharedPreferences prefs = sharedPreferences;
    return prefs.getString('username');
  }
}
