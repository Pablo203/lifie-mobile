import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class SubscriptionsApi {
  Future<Response> getSubscriptions() async {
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
