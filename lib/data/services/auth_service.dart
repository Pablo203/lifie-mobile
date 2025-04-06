import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  Future<bool> getIsLogged() async {
    final jwt = await getJWT();
    return jwt != null;
  }

  Future<void> storeAuthTokens(dynamic data) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('refreshToken', data['refresh']);
    await prefs.setString('accessTokenExpiration', data['access_token_expiry']);
    await prefs.setString(
        'refreshTokenExpiration', data['refresh_token_expiries']);
  }

  Future<String?> getPrefrencesItem(String itemName) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(itemName);
  }

  Future<void> setPrefrencesItem(String itemName, dynamic itemValue) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(itemName, itemValue);
  }

  Future<void> storeUsername(String username) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', username);
  }

  Future<String?> getUsername() async {
    return getPrefrencesItem('username');
  }

  Future<String?> getRefreshToken() async {
    return getPrefrencesItem('refreshToken');
  }

  Future<String?> getAccessTokenExpiration() async {
    return getPrefrencesItem('accessTokenExpiration');
  }

  Future<String?> getRefreshTokenExpiration() async {
    return getPrefrencesItem('refreshTokenExpiration');
  }
}
