import 'package:easy_localization/easy_localization.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/data/repositories/auth_repository.dart';
import 'package:lifie_mobile/data/services/auth_service.dart';
import 'package:lifie_mobile/features/user_profile/tabs/qr_modal.dart';
import 'package:lifie_mobile/shared/theme/theme_mode_notifier.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';

class UserProfileRepository {
  BuildContext repoContext;
  late final Api _api;

  UserProfileRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<dynamic> getUserPreferences() async {
    final response = await _api.userProfile.getUserPreferencesRequest();

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'][0];
    }
    return null;
  }

  Future<dynamic> getUser2FA() async {
    final response = await _api.userProfile.getUser2FARequest();

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'][0];
    }
    return null;
  }

  Future<bool> updateUserPrefrences(
      String language, bool darkModeEnabled) async {
    final response = await _api.userProfile
        .updateUserPrefrencesRequest(language, darkModeEnabled);

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> changePassword(String currentPassword, String newPassword,
      String newPasswordRepeat) async {
    final response = await _api.userProfile
        .changePasswordRequest(currentPassword, newPassword, newPasswordRepeat);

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
    final updated = await UserProfileRepository(repoContext)
        .updateUserPrefrences(language, darkModeEnabled);
    if (updated && insideContext.mounted) {
      showPopupDialog(
          insideContext,
          Icons.check_circle_outline_outlined,
          insideContext.tr(
              '__COMPONENTS__.USER_PROFILE.PREFRENCES_UPDATED_SUCCESSFULLY'),
          Colors.green);
    }
  }

  saveChangePassword(BuildContext context, String password, String newPassword,
      String confirmNewPassword) async {
    final insideContext = context;

    if (password == '' || newPassword == '' || confirmNewPassword == '') {
      showSnackbar(
          insideContext,
          insideContext.tr(
              '__RESPONSES__.ERRORS.AUTHORIZATION.PASSWORDS_CANNOT_BE_EMPTY'),
          'error');
      return;
    }

    final updated = await UserProfileRepository(repoContext)
        .changePassword(password, newPassword, confirmNewPassword);
    if (updated && insideContext.mounted) {
      showPopupDialog(
          insideContext,
          Icons.check_circle_outline_outlined,
          insideContext
              .tr('__RESPONSES__.SUCCESS.PASSWORD_CHANGED_SUCCESSFULLY'),
          Colors.green);
      return;
    }
    if (!updated && insideContext.mounted) {
      showSnackbar(
          insideContext,
          insideContext
              .tr('__ERRORS__.ERRORS.AUTHORIZATION.PASSWORDS_DOESNT_MATCH'),
          'error');
    }
  }

  deleteUser(BuildContext context, String username) async {
    final insideContext = context;

    if (username == '') {
      showSnackbar(
          context, '__ACTION_TEXT__.FILL_FIELD.USERNAME'.tr(), 'warning');
      return;
    }
    final storedUsername = await AuthService().getUsername();

    if (username != storedUsername) {
      if (insideContext.mounted) {
        showSnackbar(insideContext,
            '__ACTION_TEXT__.USER_PROFILE.USERNAME_DONT_MATCH'.tr(), 'warning');
      }

      return;
    }
    if (insideContext.mounted) {
      bool confirmDeletion = await showConfirmationDialog(
          context: insideContext,
          title: '__ACTION_TEXT__.USER_PROFILE.DELETE_ACCOUNT'.tr(),
          message: '__ACTION_TEXT__.USER_PROFILE.DELETE_ACCOUNT_MSG'.tr(),
          cancelButton: '__ACTION_TEXT__.USER_PROFILE.CANCEL'.tr(),
          confirmButton:
              '__ACTION_TEXT__.USER_PROFILE.DELETE_ACCOUNT_BTN'.tr());
      if (!confirmDeletion) {
        return;
      }
    }

    final cancelSubscriptions =
        await _api.subscription.cancelAllUserSubscriptionsRequest();
    if (cancelSubscriptions.statusCode != 200) {
      return;
    }

    final deleteUserResponse =
        await _api.userProfile.deleteUserRequest(username);
    if (deleteUserResponse.statusCode == 200) {
      if (insideContext.mounted) {
        AuthRepository(repoContext).logout(insideContext);
      }
    }
  }

  saveSecurityForm(
      BuildContext context, String method2FA, bool enabled2FA) async {
    final insideContext = context;

    final response =
        await _api.userProfile.updateUser2FARequest(method2FA, enabled2FA);

    if (response.statusCode != 200) {
      return;
    }

    var data = json.decode(response.body);

    if (!enabled2FA && insideContext.mounted) {
      showPopupDialog(
          insideContext,
          Icons.check_circle_outline_outlined,
          insideContext.tr(
              '__COMPONENTS__.USER_PROFILE.PREFRENCES_UPDATED_SUCCESSFULLY'),
          Colors.green);
      return;
    }

    if (data['user_2fa_type'] == '__COMPONENTS__.USER_PROFILE.TOPT_METHOD') {
      final qrCodeResponse = await _api.userProfile.getTotpQrCode();

      var qrData = json.decode(qrCodeResponse.body);

      if (insideContext.mounted) {
        showTwoFactorModal(insideContext, qrData['qr_code_data']);
      }
    } else {
      if (insideContext.mounted) {
        showPopupDialog(
            insideContext,
            Icons.check_circle_outline_outlined,
            insideContext.tr(
                '__COMPONENTS__.USER_PROFILE.PREFRENCES_UPDATED_SUCCESSFULLY'),
            Colors.green);
      }
    }
  }

  getNotifications() async {
    final response = await _api.userProfile.getNotificationsRequest(false);
    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'];
    }
    return [];
  }

  get2FAOptions() async {
    final response = await _api.userProfile.get2FAOptionsRequest();

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'];
    }
    return [];
  }

  static Future<String> fetchProfilePicPath() async {
    final response = await Api.staticUserProfile.getUserPreferencesRequest();
    dynamic userPreferences;

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      userPreferences = data['data'][0];
    } else {
      userPreferences = null;
    }

    if (userPreferences != null) {
      return userPreferences['profile_image_path'];
    }
    return '';
  }

  updateUserProfilePic(String imagePath) async {
    await _api.userProfile.updateUserProfilePicRequest(imagePath);
  }
}
