import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:lifie_mobile/core/utils/logger.dart';
import 'package:lifie_mobile/data/services/auth_service.dart';
import 'package:lifie_mobile/features/auth/presentation/login.dart';
import 'dart:convert';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:lifie_mobile/shared/services/loading_panel_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';

class AuthRepository extends ChangeNotifier {
  BuildContext repoContext;
  late final Api _api;
  final _logger = AppLogger();

  AuthRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  final ValueNotifier<bool> otpRequired = ValueNotifier(false);

  Future<void> login(BuildContext context, String username, String password,
      String? otp) async {
    try {
      _logger.info('Attempting login for user: $username');
      LoadingService().show(context);
      final response = await _api.auth.loginRequest(username, password, otp);

      if (response.statusCode == 401) {
        LoadingService().hide();
        var data = json.decode(response.body);
        if (context.mounted) {
          String errorMessage = data['error'];
          _logger.warning('Login failed: $errorMessage');
          showSnackbar(context, errorMessage.tr(), 'error');
        }

        return;
      }

      if (response.statusCode == 200 || response.statusCode == 202) {
        var data = json.decode(response.body);

        if (data['refresh'] == null && data['message'] == 'OTP required') {
          _logger.info('OTP required for user: $username');
          otpRequired.value = true;
          notifyListeners();

          if (context.mounted) {
            if (data['method'] == 'TOPT') {
              LoadingService().hide();
              showSnackbar(context, '__COMPONENTS__.LOGIN.SHOW_TOPT_INFO'.tr(),
                  'success');
            }
            if (data['method'] == 'Email') {
              LoadingService().hide();
              showSnackbar(context, '__COMPONENTS__.LOGIN.SHOW_EMAIL_INFO'.tr(),
                  'success');
            }
          }
        } else {
          _logger.info('Login successful for user: $username');
          AuthService().storeUsername(data['username']);
          storeJWT(data['access']);
          AuthService().storeAuthTokens(data);
          LoadingService().hide();
          if (context.mounted) {
            context.go('/dashboard');
          }
        }
      }

      LoadingService().hide();
    } catch (e, stackTrace) {
      _logger.error('Login error occurred', e, stackTrace);
    }
  }

  Future<void> register(
      BuildContext context, Map<String, String> registerFormData) async {
    try {
      _logger.info(
          'Attempting registration for user: ${registerFormData['username']}');
      LoadingService().show(context);
      final usernameAvailable =
          await checkUsername(registerFormData['username']);

      if (!usernameAvailable) {
        _logger.warning('Username taken: ${registerFormData['username']}');
        LoadingService().hide();
        if (context.mounted) {
          showSnackbar(
              context,
              context.tr('__COMPONENTS__.REGISTER.USERNAME_ALREADY_EXISTS'),
              'warning');
        }
        return;
      }

      final String timeZone = await FlutterTimezone.getLocalTimezone();
      final response =
          await _api.auth.registerRequest(registerFormData, timeZone);

      if (response.statusCode == 200) {
        _logger.info(
            'Registration successful for user: ${registerFormData['username']}');

        LoadingService().hide();
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
          );
          showPopupDialog(
              context,
              Icons.check_circle_outline_outlined,
              context.tr('__COMPONENTS__.REGISTER.EMAIL_WITH_LINK_WAS_SENT'),
              Colors.green);
        }
      } else {
        LoadingService().hide();
        final errorMessage = json.decode(response.body)['error'];
        print(errorMessage);
        if (context.mounted) {
          showSnackbar(context, context.tr(errorMessage), 'warning');
        }
      }

      LoadingService().hide();
    } catch (e, stackTrace) {
      _logger.error('Registration error occurred', e, stackTrace);
    }
  }

  Future<bool> checkUsername(String? username) async {
    try {
      _logger.debug('Checking username availability: $username');
      final response = await _api.auth.checkUsernameRequest(username!);
      var data = json.decode(response.body);

      return data['is_available'];
    } catch (e, stackTrace) {
      _logger.error('Username check error occurred', e, stackTrace);
      return false;
    }
  }

  Future<void> restorePassword(BuildContext context, String email) async {
    try {
      LoadingService().show(context);
      _logger.info('Attempting password restore for email: $email');
      final String timezone = await FlutterTimezone.getLocalTimezone();

      final response = await _api.auth.restorePasswordRequest(email, timezone);

      if (response.statusCode == 200) {
        _logger.info('Password restore email sent successfully');

        LoadingService().hide();
        if (context.mounted) {
          showPopupDialog(
              context,
              Icons.check_circle_outline_outlined,
              context.tr(
                  '__RESPONSES__.SUCCESS.AUTHORIZATION.PASSWORD_RESET_EMAIL_SENT'),
              Colors.green);
        }
      }

      LoadingService().hide();
    } catch (e, stackTrace) {
      _logger.error('Password restore error occurred', e, stackTrace);
    }
  }

  Future<bool> logout(BuildContext context) async {
    try {
      _logger.info('Attempting logout');
      var sharedPreferences = await SharedPreferences.getInstance();
      if (context.mounted) {
        context.go('/');
      }
      return await sharedPreferences.clear();
    } catch (e, stackTrace) {
      _logger.error('Logout error occurred', e, stackTrace);
      return false;
    }
  }

  Future<bool> isAccessTokenExpired() async {
    final accessTokenExpiration =
        await AuthService().getAccessTokenExpiration();
    if (accessTokenExpiration == null) return true;

    final expirationDate = DateTime.parse(accessTokenExpiration);
    return DateTime.now().isAfter(expirationDate);
  }

  Future<bool> isRefreshTokenExpired() async {
    final refreshTokenExpiration =
        await AuthService().getRefreshTokenExpiration();
    if (refreshTokenExpiration == null) return true;

    final expirationDate = DateTime.parse(refreshTokenExpiration);
    return DateTime.now().isAfter(expirationDate);
  }

  Future<void> refreshToken() async {
    final refreshToken = await AuthService().getRefreshToken();
    if (refreshToken == null) {
      return;
    }

    if (!await isRefreshTokenExpired()) {
      final response = await _api.auth.refreshAccessTokenRequest(refreshToken);
      final data = json.decode(response.body);
      await AuthService().setPrefrencesItem('access', data['access']);
    }
  }

  static Future<bool> staticRefreshToken() async {
    final refreshToken = await AuthService().getRefreshToken();
    if (refreshToken == null) {
      return false;
    }

    bool refreshTokenExpired = false;

    final refreshTokenExpiration =
        await AuthService().getRefreshTokenExpiration();

    if (refreshTokenExpiration == null) {
      refreshTokenExpired = true;
    } else {
      final expirationDate = DateTime.parse(refreshTokenExpiration);
      refreshTokenExpired = DateTime.now().isAfter(expirationDate);
    }

    if (!refreshTokenExpired) {
      final response =
          await Api.staticAuth.refreshAccessTokenRequest(refreshToken);

      final data = json.decode(response.body);
      await AuthService().setPrefrencesItem('access', data['access']);
      return true;
    }
    return false;
  }
}
