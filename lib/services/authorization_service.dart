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

String? validateUsername(String? value) {
  if (value == null || value.isEmpty) {
    return 'Username is required';
  }
  final usernameRegex = RegExp(r'^[a-zA-Z0-9_@+.\-]{1,150}$');
  if (!usernameRegex.hasMatch(value)) {
    return 'Username not in allowed format';
  }
  return null;
}

String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'Email is required';
  }
  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  if (!emailRegex.hasMatch(value)) {
    return 'Email not in allowed format';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Password is required';
  }
  if (value.length < 8) {
    return 'Password is too short';
  }
  if (value.length > 128) {
    return 'Password is too long';
  }
  final passwordRegex =
      RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*\W)[A-Za-z\d\W]{8,128}$');
  if (!passwordRegex.hasMatch(value)) {
    return 'Password in wrong format';
  }
  return null;
}
