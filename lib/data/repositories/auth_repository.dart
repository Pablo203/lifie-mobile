import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/auth_api.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:lifie_mobile/data/services/auth_service.dart';
import 'package:lifie_mobile/features/auth/presentation/login.dart';
import 'dart:convert';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';

class AuthRepository extends ChangeNotifier {
  final ValueNotifier<bool> otpRequired = ValueNotifier(false);
  final AuthApi _authApi = AuthApi();

  Future<void> login(BuildContext context, String username, String password,
      String? otp) async {
    try {
      final response = await _authApi.tokenRequest(username, password, otp);

      if (response.statusCode == 401) {
        var data = json.decode(response.body);
        if (context.mounted) {
          String errorMessage = data['error'];
          showSnackbar(context, errorMessage.tr(), Colors.red);
        }
        return;
      }

      if (response.statusCode == 200 || response.statusCode == 202) {
        var data = json.decode(response.body);

        if (data['refresh'] == null && data['message'] == 'OTP required') {
          otpRequired.value = true;
          notifyListeners();

          if (context.mounted) {
            if (data['method'] == 'TOPT') {
              showSnackbar(context, '__COMPONENTS__.LOGIN.SHOW_TOPT_INFO'.tr(),
                  Colors.green);
            }
            if (data['method'] == 'Email') {
              showSnackbar(context, '__COMPONENTS__.LOGIN.SHOW_EMAIL_INFO'.tr(),
                  Colors.green);
            }
          }
        } else {
          storeJWT(data['access']);
          AuthService().storeUsername(data['username']);
          if (context.mounted) {
            context.go('/dashboard');
          }
        }
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> register(
      BuildContext context, Map<String, String> registerFormData) async {
    final usernameAvailable = await checkUsername(registerFormData['username']);
    if (!usernameAvailable) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Username is taken'),
          backgroundColor: Colors.red,
        ));
      }
      return;
    }

    try {
      final String timeZone = await FlutterTimezone.getLocalTimezone();
      final response =
          await _authApi.registerRequest(registerFormData, timeZone);

      if (response.statusCode == 200) {
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
          showPopupDialog(context, Icons.check_circle_outline_outlined,
              'Email with verification link was sent to your email');
        }
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<bool> checkUsername(String? username) async {
    try {
      final response = await _authApi.checkUsernameRequest(username!);
      var data = json.decode(response.body);
      return data['is_available'];
    } catch (e) {
      print('Error: $e');
      return false;
    }
  }

  Future<void> restorePassword(BuildContext context, String email) async {
    try {
      final String timezone = await FlutterTimezone.getLocalTimezone();

      final response = await _authApi.restorePasswordRequest(email, timezone);

      if (response.statusCode == 200) {
        if (context.mounted) {
          showPopupDialog(context, Icons.check_circle_outline_outlined,
              'Email with reset link was sent to your email');
        }
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<bool> logout(BuildContext context) async {
    var sharedPreferences = await SharedPreferences.getInstance();
    SharedPreferences prefs = sharedPreferences;
    if (context.mounted) {
      context.go('/');
    }
    return prefs.clear();
  }
}
