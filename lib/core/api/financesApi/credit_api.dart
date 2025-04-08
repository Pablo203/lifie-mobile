import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class CreditApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getCreditsRequest() async {
    final url = Uri.parse(URLS.finances.credits.basic);
    return _client.get(url);
  }
}
