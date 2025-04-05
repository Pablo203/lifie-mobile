import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class ExpenseApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getExpensesByAccountIdRequest(String accountID) async {
    final url = Uri.parse(URLS.finances.expenses.account + accountID);
    return _client.get(url);
  }

  Future<Response> getExpensesByCategoryIdRequest(String categoryID) async {
    final url = Uri.parse(URLS.finances.expenses.category + categoryID);
    return _client.get(url);
  }

  Future<Response> changeExpensesAccountOnDeleteRequest(
      String oldAccountID, String newAccountID) async {
    final url = Uri.parse(URLS.finances.expenses.changeAccountsOnDelete);
    final body = {
      'old_account_id': oldAccountID,
      'new_account_id': newAccountID
    };
    return _client.put(url, body: body);
  }

  Future<Response> changeExpensesCategoryOnDeleteRequest(
      String oldCategoryID, String newCategoryID) async {
    final url = Uri.parse(URLS.finances.expenses.changeCategoriesOnDelete);
    final body = {
      'old_category_id': oldCategoryID,
      'new_category_id': newCategoryID
    };
    return _client.put(url, body: body);
  }
}
