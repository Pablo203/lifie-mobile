import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

class CreditApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getCreditsRequest() async {
    final url = Uri.parse(URLS.finances.credits.basic);
    return _client.get(url);
  }

  Future<Response> getCreditsDataRequest(List<String> creditsIds) async {
    final url = URLS.finances.credits.details;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {'credits_ids': creditsIds});
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {'credits_ids': creditsIds});
    }

    return _client.get(uri);
  }

  Future<Response> getCreditPaymentsRequest(String creditID) async {
    final url = URLS.finances.credits.payments;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {'credit_id': creditID});
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {'credit_id': creditID});
    }

    return _client.get(uri);
  }

  Future<Response> markCreditsAsPaidForMonth(List<String> creditsIds) async {
    final url = Uri.parse(URLS.finances.credits.markAsPaid);
    final body = {'credits_ids': creditsIds};
    return _client.put(url, body: body);
  }
}
