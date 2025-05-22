import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';

class FinancesReccuringExpensesRepository {
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesReccuringExpensesRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getReccuringExpenses() async {
    final response =
        await _api.finances.reccuringExpenses.getReccuringExpensesRequest();
    return response;
  }

  Future<bool> addReccuringExpense() async {
    final response = await _api.finances.getUserPrefrences();
    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'][0];
      _wizardService.setValue('category', data['finance_category']);
      _wizardService.setValue('account', data['finance_account']);
    }

    if (repoContext.mounted) {
      await _wizardService.create(repoContext, 'addFinancesReccuringExpense');
    }

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;

    await _api.saveRecord(
        url: URLS.finances.reccuringExpenses, body: wizardFields);
    return true;
  }

  Future<bool> deleteReccuringExpense(String reccuringExpenseID) async {
    final response = await showConfirmationDialog(
        context: repoContext,
        title: repoContext.tr(
            '__ACTION_TEXT__.FINANCES.RECCURING_EXPENSE.DELETE_RECCURING_EXPENSE_QUESTION'),
        message: repoContext
            .tr('__ACTION_TEXT__.GENERAL.OPERATION_CANNOT_BE_UNDONE'),
        confirmButton: repoContext.tr('__ACTION_TEXT__.GENERAL.DELETE'),
        cancelButton: repoContext.tr('__ACTION_TEXT__.GENERAL.CANCEL'));

    if (!response) {
      return response;
    }

    if (repoContext.mounted) {
      await _api.deleteRecord(repoContext, URLS.finances.reccuringExpenses,
          reccuringExpenseID, 'reccuring_expense_id');
    }

    return true;
  }
}
