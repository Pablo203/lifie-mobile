import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class DetailsApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getCreditsDetailsRequest(String creditID) async {
    final url = Uri.parse(URLS.details.credit + creditID);
    return _client.get(url);
  }
}
