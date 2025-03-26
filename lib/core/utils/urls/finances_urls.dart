import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';

class Finances {
  const Finances();

  final Accounts ACCOUNTS = const Accounts();
  final Expenses EXPENSES = const Expenses();
  final Incomes INCOMES = const Incomes();
}

class Accounts {
  const Accounts();

  final String BASIC = '$baseApiUrl/finances/accounts/';
  final String BY_ID = '$baseApiUrl/finances/accounts/by-id/';
  final String BY_NAME = '$baseApiUrl/finances/accounts/by-name/';
  final String EXCLUDE_FROM_BALANCE =
      '$baseApiUrl/finances/accounts/exclude-from-balance/';
  final String GET_TOTAL_STATE =
      '$baseApiUrl/finances/accounts/get_total_state';
}

class Expenses {
  const Expenses();

  final String GET_TOTAL_FROM_MONTH =
      '$baseApiUrl/finances/expenses/get-total-from-month';
}

class Incomes {
  const Incomes();

  final String GET_TOTAL_FROM_MONTH =
      '$baseApiUrl/finances/incomes/get-total-from-month';
}
