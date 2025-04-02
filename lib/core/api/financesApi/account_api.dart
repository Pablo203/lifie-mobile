import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class AccountApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getAccountsStateRequest() async {
    final url = Uri.parse(URLS.finances.accounts.getTotalState);
    return _client.get(url);
  }

  Future<Response> getAccountByNameRequest(String accountName) async {
    final url = Uri.parse(URLS.finances.accounts.byName + accountName);
    return _client.get(url);
  }

  Future<Response> getAccountsDropdownRequest() async {
    final url = Uri.parse(DROPDOWNS.finances.accounts);
    return _client.get(url);
  }

  Future<Response> markAccountAsExcludedFromTotalBalanceRequest(
      List<String> accountsIds) async {
    final url = Uri.parse(URLS.finances.accounts.excludeFromBalance);
    final body = {'accountsIds': accountsIds};
    return _client.put(url, body: body);
  }

  Future<Response> getAccountsRequest() async {
    final url = Uri.parse(URLS.finances.accounts.basic);
    return _client.get(url);
  }

  Future<Response> deleteAccountRequest(String accountId) async {
    final url = Uri.parse('${URLS.finances.accounts.basic}$accountId');
    return _client.delete(url);
  }
}
