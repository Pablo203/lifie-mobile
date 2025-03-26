import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class AccountApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getAccountsStateRequest() async {
    final url = Uri.parse(URLS.FINANCES.ACCOUNTS.GET_TOTAL_STATE);
    return _client.get(url);
  }

  Future<Response> getAccountByNameRequest(String accountName) async {
    final url = Uri.parse(URLS.FINANCES.ACCOUNTS.BY_NAME + accountName);
    return _client.get(url);
  }

  Future<Response> getAccountsDropdownRequest() async {
    final url = Uri.parse(DROPDOWNS.FINANCES.ACCOUNTS);
    return _client.get(url);
  }

  Future<Response> markAccountAsExcludedFromTotalBalanceRequest(
      List<String> accountsIds) async {
    final url = Uri.parse(URLS.FINANCES.ACCOUNTS.EXCLUDE_FROM_BALANCE);
    final body = {'accountsIds': accountsIds};
    return _client.put(url, body: body);
  }

  Future<Response> getAccountsRequest() async {
    final url = Uri.parse(URLS.FINANCES.ACCOUNTS.BASIC);
    return _client.get(url);
  }
}
