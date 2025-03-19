import 'package:lifie_mobile/core/api/user_profile_api.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/shared/theme/theme_mode_notifier.dart';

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

  Future<bool> updateUserPrefrences(
      String language, bool darkModeEnabled) async {
    final response = await _userProfileApi.updateUserPrefrencesRequest(
        language, darkModeEnabled);

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> changePassword(String currentPassword, String newPassword,
      String newPasswordRepeat) async {
    final response = await _userProfileApi.changePasswordRequest(
        currentPassword, newPassword, newPasswordRepeat);

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  saveGeneralForm(
      BuildContext context, String language, bool darkModeEnabled) async {
    if (darkModeEnabled) {
      themeModeNotifier.setTheme(ThemeMode.dark);
    } else {
      themeModeNotifier.setTheme(ThemeMode.light);
    }
    final insideContext = context;
    final updated = await UserProfileRepository()
        .updateUserPrefrences(language, darkModeEnabled);
    if (updated && insideContext.mounted) {
      showPopupDialog(insideContext, Icons.check_circle_outline_outlined,
          'Prefrences updated');
    }
  }

  saveChangePassword(BuildContext context, String password, String newPassword,
      String confirmNewPassword) async {
    final insideContext = context;

    if (password == '' || newPassword == '' || confirmNewPassword == '') {
      showSnackbar(insideContext, 'Passwords cannot be empty', Colors.red);
      return;
    }

    final updated = await UserProfileRepository()
        .changePassword(password, newPassword, confirmNewPassword);
    if (updated && insideContext.mounted) {
      showPopupDialog(insideContext, Icons.check_circle_outline_outlined,
          'Password changed');
      return;
    }
    if (!updated && insideContext.mounted) {
      showSnackbar(insideContext, 'Passwords are not the same', Colors.red);
    }
  }
}
