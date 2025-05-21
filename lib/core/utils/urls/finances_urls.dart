import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Finances {
  Finances();

  final Accounts accounts = Accounts();
  final String accountsTransfers = '$baseApiUrl/finances/accounts-transfers/';
  final String budgets = '$baseApiUrl/finances/budgets/';
  final Categories categories = Categories();
  final Credits credits = Credits();
  final Expenses expenses = Expenses();
  final Incomes incomes = Incomes();
  final String reccuringExpenses = '$baseApiUrl/finances/reccuring-expenses/';
  final String reccuringIncomes = '$baseApiUrl/finances/reccuring-incomes/';
  final Summaries summaries = Summaries();
  final String userPrefrences = '$baseApiUrl/finances/user-preferences/';
}

class Accounts {
  Accounts();

  final String basic = '$baseApiUrl/finances/accounts/';
  final String byID = '$baseApiUrl/finances/accounts/by-id/';
  final String byName = '$baseApiUrl/finances/accounts/by-name/';
  final String excludeFromBalance =
      '$baseApiUrl/finances/accounts/exclude-from-balance/';
  final String getTotalState = '$baseApiUrl/finances/accounts/get_total_state';
}

class Categories {
  Categories();

  final String basic = '$baseApiUrl/finances/categories/';
  final String byID = '$baseApiUrl/finances/categories/by-id/';
  final String byName = '$baseApiUrl/finances/categories/by-name/';
  final String expenses = '$baseApiUrl/finances/categories/expenses/';
  final String incomes = '$baseApiUrl/finances/categories/incomes/';
}

class Credits {
  Credits();

  final String basic = '$baseApiUrl/finances/credits/';
  final String details = '$baseApiUrl/finances/credits/details/';
  final String markAsPaid = '$baseApiUrl/finances/credits/paid-for-month/mark/';
  final String payments = '$baseApiUrl/finances/credits/payments/';
}

class Expenses {
  Expenses();

  final String account = '$baseApiUrl/finances/expenses/account/';
  final String basic = '$baseApiUrl/finances/expenses/';
  final String category = '$baseApiUrl/finances/expenses/category/';
  final String changeAccount = '$baseApiUrl/finances/expenses/change-account/';
  final String changeAccountsOnDelete =
      '$baseApiUrl/finances/expenses/change-accounts-on-delete/';
  final String changeCategory =
      '$baseApiUrl/finances/expenses/change-category/';
  final String changeCategoriesOnDelete =
      '$baseApiUrl/finances/expenses/change-categories-on-delete/';

  final String getTotalFromMonth =
      '$baseApiUrl/finances/expenses/get-total-from-month/';
}

class Incomes {
  Incomes();

  final String account = '$baseApiUrl/finances/incomes/account/';
  final String basic = '$baseApiUrl/finances/incomes/';
  final String category = '$baseApiUrl/finances/incomes/category/';
  final String changeAccount = '$baseApiUrl/finances/incomes/change-account/';
  final String changeAccountsOnDelete =
      '$baseApiUrl/finances/incomes/change-accounts-on-delete/';
  final String changeCategory = '$baseApiUrl/finances/incomes/change-category/';
  final String changeCategoriesOnDelete =
      '$baseApiUrl/finances/incomes/change-categories-on-delete/';

  final String getTotalFromMonth =
      '$baseApiUrl/finances/incomes/get-total-from-month';
}

class Summaries {
  Summaries();

  final String accountsExpenses =
      '$baseApiUrl/finances/summaries/accounts-expenses/';
  final String accountsIncomes =
      '$baseApiUrl/finances/summaries/accounts-incomes/';
  final String categoriesExpenses =
      '$baseApiUrl/finances/summaries/categories-expenses/';
  final String categoriesIncomes =
      '$baseApiUrl/finances/summaries/categories-incomes/';
}
