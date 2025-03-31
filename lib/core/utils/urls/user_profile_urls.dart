import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class UserProfile {
  const UserProfile();

  final String dashboard = '$apiPart/user-profile/dashboard/finance-chart/';

  final UserPrefrences userPrefrences = const UserPrefrences();
}

class UserPrefrences {
  const UserPrefrences();

  final String basic = '$baseApiUrl/user-profile/user-preferences/';
  final String notifications = '$baseApiUrl/user-profile/notifications/';
}
