import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class DetailsApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getFinanceAccountDetails(String accountID) async {
    final url = Uri.parse(URLS.details.account + accountID);
    return _client.get(url);
  }

  Future<Response> getBudgetDetailsRequest(String budgetID) async {
    final url = Uri.parse(URLS.finances.budgets + budgetID);
    return _client.get(url);
  }

  Future<Response> getCategoryDetailsRequest(String categoryID) async {
    final url = Uri.parse(URLS.details.category + categoryID);
    return _client.get(url);
  }

  Future<Response> getCreditsDetailsRequest(String creditID) async {
    final url = Uri.parse(URLS.details.credit + creditID);
    return _client.get(url);
  }
}
