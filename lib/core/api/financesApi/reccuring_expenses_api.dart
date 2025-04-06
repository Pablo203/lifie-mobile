import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class ReccuringExpensesApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getReccuringExpensesRequest() async {
    final url = Uri.parse(URLS.finances.reccuringExpenses);
    return _client.get(url);
  }
}
