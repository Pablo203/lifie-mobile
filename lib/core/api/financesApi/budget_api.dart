import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

class BudgetApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getBudgetsRequest() async {
    final url = Uri.parse(URLS.finances.budgets);
    return _client.get(url);
  }

  Future<Response> getBudgetHistoryRequest(String budgetID) async {
    final url = URLS.details.budget;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {'budget_id': budgetID});
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {'budget_id': budgetID});
    }

    return _client.get(uri);
  }

  Future<Response> getBudgetForCategoryRequest(String categoryID) async {
    final url = Uri.parse(URLS.finances.budgets + 'category/$categoryID/');
    return _client.get(url);
  }
}
