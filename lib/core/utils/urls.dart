import 'package:lifie_mobile/core/utils/urls/authorization_urls.dart';
import 'package:lifie_mobile/core/utils/urls/authorization_dropdowns.dart';
import 'package:lifie_mobile/core/utils/urls/finances_dropdowns.dart';
import 'package:lifie_mobile/core/utils/urls/finances_urls.dart';
import 'package:lifie_mobile/core/utils/urls/subscriptions_urls.dart';
import 'package:lifie_mobile/core/utils/urls/user_profile_urls.dart';

class URLS {
  static const authorization = Authorization();
  static const finances = Finances();
  static const subscriptions = Subscriptions();
  static const userProfile = UserProfile();
}

class DROPDOWNS {
  static const authorization = AuthorizationDropdown();
  static const finances = FinancesDropdowns();
}
