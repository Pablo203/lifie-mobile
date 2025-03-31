import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Finances {
  const Finances();

  final Accounts accounts = const Accounts();
  final Categories categories = const Categories();
  final Expenses expenses = const Expenses();
  final Incomes incomes = const Incomes();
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

  final String getTotalFromMonth =
      '$baseApiUrl/finances/expenses/get-total-from-month';
}

class Incomes {
  const Incomes();

  final String getTotalFromMonth =
      '$baseApiUrl/finances/incomes/get-total-from-month';
}
