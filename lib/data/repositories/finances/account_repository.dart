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

class FinancesAccountRepository {
  ViewService vs = ViewService();
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesAccountRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getAccounts() async {
    return await _api.finances.account.getAccountsRequest();
  }

  Future<Response> getAccountsDropdown() async {
    return await _api.finances.account.getAccountsDropdownRequest();
  }

  Future<Response> markAccountAsExcludedFromTotalBalance(
      List<String> accountsIds) async {
    return await _api.finances.account
        .markAccountAsExcludedFromTotalBalanceRequest(accountsIds);
  }

  Future<bool> addAccount() async {
    await _wizardService.create(repoContext, 'addFinancesAccount');

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;
    final response = await _api.finances.account
        .getAccountByNameRequest(wizardFields['name']);

    final data = json.decode(response.body)['data'];

    if (data.length > 0) {
      if (repoContext.mounted) {
        showSnackbar(
            repoContext,
            repoContext.tr('__ACTION_TEXT__.FINANCES.ACCOUNT.ALREADY_EXISTS'),
            'warning');
      }

      return false;
    }

    await _api.saveRecord(
        url: URLS.finances.accounts.basic, body: wizardFields);

    return true;
  }

  Future<void> changeExcludeFromBalance() async {
    if (vs.objID.isEmpty) {
      showSnackbar(repoContext,
          '__ACTION_TEXT__.GENERAL.SELECT_AT_LEAST_ONE_RECORD'.tr(), 'warning');
      return;
    }
    final response = await _api.finances.account
        .markAccountAsExcludedFromTotalBalanceRequest(vs.objID);

    if (response.statusCode == 200 && repoContext.mounted) {
      showSnackbar(
          repoContext,
          '__ACTION_TEXT__.FINANCES.ACCOUNT.CHANGED_EXCLUDE_FROM_TOTAL_BALANCE'
              .tr(),
          'success');
    }
    print(response.statusCode);
    print(response.body);
  }

  Future<bool> deleteAccount(String accountID) async {
    final prefrences = await _api.finances.getUserPrefrences();
    final prefrencesData = json.decode(prefrences.body);
    final defaultFinanceAccount = prefrencesData['data'][0]['finance_account'];

    if (defaultFinanceAccount == accountID) {
      if (repoContext.mounted) {
        showSnackbar(
            repoContext,
            repoContext
                .tr('__ACTION_TEXT__.FINANCES.ACCOUNT.ACCOUNT_SET_AS_DEFAULT'),
            'warning');
      }

      return false;
    }

    if (repoContext.mounted) {
      final response = await showConfirmationDialog(
          context: repoContext,
          title: repoContext
              .tr('__ACTION_TEXT__.FINANCES.ACCOUNT.DELETE_ACCOUNT_QUESTION'),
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

    final accountsDropdown =
        await _api.finances.account.getAccountsDropdownRequest();
    final accounts = json.decode(accountsDropdown.body)['data'].length;

    if (accounts == 1 || accounts == 0) {
      if (repoContext.mounted) {
        showSnackbar(
            repoContext,
            repoContext
                .tr('__ACTION_TEXT__.FINANCES.ACCOUNT.ONLY_ONE_ACCOUNT_LEFT'),
            'warning');
      } else {
        return false;
      }
    }

    final expensesResponse =
        await _api.finances.expense.getExpensesByAccountIdRequest(accountID);
    final incomesResponse =
        await _api.finances.income.getIncomesByAccountIdRequest(accountID);

    final expenses = json.decode(expensesResponse.body)['data'];
    final incomes = json.decode(incomesResponse.body)['data'];

    String questionTitle = '';
    String questionMessage = '';

    if (expenses.length > 0) {
      questionTitle =
          '__ACTION_TEXT__.FINANCES.ACCOUNT.CONNECTED_EXPENSES_WARNING';
      questionMessage = '__ACTION_TEXT__.FINANCES.ACCOUNT.CONNECTED_EXPENSES';
    }
    if (incomes.length > 0) {
      if (questionMessage == '') {
        questionTitle =
            '__ACTION_TEXT__.FINANCES.ACCOUNT.CONNECTED_INCOMES_WARNING';
        questionMessage = '__ACTION_TEXT__.FINANCES.ACCOUNT.CONNECTED_INCOMES';
      } else {
        questionTitle =
            '__ACTION_TEXT__.FINANCES.ACCOUNT.CONNECTED_EXPENSES_INCOMES_WARNING';
        questionMessage =
            '__ACTION_TEXT__.FINANCES.ACCOUNT.CONNECTED_EXPENSES_AND_INCOMES';
      }
    }

    if (questionMessage == '' && repoContext.mounted) {
      await _api.deleteRecord(
          repoContext, URLS.finances.accounts.basic, accountID, 'account_id');
      return true;
    }

    if (repoContext.mounted) {
      final response = await showConfirmationDialog(
          context: repoContext,
          title: repoContext.tr(questionTitle),
          message: repoContext.tr(questionMessage),
          confirmButton:
              repoContext.tr('__ACTION_TEXT__.FINANCES.ACCOUNT.DELETE'),
          cancelButton: repoContext
              .tr('__ACTION_TEXT__.FINANCES.ACCOUNT.CHANGE_ACCOUNT'));

      if (response && repoContext.mounted) {
        await _api.deleteRecord(
            repoContext, URLS.finances.accounts.basic, accountID, 'account_id');
        return true;
      }
    }

    if (repoContext.mounted) {
      await _wizardService.create(repoContext, 'changeExpensesIncomesAccount',
          excludeId: accountID);
    }

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final String newAccountID = wizardDestroyed.savedFields['account'];

    if (expenses.length > 0) {
      await _api.finances.expense
          .changeExpensesAccountOnDeleteRequest(accountID, newAccountID);
    }
    if (incomes.length > 0) {
      await _api.finances.income
          .changeIncomesAccountOnDeleteRequest(accountID, newAccountID);
    }
    if (repoContext.mounted) {
      await _api.deleteRecord(
          repoContext, URLS.finances.accounts.basic, accountID, 'account_id');
    }

    return true;
  }
}
