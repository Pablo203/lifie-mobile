import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';
import 'package:lifie_mobile/data/services/finances_service.dart';

class FinancesIncomesRepository {
  ViewService vs = ViewService();
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesIncomesRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getIncomes(
      DateTime? startDate, DateTime? endDate, String accountName) async {
    if (startDate == null || endDate == null) {
      return Response('', 400);
    }

    final response = await _api.finances.income
        .getIncomesRequest(startDate, endDate, accountName);
    return response;
  }

  Future<Response> getIncomesByCategory(String categoryID) async {
    return await _api.finances.income.getIncomesByCategoryIdRequest(categoryID);
  }

  Future<bool> addIncome() async {
    final FinancesService fs = FinancesService();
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
      await _wizardService.create(repoContext, 'addFinancesIncome');
    }

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;
    await _api.saveRecord(url: URLS.finances.incomes.basic, body: wizardFields);

    return true;
  }

  Future<bool> deleteIncome(String incomeID) async {
    final response = await showConfirmationDialog(
        context: repoContext,
        title: repoContext
            .tr('__ACTION_TEXT__.FINANCES.INCOME.DELETE_INCOME_QUESTION'),
        message: repoContext
            .tr('__ACTION_TEXT__.GENERAL.OPERATION_CANNOT_BE_UNDONE'),
        confirmButton: repoContext.tr('__ACTION_TEXT__.GENERAL.DELETE'),
        cancelButton: repoContext.tr('__ACTION_TEXT__.GENERAL.CANCEL'));

    if (!response) {
      return response;
    }

    if (repoContext.mounted) {
      await _api.deleteRecord(
          repoContext, URLS.finances.incomes.basic, incomeID, 'income_id');
    }

    return true;
  }

  Future<void> changeIncomeCategory() async {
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

    await _api.finances.income.changeIncomesCategoryRequest(
        wizardDestroyed.savedFields['category'], vs.objID);
    if (repoContext.mounted) {
      showSnackbar(repoContext, 'Updated successfully', 'success');
    }
    vs.objID = [];
    return;
  }

  Future<void> changeIncomeAccount() async {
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

    await _api.finances.income.changeIncomesAccountRequest(
        wizardDestroyed.savedFields['account'], vs.objID);
    if (repoContext.mounted) {
      showSnackbar(repoContext, 'Updated successfully', 'success');
    }
    vs.objID = [];
  }
}
