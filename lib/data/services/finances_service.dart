class FinancesService {
  String selectedAccount = '';

  static final FinancesService _singleton = FinancesService._internal();

  factory FinancesService() {
    return _singleton;
  }

  FinancesService._internal();
}
