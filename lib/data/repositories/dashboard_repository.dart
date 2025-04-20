import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'dart:convert';

import 'package:lifie_mobile/data/repositories/auth_repository.dart';

class DashboardRepository {
  BuildContext repoContext;
  late final Api _api;

  DashboardRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<double> getAccountsState() async {
    final response = await _api.dashboard.getAccountsStateRequest();

    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository(repoContext).logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'] == 0 ? 0.0 : data['data'];
    }
    return 0;
  }

  Future<double> getTotalExpensesForMonth() async {
    final response = await _api.dashboard.getTotalExpensesForMonthRequest();

    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository(repoContext).logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'] == 0 ? 0.0 : data['data'];
    }
    return 0;
  }

  Future<double> getTotalIncomessForMonth() async {
    final response = await _api.dashboard.getTotalIncomesForMonthRequest();

    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository(repoContext).logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);

      return data['data'] == 0 ? 0.0 : data['data'];
    }
    return 0.0;
  }

  Future<dynamic> getDashboardChartData() async {
    final response = await _api.dashboard.getDashboardChartDataRequest();
    print(response.statusCode);
    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository(repoContext).logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data;
    }
  }
}
