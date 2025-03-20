import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Subscriptions {
  const Subscriptions();

  final String BASIC = '$baseApiUrl/subscriptions/';
  final String CHECKOUT_SESSION = '$baseApiUrl/subscriptions/checkout-session/';
  final String CANCEL_SUBSCRIPTION =
      '$baseApiUrl/subscriptions/cancel-subscription/';
  final String CANCEL_ALL_USER_SUBSCRIPTIONS =
      '$baseApiUrl/subscriptions/user-subscriptions/cancel-all/';
  final String USER_SUBSCRIPTION =
      '$baseApiUrl/subscriptions/user-subscription/';
  final String USER_SUBSCRIPTION_TRIAL =
      '$baseApiUrl/subscriptions/user-subscription/trial/';
  final String USER_SUBSCRIPTIONS =
      '$baseApiUrl/subscriptions/user-subscriptions/';
}
