import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/financesApi/account_api.dart';

class FinancesAccountRepository {
  final AccountApi _accountApi = AccountApi();

  Future<Response> getAccounts() async {
    final response = await _accountApi.getAccountsRequest();
    return response;
  }

  Future<Response> getAccountsDropdown() async {
    final response = await _accountApi.getAccountsDropdownRequest();
    return response;
  }

  Future<Response> markAccountAsExcludedFromTotalBalance(
      List<String> accountsIds) async {
    final response = await _accountApi
        .markAccountAsExcludedFromTotalBalanceRequest(accountsIds);
    return response;
  }
}
