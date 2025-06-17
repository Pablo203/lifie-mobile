import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Subscriptions {
  Subscriptions();

  final String basic = '$baseApiUrl/subscriptions/';
  final String checkoutSession = '$baseApiUrl/subscriptions/checkout-session/';
  final String cancelSubscription =
      '$baseApiUrl/subscriptions/cancel-subscription/';
  final String cancelAllUserSubscriptions =
      '$baseApiUrl/subscriptions/user-subscriptions/cancel-all/';
  final String premiumCodeUse = '$baseApiUrl/subscriptions/premium-code-use/';
  final String userSubscription =
      '$baseApiUrl/subscriptions/user-subscription/';
  final String userSubscriptionTrial =
      '$baseApiUrl/subscriptions/user-subscription/trial/';
  final String userSubscriptions =
      '$baseApiUrl/subscriptions/user-subscriptions/';
}
