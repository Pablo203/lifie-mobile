import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';

class SubscriptionsApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getSubscriptionsTableDataRequest() async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.BASIC);
    return _client.get(url);
  }

  Future<Response> getSubscriptionsRequest() async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.USER_SUBSCRIPTIONS);
    return _client.get(url);
  }

  Future<Response> cancelSubscriptionRequest(String subscriptionID) async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.CANCEL_SUBSCRIPTION);
    final body = {'subscription_id': subscriptionID};
    return _client.post(url, body: body);
  }

  Future<Response> getNonExpiredSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url =
        Uri.parse(URLS.SUBSCRIPTIONS.USER_SUBSCRIPTION + subscriptionType);
    return _client.get(url);
  }

  Future<Response> getUsedTrialSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url = Uri.parse(
        URLS.SUBSCRIPTIONS.USER_SUBSCRIPTION_TRIAL + subscriptionType);
    return _client.get(url);
  }

  Future<Response> startTrialSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.BASIC);
    final body = {'subscription_type': subscriptionType};
    return _client.post(url, body: body);
  }

  Future<Response> createCheckoutSessionRequest(String subscriptionType) async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.CHECKOUT_SESSION);
    final body = {'subscription_type': subscriptionType, 'platform': 'mobile'};
    return _client.post(url, body: body);
  }

  Future<void> redirectToCheckout(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  Future<Response> cancelAllUserSubscriptionsRequest() async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.CANCEL_ALL_USER_SUBSCRIPTIONS);
    return _client.post(url, body: {});
  }

  void dispose() {
    _client.dispose();
  }
}
