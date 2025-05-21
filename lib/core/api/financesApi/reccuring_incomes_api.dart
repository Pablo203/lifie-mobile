import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class ReccuringIncomesApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getReccuringIncomesRequest() async {
    final url = Uri.parse(URLS.finances.reccuringIncomes);
    return _client.get(url);
  }
}
