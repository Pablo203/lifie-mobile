import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class IncomeApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getIncomesByAccountIdRequest(String accountID) async {
    final url = Uri.parse(URLS.finances.incomes.account + accountID);
    return _client.get(url);
  }

  Future<Response> changeExpensesAccountOnDeleteRequest(
      String oldAccountID, String newAccountID) async {
    final url = Uri.parse(URLS.finances.incomes.changeAccountsOnDelete);
    final body = {
      'old_account_id': oldAccountID,
      'new_account_id': newAccountID
    };
    return _client.put(url, body: body);
  }
}
