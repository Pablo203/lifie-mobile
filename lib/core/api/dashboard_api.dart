import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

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

    Uri url = Uri();
    if (isDevMode) {
      url =
          Uri.http(noHttpBaseApp, URLS.userProfile.dashboard, queryParameters);
    } else {
      url =
          Uri.https(noHttpBaseApp, URLS.userProfile.dashboard, queryParameters);
    }

    return _client.get(url);
  }
}
