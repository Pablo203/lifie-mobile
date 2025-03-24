import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class SubscriptionsApi {
  Future<Response> getSubscriptionsTableDataRequest() async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.BASIC);
    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> getSubscriptionsRequest() async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.USER_SUBSCRIPTIONS);
    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> cancelSubscriptionRequest(String subscriptionID) async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.CANCEL_SUBSCRIPTION);
    final jwt = await getJWT();
    final body = jsonEncode({'subscription_id': subscriptionID});
    print(body);

    return http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
  }

  Future<Response> getNonExpiredSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url =
        Uri.parse(URLS.SUBSCRIPTIONS.USER_SUBSCRIPTION + subscriptionType);

    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> getUsedTrialSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url = Uri.parse(
        URLS.SUBSCRIPTIONS.USER_SUBSCRIPTION_TRIAL + subscriptionType);

    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> startTrialSubscriptionForUserByTypeRequest(
      String subscriptionType) async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.BASIC);
    final jwt = await getJWT();
    final body = jsonEncode({'subscription_type': subscriptionType});

    return http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
  }

  Future<Response> createCheckoutSessionRequest(String subscriptionType) async {
    final url = Uri.parse(URLS.SUBSCRIPTIONS.CHECKOUT_SESSION);
    final jwt = await getJWT();
    final body = jsonEncode(
        {'subscription_type': subscriptionType, 'platform': 'mobile'});

    return http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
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
    final jwt = await getJWT();
    final body = jsonEncode({});

    return http.post(url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt'
        },
        body: body);
  }
}
