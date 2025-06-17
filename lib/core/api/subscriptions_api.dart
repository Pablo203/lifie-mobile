import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';

class SubscriptionsApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getSubscriptionsTableDataRequest() async {
    final url = Uri.parse(URLS.subscriptions.basic);
    return _client.get(url);
  }

  Future<Response> getSubscriptionsRequest() async {
    final url = Uri.parse(URLS.subscriptions.userSubscriptions);
    return _client.get(url);
  }

  Future<Response> cancelSubscriptionRequest(String subscriptionID) async {
    final url = Uri.parse(URLS.subscriptions.cancelSubscription);
    final body = {'subscription_id': subscriptionID};
    return _client.post(url, body: body);
  }

  Future<Response> getNonExpiredSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url =
        Uri.parse(URLS.subscriptions.userSubscription + subscriptionType);
    return _client.get(url);
  }

  Future<Response> getUsedTrialSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url =
        Uri.parse(URLS.subscriptions.userSubscriptionTrial + subscriptionType);
    return _client.get(url);
  }

  Future<Response> startTrialSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url = Uri.parse(URLS.subscriptions.basic);
    final body = {'subscription_type': subscriptionType};
    return _client.post(url, body: body);
  }

  Future<Response> createCheckoutSessionRequest(String subscriptionType) async {
    final url = Uri.parse(URLS.subscriptions.checkoutSession);
    final body = {'subscription_type': subscriptionType, 'platform': 'mobile'};
    return _client.post(url, body: body);
  }

  Future<void> redirectToCheckout(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    // if (await canLaunchUrl(Uri.parse(url))) {
    //   await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    // } else {
    //   throw 'Could not launch $url';
    // }
  }

  Future<Response> cancelAllUserSubscriptionsRequest() async {
    final url = Uri.parse(URLS.subscriptions.cancelAllUserSubscriptions);
    return _client.post(url, body: {});
  }

  Future<Response> usePremiumCode(String premiumCode) async {
    final url = Uri.parse(URLS.subscriptions.premiumCodeUse);
    return _client.post(url, body: {'code': premiumCode});
  }

  void dispose() {
    _client.dispose();
  }
}
