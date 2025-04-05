import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';

class FinancesCategoryRepository {
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesCategoryRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getCategories() async {
    final response = await _api.finances.category.getCategoriesRequest();
    return response;
  }

  Future<Response> getCategoriesDropdowns() async {
    final response =
        await _api.finances.category.getCategoriesDropdownRequest();
    return response;
  }

  Future<bool> addCategory() async {
    await _wizardService.create(repoContext, 'addFinancesCategory');

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;
    final response = await _api.finances.category
        .getCategoryByNameRequest(wizardFields['name']);

    final data = json.decode(response.body)['data'];

    if (data.length > 0) {
      if (repoContext.mounted) {
        showSnackbar(
            repoContext,
            repoContext.tr('__ACTION_TEXT__.FINANCES.CATEGORY.ALREADY_EXISTS'),
            'warning');
      }

      return false;
    }

    await _api.saveRecord(
        url: URLS.finances.categories.basic, body: wizardFields);

    return true;
  }

  Future<bool> deleteCategory(String categoryID) async {
    final preferences = await _api.finances.getUserPrefrences();
    final preferencesData = json.decode(preferences.body);
    final defaultFinanceCategory =
        preferencesData['data'][0]['finance_category'];

    if (defaultFinanceCategory == categoryID) {
      if (repoContext.mounted) {
        showSnackbar(
            repoContext,
            repoContext.tr(
                '__ACTION_TEXT__.FINANCES.CATEGORY.CATEGORY_SET_AS_DEFAULT'),
            'warning');
      }

      return false;
    }

    if (repoContext.mounted) {
      final response = await showConfirmationDialog(
          context: repoContext,
          title: repoContext
              .tr('__ACTION_TEXT__.FINANCES.CATEGORY.DELETE_CATEGORY_QUESTION'),
          message: repoContext
              .tr('__ACTION_TEXT__.GENERAL.OPERATION_CANNOT_BE_UNDONE'),
          confirmButton: repoContext.tr('__ACTION_TEXT__.GENERAL.DELETE'),
          cancelButton: repoContext.tr('__ACTION_TEXT__.GENERAL.CANCEL'));
      if (!response) {
        return response;
      }
    } else {
      return false;
    }

    final categoryDropdown =
        await _api.finances.category.getCategoriesDropdownRequest();
    final categories = json.decode(categoryDropdown.body)['data'].length;

    if (categories == 1 || categories == 0) {
      if (repoContext.mounted) {
        showSnackbar(
            repoContext,
            repoContext
                .tr('__ACTION_TEXT__.FINANCES.CATEGORY.ONLY_ONE_CATEGORY_LEFT'),
            'warning');
      } else {
        return false;
      }
    }

    final expensesResponse =
        await _api.finances.expense.getExpensesByCategoryIdRequest(categoryID);
    final incomesResponse =
        await _api.finances.income.getIncomesByCategoryIdRequest(categoryID);

    final expenses = json.decode(expensesResponse.body)['data'];
    final incomes = json.decode(incomesResponse.body)['data'];

    String questionTitle = '';
    String questionMessage = '';

    if (expenses.length > 0) {
      questionTitle =
          '__ACTION_TEXT__.FINANCES.CATEGORY.CONNECTED_EXPENSES_WARNING';
      questionMessage =
          '__ACTION_TEXT__.FINANCE  S.CATEGORY.CONNECTED_EXPENSES';
    }
    if (incomes.length > 0) {
      if (questionMessage == '') {
        questionTitle =
            '__ACTION_TEXT__.FINANCES.CATEGORY.CONNECTED_INCOMES_WARNING';
        questionMessage = '__ACTION_TEXT__.FINANCES.CATEGORY.CONNECTED_INCOMES';
      } else {
        questionTitle =
            '__ACTION_TEXT__.FINANCES.CATEGORY.CONNECTED_EXPENSES_INCOMES_WARNING';
        questionMessage =
            '__ACTION_TEXT__.FINANCES.CATEGORY.CONNECTED_EXPENSES_AND_INCOMES';
      }
    }

    if (questionMessage == '' && repoContext.mounted) {
      await _api.deleteRecord(repoContext, URLS.finances.categories.basic,
          categoryID, 'category_id');
      return true;
    }

    if (repoContext.mounted) {
      final response = await showConfirmationDialog(
          context: repoContext,
          title: repoContext.tr(questionTitle),
          message: repoContext.tr(questionMessage),
          confirmButton:
              repoContext.tr('__ACTION_TEXT__.FINANCES.CATEGORY.DELETE'),
          cancelButton: repoContext
              .tr('__ACTION_TEXT__.FINANCES.CATEGORY.CHANGE_CATEGORY'));

      if (response && repoContext.mounted) {
        await _api.deleteRecord(repoContext, URLS.finances.categories.basic,
            categoryID, 'category_id');
        return true;
      }
    }

    if (repoContext.mounted) {
      await _wizardService.create(repoContext, 'changeExpensesIncomesCategory',
          excludeId: categoryID);
    }

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final String newCategoryID = wizardDestroyed.savedFields['category'];

    if (expenses.length > 0) {
      await _api.finances.expense
          .changeExpensesAccountOnDeleteRequest(categoryID, newCategoryID);
    }
    if (incomes.length > 0) {
      await _api.finances.income
          .changeIncomesCategoryOnDeleteRequest(categoryID, newCategoryID);
    }
    if (repoContext.mounted) {
      await _api.deleteRecord(repoContext, URLS.finances.categories.basic,
          categoryID, 'category_id');
    }

    return true;
  }
}
