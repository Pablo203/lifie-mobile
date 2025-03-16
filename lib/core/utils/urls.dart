const baseApp = 'http://127.0.0.1:8000';
const apiPart = '/api';

const baseApiUrl = '$baseApp$apiPart';

class URLS {
  static const AUTHORIZATION = _Authorization();
  static const FINANCES = _Finances();
  static const USER_PROFILE = _UserProfile();
}

class _Authorization {
  const _Authorization();

  final String REGISTER = '$baseApiUrl/register/';
  final String TOKEN = '$baseApiUrl/token/';
  final String CHECK_USERNAME = '$apiPart/check-username/';
  final String PASSWORD_RESET = '$baseApiUrl/password-reset/';
}

class _UserProfile {
  const _UserProfile();

  final String DASHBOARD = '$apiPart/user-profile/dashboard/finance-chart/';
}

class _Finances {
  const _Finances();

  final _Accounts ACCOUNTS = const _Accounts();
  final _Expenses EXPENSES = const _Expenses();
  final _Incomes INCOMES = const _Incomes();
}

class _Accounts {
  const _Accounts();

  final String GET_TOTAL_STATE =
      '$baseApiUrl/finances/accounts/get_total_state';
}

class _Expenses {
  const _Expenses();

  final String GET_TOTAL_FROM_MONTH =
      '$baseApiUrl/finances/expenses/get-total-from-month';
}

class _Incomes {
  const _Incomes();

  final String GET_TOTAL_FROM_MONTH =
      '$baseApiUrl/finances/incomes/get-total-from-month';
}
