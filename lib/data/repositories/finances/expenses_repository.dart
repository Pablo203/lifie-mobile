import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/data/providers/notifications_provider.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';
import 'package:provider/provider.dart';
import 'package:lifie_mobile/data/services/finances_service.dart';

class FinancesExpensesRepository {
  ViewService vs = ViewService();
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

  Future<
          ({
            List<dynamic> expenses,
            List<String> expensesCategories,
            double totalExpenses,
            Map<String, String> categoryColor,
            Map<String, Map<String, double>> categoriesCurrencyExpenses
          })>
      getExpensesInformations(
          DateTime? startDate, DateTime? endDate, String accountName) async {
    List<dynamic> expenses = [];
    List<String> expensesCategories = [];
    double totalExpenses = 0;
    Map<String, String> categoryColor = {};
    Map<String, Map<String, double>> categoriesCurrencyExpenses = {};

    final response = await getExpenses(startDate, endDate, accountName);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['data'] != null) {
        final List<String> responseCategories = [];

        for (final expense in data['data']) {
          if (!responseCategories.contains(expense['category'])) {
            categoriesCurrencyExpenses[expense['category']] = {};
            responseCategories.add(expense['category']);
          }

          if (!categoryColor.containsKey(expense['category'])) {
            categoryColor[expense['category']] = expense['categoryColor'];
          }

          final splittedAmount = expense['amount'].toString().split(' ');
          final parsedAmount = double.parse(splittedAmount[0]);

          totalExpenses += parsedAmount;

          final containsCurrency =
              categoriesCurrencyExpenses[expense['category']]!
                  .containsKey(splittedAmount[1]);

          if (!containsCurrency) {
            categoriesCurrencyExpenses[expense['category']]![
                splittedAmount[1]] = parsedAmount;
          } else {
            final categoryCurrencyAmount = categoriesCurrencyExpenses[
                expense['category']]![splittedAmount[1]]!;

            categoriesCurrencyExpenses[expense['category']]![
                splittedAmount[1]] = categoryCurrencyAmount + parsedAmount;
          }
        }

        expenses = data['data'];
        expensesCategories = responseCategories;
      }
    }

    return (
      expenses: expenses,
      expensesCategories: expensesCategories,
      totalExpenses: totalExpenses,
      categoryColor: categoryColor,
      categoriesCurrencyExpenses: categoriesCurrencyExpenses
    );
  }

  Future<Response> getExpensesByCategory(String categoryID) async {
    return await _api.finances.expense
        .getExpensesByCategoryIdRequest(categoryID);
  }

  Future<bool> addExpense() async {
    final FinancesService fs = FinancesService();
    final notificationProvider = repoContext.read<NotificationProvider>();
    final response = await _api.finances.getUserPrefrences();
    final accountsResponse = await _api.finances.account.getAccountsRequest();

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'][0];
      dynamic selectedAccount = '';

      if (accountsResponse.statusCode == 200) {
        final accountData = json.decode(accountsResponse.body)['data'];
        for (final account in accountData) {
          if (account['name'] == fs.selectedAccount) {
            selectedAccount = account['id'];
          }
        }
      }

      if (selectedAccount == '') {
        selectedAccount = data['finance_account'];
      }

      _wizardService.setValue('category', data['finance_category']);
      _wizardService.setValue('account', selectedAccount);
    }

    if (repoContext.mounted) {
      await _wizardService.create(repoContext, 'addFinancesExpense');
    }

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;

    await _api.saveRecord(
        url: URLS.finances.expenses.basic, body: wizardFields);

    final categoryID = _wizardService.getValue('category');

    final budgetForCategory =
        await _api.finances.budget.getBudgetForCategoryRequest(categoryID);
    final expensesForCategory = await _api.finances.expense
        .getTotalExpensesForMonthByCategoryRequest(categoryID);

    if (budgetForCategory.statusCode == 200) {
      final budgetBody = json.decode(budgetForCategory.body);
      final List<dynamic> budgetData = budgetBody['data'];

      if (budgetData.isEmpty) {
        return true;
      }

      if (expensesForCategory.statusCode == 200) {
        final expensesBody = json.decode(expensesForCategory.body)['data'];

        final double budgetAmount = double.tryParse(budgetData[0]['amount'])!;
        final double expensesAmount = expensesBody['total_expenses'];

        if (budgetAmount < expensesAmount) {
          notificationProvider.fetchNotifications();
          if (repoContext.mounted) {
            showSnackbar(
                repoContext,
                repoContext.tr('__ACTION_TEXT__.FINANCES.BUDGET.OVER_BUDGET') +
                    expensesBody['category_name'],
                'warning');
          }
        }
      }
    }

    return true;
  }

  Future<bool> deleteExpense(String expenseID) async {
    final response = await showConfirmationDialog(
        context: repoContext,
        title: repoContext
            .tr('__ACTION_TEXT__.FINANCES.EXPENSE.DELETE_EXPENSE_QUESTION'),
        message: repoContext
            .tr('__ACTION_TEXT__.GENERAL.OPERATION_CANNOT_BE_UNDONE'),
        confirmButton: repoContext.tr('__ACTION_TEXT__.GENERAL.DELETE'),
        cancelButton: repoContext.tr('__ACTION_TEXT__.GENERAL.CANCEL'));

    if (!response) {
      return response;
    }

    if (repoContext.mounted) {
      await _api.deleteRecord(
          repoContext, URLS.finances.expenses.basic, expenseID, 'expense_id');
    }

    return true;
  }

  Future<void> changeExpenseCategory() async {
    if (vs.objID.isEmpty) {
      showSnackbar(repoContext,
          '__ACTION_TEXT__.GENERAL.SELECT_AT_LEAST_ONE_RECORD'.tr(), 'warning');
      return;
    }

    _wizardService.allowSave(() {
      if (_wizardService.getValue('category') == '') {
        showSnackbar(
            repoContext, '__ACTION_TEXT__.FILL_FIELD.CATEGORY'.tr(), 'warning');
        return false;
      }
      return true;
    });

    await _wizardService.create(repoContext, 'changeExpensesIncomesCategory');

    final wizardDestroyed = await _wizardService.destroy();

    await _api.finances.expense.changeExpensesCategoryRequest(
        wizardDestroyed.savedFields['category'], vs.objID);
    if (repoContext.mounted) {
      showSnackbar(repoContext, 'Updated successfully', 'success');
    }
    vs.objID = [];
  }

  Future<void> changeExpenseAccount() async {
    if (vs.objID.isEmpty) {
      showSnackbar(repoContext,
          '__ACTION_TEXT__.GENERAL.SELECT_AT_LEAST_ONE_RECORD'.tr(), 'warning');
      return;
    }

    _wizardService.allowSave(() {
      if (_wizardService.getValue('category') == '') {
        showSnackbar(
            repoContext, '__ACTION_TEXT__.FILL_FIELD.ACCOUNT'.tr(), 'warning');
        return false;
      }
      return true;
    });

    await _wizardService.create(repoContext, 'changeExpensesIncomesAccount');

    final wizardDestroyed = await _wizardService.destroy();

    await _api.finances.expense.changeExpensesAccountRequest(
        wizardDestroyed.savedFields['account'], vs.objID);
    if (repoContext.mounted) {
      showSnackbar(repoContext, 'Updated successfully', 'success');
    }
    vs.objID = [];
  }
}
