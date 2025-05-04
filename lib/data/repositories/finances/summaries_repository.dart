import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/api.dart';

class FinancesSummariesRepository {
  BuildContext repoContext;
  late final Api _api;

  FinancesSummariesRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  getAccountsExpenses(DateTime startDate, DateTime endDate) async {
    final response = await _api.finances.summary
        .getAccountsExpensesRequest(startDate, endDate);

    if (response.statusCode != 200) {
      return {
        "chartData": [],
        "chartLabels": [],
        "chartDatasetsLabels": [],
        "chartColors": [],
      };
    }

    final data = json.decode(response.body)['data'][0];
    return {
      "chartData": data['amount'],
      "chartLabels": data['months'],
      "chartDatasetsLabels": data['account'],
      "chartColors": data['color'],
    };
  }

  getAccountsIncomes(DateTime startDate, DateTime endDate) async {
    final response = await _api.finances.summary
        .getAccountsIncomesRequest(startDate, endDate);

    if (response.statusCode != 200) {
      return {
        "chartData": [],
        "chartLabels": [],
        "chartDatasetsLabels": [],
        "chartColors": [],
      };
    }

    final data = json.decode(response.body)['data'][0];
    return {
      "chartData": data['amount'],
      "chartLabels": data['months'],
      "chartDatasetsLabels": data['account'],
      "chartColors": data['color'],
    };
  }

  getCategoriesExpenses(DateTime startDate, DateTime endDate) async {
    final response = await _api.finances.summary
        .getCategoriesExpensesRequest(startDate, endDate);

    if (response.statusCode != 200) {
      return {
        "chartData": [],
        "chartLabels": [],
        "chartDatasetsLabels": [],
        "chartColors": [],
      };
    }

    final data = json.decode(response.body)['data'][0];
    return {
      "chartData": data['amount'],
      "chartLabels": data['months'],
      "chartDatasetsLabels": data['category'],
      "chartColors": data['color'],
    };
  }

  getCategoriesIncomes(DateTime startDate, DateTime endDate) async {
    final response = await _api.finances.summary
        .getCategoriesIncomesRequest(startDate, endDate);

    if (response.statusCode != 200) {
      return {
        "chartData": [],
        "chartLabels": [],
        "chartDatasetsLabels": [],
        "chartColors": [],
      };
    }

    final data = json.decode(response.body)['data'][0];
    return {
      "chartData": data['amount'],
      "chartLabels": data['months'],
      "chartDatasetsLabels": data['category'],
      "chartColors": data['color'],
    };
  }
}
