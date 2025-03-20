import 'package:shared_preferences/shared_preferences.dart';

Future<void> storeLanguage(String language) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('lang', language);
}

Future<String?> getLanguage() async {
  var sharedPreferences = await SharedPreferences.getInstance();
  SharedPreferences prefs = sharedPreferences;
  return prefs.getString('lang');
}
