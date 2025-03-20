import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/dashboard_api.dart';
import 'dart:convert';

import 'package:lifie_mobile/data/repositories/auth_repository.dart';

class DashboardRepository {
  BuildContext repoContext;
  final DashboardApi _dashboardApi = DashboardApi();

  DashboardRepository(this.repoContext);

  Future<double> getAccountsState() async {
    final response = await _dashboardApi.getAccountsStateRequest();

    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository().logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'];
    }
    return 0;
  }

  Future<double> getTotalExpensesForMonth() async {
    final response = await _dashboardApi.getTotalExpensesForMonthRequest();

    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository().logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'];
    }
    return 0;
  }

  Future<double> getTotalIncomessForMonth() async {
    final response = await _dashboardApi.getTotalIncomesForMonthRequest();

    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository().logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data['data'];
    }
    return 0;
  }

  Future<dynamic> getDashboardChartData() async {
    final response = await _dashboardApi.getDashboardChartDataRequest();

    if (response.statusCode == 401) {
      if (repoContext.mounted) {
        AuthRepository().logout(repoContext);
      }
    }

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      return data;
    }
  }
}
