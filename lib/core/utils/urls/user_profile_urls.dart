import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class UserProfile {
  const UserProfile();

  final String DASHBOARD = '$apiPart/user-profile/dashboard/finance-chart/';

  final UserPrefrences USER_PREFRENCES = const UserPrefrences();
}

class UserPrefrences {
  const UserPrefrences();

  final String BASIC = '$baseApiUrl/user-profile/user-preferences/';
  final String NOTIFICATIONS = '$baseApiUrl/user-profile/notifications/';
}
