import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

class IncomeApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getIncomesRequest(
      DateTime startDate, DateTime endDate, String accountName) async {
    final url = URLS.finances.incomes.basic;
    final formatedUrl = url.replaceAll('$baseApp/', '');

    final formattedStartDate =
        '${startDate.year}-${startDate.month}-${startDate.day}';
    final formattedEndDate = '${endDate.year}-${endDate.month}-${endDate.day}';

    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'account_name': accountName,
      });
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {
        'date_from': formattedStartDate,
        'date_to': formattedEndDate,
        'account_name': accountName,
      });
    }

    return _client.get(uri);
  }

  Future<Response> getIncomesByAccountIdRequest(String accountID) async {
    final url = Uri.parse(URLS.finances.incomes.account + accountID);
    return _client.get(url);
  }

  Future<Response> getIncomesByCategoryIdRequest(String categoryID) async {
    final url = Uri.parse(URLS.finances.incomes.category + categoryID);
    return _client.get(url);
  }

  Future<Response> changeIncomesAccountOnDeleteRequest(
      String oldAccountID, String newAccountID) async {
    final url = Uri.parse(URLS.finances.incomes.changeAccountsOnDelete);
    final body = {
      'old_account_id': oldAccountID,
      'new_account_id': newAccountID
    };
    return _client.put(url, body: body);
  }

  Future<Response> changeIncomesCategoryOnDeleteRequest(
      String oldCategoryID, String newCategoryID) async {
    final url = Uri.parse(URLS.finances.incomes.changeCategoriesOnDelete);
    final body = {
      'old_category_id': oldCategoryID,
      'new_category_id': newCategoryID
    };
    return _client.put(url, body: body);
  }

  Future<Response> changeIncomesCategoryRequest(
      String categoryID, List<String> idsList) async {
    final url = Uri.parse(URLS.finances.incomes.changeCategory);
    final body = {'category_id': categoryID, 'ids_list': idsList};
    return _client.put(url, body: body);
  }

  Future<Response> changeIncomesAccountRequest(
      String accountID, List<String> idsList) async {
    final url = Uri.parse(URLS.finances.incomes.changeAccount);
    final body = {'account_id': accountID, 'ids_list': idsList};
    return _client.put(url, body: body);
  }
}
