import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';

class FinancesExpensesRepository {
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesExpensesRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getExpenses(
      DateTime? startDate, DateTime? endDate, String accountName) async {
    if (startDate == null || endDate == null) {
      return Response('', 400);
    }

    final response = await _api.finances.expense
        .getExpensesRequest(startDate, endDate, accountName);
    return response;
  }
}
