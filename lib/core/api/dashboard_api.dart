import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class DashboardApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getAccountsStateRequest() async {
    final url = Uri.parse(URLS.finances.accounts.getTotalState);

    return _client.get(url);
  }

  Future<Response> getTotalIncomesForMonthRequest() async {
    final url = Uri.parse(URLS.finances.incomes.getTotalFromMonth);

    return _client.get(url);
  }

  Future<Response> getTotalExpensesForMonthRequest() async {
    final url = Uri.parse(URLS.finances.expenses.getTotalFromMonth);

    return _client.get(url);
  }

  Future<Response> getDashboardChartDataRequest() async {
    final queryParameters = {'lang': 'en'};
    final url =
        Uri.https(noHttpBaseApp, URLS.userProfile.dashboard, queryParameters);

    return _client.get(url);
  }
}
