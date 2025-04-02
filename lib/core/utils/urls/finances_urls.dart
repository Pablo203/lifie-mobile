import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Finances {
  const Finances();

  final Accounts accounts = const Accounts();
  final Categories categories = const Categories();
  final Expenses expenses = const Expenses();
  final Incomes incomes = const Incomes();

  final String userPrefrences = '$baseApiUrl/finances/user-preferences/';
}

class Accounts {
  const Accounts();

  final String basic = '$baseApiUrl/finances/accounts/';
  final String byID = '$baseApiUrl/finances/accounts/by-id/';
  final String byName = '$baseApiUrl/finances/accounts/by-name/';
  final String excludeFromBalance =
      '$baseApiUrl/finances/accounts/exclude-from-balance/';
  final String getTotalState = '$baseApiUrl/finances/accounts/get_total_state';
}

class Categories {
  const Categories();

  final String basic = '$baseApiUrl/finances/categories/';
  final String byID = '$baseApiUrl/finances/categories/by-id/';
  final String byName = '$baseApiUrl/finances/categories/by-name/';
  final String expenses = '$baseApiUrl/finances/categories/expenses/';
  final String incomes = '$baseApiUrl/finances/categories/incomes/';
}

class Expenses {
  const Expenses();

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
      '$baseApiUrl/finances/expenses/get-total-from-month';
}

class Incomes {
  const Incomes();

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
