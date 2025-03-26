import 'package:lifie_mobile/core/utils/urls/authorization_urls.dart';
import 'package:lifie_mobile/core/utils/urls/authorization_dropdowns.dart';
import 'package:lifie_mobile/core/utils/urls/finances_dropdowns.dart';
import 'package:lifie_mobile/core/utils/urls/finances_urls.dart';
import 'package:lifie_mobile/core/utils/urls/subscriptions_urls.dart';
import 'package:lifie_mobile/core/utils/urls/user_profile_urls.dart';

class URLS {
  static const AUTHORIZATION = Authorization();
  static const FINANCES = Finances();
  static const SUBSCRIPTIONS = Subscriptions();
  static const USER_PROFILE = UserProfile();
}

class DROPDOWNS {
  static const AUTHORIZATION = AuthorizationDropdown();
  static const FINANCES = FinancesDropdowns();
}
