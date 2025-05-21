import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/api/financesApi/account_api.dart';
import 'package:lifie_mobile/core/api/financesApi/accounts_transfer_api.dart';
import 'package:lifie_mobile/core/api/financesApi/budget_api.dart';
import 'package:lifie_mobile/core/api/financesApi/category_api.dart';
import 'package:lifie_mobile/core/api/financesApi/credit_api.dart';
import 'package:lifie_mobile/core/api/financesApi/expense_api.dart';
import 'package:lifie_mobile/core/api/financesApi/income_api.dart';
import 'package:lifie_mobile/core/api/financesApi/reccuring_expenses_api.dart';
import 'package:lifie_mobile/core/api/financesApi/reccuring_incomes_api.dart';
import 'package:lifie_mobile/core/api/financesApi/summary_api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class FinancesApi {
  final BaseHttpClient _client = BaseHttpClient();

  AccountApi account = AccountApi();
  AccountsTransferApi accountsTransfer = AccountsTransferApi();
  BudgetApi budget = BudgetApi();
  CategoryApi category = CategoryApi();
  CreditApi credit = CreditApi();
  ExpenseApi expense = ExpenseApi();
  IncomeApi income = IncomeApi();
  ReccuringExpensesApi reccuringExpenses = ReccuringExpensesApi();
  ReccuringIncomesApi reccuringIncomes = ReccuringIncomesApi();
  SummaryApi summary = SummaryApi();

  Future<Response> getUserPrefrences() async {
    final url = Uri.parse(URLS.finances.userPrefrences);
    return _client.get(url);
  }

  Future<Response> updateUserPrefrences(Map<String, dynamic> body) async {
    final url = Uri.parse(URLS.finances.userPrefrences);
    return _client.put(url, body: body);
  }
}
