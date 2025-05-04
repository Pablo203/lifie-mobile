import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

class SummaryApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getAccountsExpensesRequest(
      DateTime startDate, DateTime endDate) async {
    final url = URLS.finances.summaries.accountsExpenses;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    final formattedStartDate =
        '${startDate.year.toString().padLeft(2, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day}';
    final formattedEndDate =
        '${endDate.year.toString().padLeft(2, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day}';

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    }

    return _client.get(uri);
  }

  Future<Response> getAccountsIncomesRequest(
      DateTime startDate, DateTime endDate) async {
    final url = URLS.finances.summaries.accountsIncomes;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    final formattedStartDate =
        '${startDate.year.toString().padLeft(2, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day}';
    final formattedEndDate =
        '${endDate.year.toString().padLeft(2, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day}';

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    }

    return _client.get(uri);
  }

  Future<Response> getCategoriesExpensesRequest(
      DateTime startDate, DateTime endDate) async {
    final url = URLS.finances.summaries.categoriesExpenses;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    final formattedStartDate =
        '${startDate.year.toString().padLeft(2, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day}';
    final formattedEndDate =
        '${endDate.year.toString().padLeft(2, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day}';

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    }

    return _client.get(uri);
  }

  Future<Response> getCategoriesIncomesRequest(
      DateTime startDate, DateTime endDate) async {
    final url = URLS.finances.summaries.categoriesIncomes;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    final formattedStartDate =
        '${startDate.year.toString().padLeft(2, '0')}-${startDate.month.toString().padLeft(2, '0')}-${startDate.day}';
    final formattedEndDate =
        '${endDate.year.toString().padLeft(2, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day}';

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'lang': 'pl'
      });
    }

    return _client.get(uri);
  }
}
