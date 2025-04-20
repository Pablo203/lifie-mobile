import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';

class FinancesBudgetRepository {
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesBudgetRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getBudgetHistory(String budgetID) async {
    return await _api.finances.budget.getBudgetHistoryRequest(budgetID);
  }

  Future<Response> getBudgets() async {
    final response = await _api.finances.budget.getBudgetsRequest();
    return response;
  }

  Future<bool> addBudget() async {
    await _wizardService.create(repoContext, 'addFinancesBudget');

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;
    await _api.saveRecord(url: URLS.finances.budgets, body: wizardFields);
    return true;
  }

  Future<bool> deleteBudget(String budgetID) async {
    final response = await showConfirmationDialog(
        context: repoContext,
        title: repoContext
            .tr('__ACTION_TEXT__.FINANCES.BUDGET.DELETE_BUDGET_QUESTION'),
        message: repoContext
            .tr('__ACTION_TEXT__.GENERAL.OPERATION_CANNOT_BE_UNDONE'),
        confirmButton: repoContext.tr('__ACTION_TEXT__.GENERAL.DELETE'),
        cancelButton: repoContext.tr('__ACTION_TEXT__.GENERAL.CANCEL'));

    if (!response) {
      return response;
    }

    if (repoContext.mounted) {
      await _api.deleteRecord(
          repoContext, URLS.finances.budgets, budgetID, 'budget_id');
    }

    return true;
  }
}
