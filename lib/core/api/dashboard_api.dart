import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:http/http.dart' as http;

class DashboardApi {
  Future<Response> getAccountsStateRequest() async {
    final url = Uri.parse(URLS.FINANCES.ACCOUNTS.GET_TOTAL_STATE);
    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> getTotalIncomesForMonthRequest() async {
    final url = Uri.parse(URLS.FINANCES.INCOMES.GET_TOTAL_FROM_MONTH);
    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> getTotalExpensesForMonthRequest() async {
    final url = Uri.parse(URLS.FINANCES.EXPENSES.GET_TOTAL_FROM_MONTH);
    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': 'Bearer $jwt'
      },
    );
  }

  Future<Response> getDashboardChartDataRequest() async {
    final queryParameters = {'lang': 'en'};
    final url = Uri.http(
        '127.0.0.1:8000', URLS.USER_PROFILE.DASHBOARD, queryParameters);
    final jwt = await getJWT();

    return http.get(
      url,
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Authorization': 'Bearer $jwt'
      },
    );
  }
}
