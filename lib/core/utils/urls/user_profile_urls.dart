import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class UserProfile {
  UserProfile();

  final String dashboard = '$apiPart/user-profile/dashboard/finance-chart/';
  final String notifications = '$baseApiUrl/user-profile/notifications/';

  final UserPrefrences userPrefrences = UserPrefrences();
}

class UserPrefrences {
  UserPrefrences();

  final String basic = '$baseApiUrl/user-profile/user-preferences/';
  final String notifications = '$apiPart/user-profile/notifications/';
  final String updateProfilePic =
      '$baseApiUrl/user-profile/user-preferences/update-profile-pic/';
}
