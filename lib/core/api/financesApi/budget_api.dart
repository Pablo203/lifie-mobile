import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class BudgetApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getBudgetsRequest() async {
    final url = Uri.parse(URLS.finances.budgets);
    return _client.get(url);
  }
}
