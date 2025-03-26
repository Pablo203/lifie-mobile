import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';

class DashboardApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getAccountsStateRequest() async {
    final url = Uri.parse(URLS.FINANCES.ACCOUNTS.GET_TOTAL_STATE);

    return _client.get(url);
  }

  Future<Response> getTotalIncomesForMonthRequest() async {
    final url = Uri.parse(URLS.FINANCES.INCOMES.GET_TOTAL_FROM_MONTH);

    return _client.get(url);
  }

  Future<Response> getTotalExpensesForMonthRequest() async {
    final url = Uri.parse(URLS.FINANCES.EXPENSES.GET_TOTAL_FROM_MONTH);

    return _client.get(url);
  }

  Future<Response> getDashboardChartDataRequest() async {
    final queryParameters = {'lang': 'en'};
    final url = Uri.http(
        '127.0.0.1:8000', URLS.USER_PROFILE.DASHBOARD, queryParameters);

    return _client.get(url);
  }
}
