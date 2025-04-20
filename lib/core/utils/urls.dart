import 'package:lifie_mobile/core/utils/urls/authorization_urls.dart';
import 'package:lifie_mobile/core/utils/urls/details_urls.dart';
import 'package:lifie_mobile/core/utils/urls/authorization_dropdowns.dart';
import 'package:lifie_mobile/core/utils/urls/finances_dropdowns.dart';
import 'package:lifie_mobile/core/utils/urls/finances_urls.dart';
import 'package:lifie_mobile/core/utils/urls/subscriptions_urls.dart';
import 'package:lifie_mobile/core/utils/urls/user_profile_urls.dart';

class URLS {
  static final authorization = Authorization();
  static final details = Details();
  static final finances = Finances();
  static final subscriptions = Subscriptions();
  static final userProfile = UserProfile();
}

class DROPDOWNS {
  static final authorization = AuthorizationDropdown();
  static final finances = FinancesDropdowns();
}
