import 'package:shared_preferences/shared_preferences.dart';

Future<void> storeJWT(String token) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('access', token);
}

Future<String?> getJWT() async {
  var sharedPreferences = await SharedPreferences.getInstance();
  SharedPreferences prefs = sharedPreferences;
  return prefs.getString('access');
}
