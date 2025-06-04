import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';

class FinancesAccountsTransferRepository {
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesAccountsTransferRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getAccountsTransfers(
      DateTime? startDate, DateTime? endDate) async {
    if (startDate == null || endDate == null) {
      return Response('', 400);
    }

    final response = await _api.finances.accountsTransfer
        .getAccountsTransfersRequest(startDate, endDate);
    return response;
  }

  Future<bool> addAccountsTransfer() async {
    final accountsResponse = await _api.finances.account.getAccountsRequest();
    if (accountsResponse.statusCode == 200) {
      final accounts = json.decode(accountsResponse.body)['data'];

      _wizardService.allowSave(() {
        final fromAccountID = _wizardService.getValue('from_account');
        final toAccountID = _wizardService.getValue('to_account');

        if (fromAccountID == toAccountID) {
          if (repoContext.mounted) {
            showSnackbar(
                repoContext,
                repoContext.tr(
                    '__ACTION_TEXT__.FINANCES.ACCOUNT_TRANSFER.ACCOUNT_FROM_CANNOT_BE_SAME_AS_ACCOUNT_TO'),
                'warning');
          }
          return false;
        }

        dynamic fromAccount;
        dynamic toAccount;

        final amountTo = _wizardService.getValue('amount_to');

        for (final account in accounts) {
          if (account['id'] == fromAccountID) {
            fromAccount = account;
          }
          if (account['id'] == toAccountID) {
            toAccount = account;
          }
        }

        if (fromAccount['currencySymbol'] != toAccount['currencySymbol'] &&
            (double.parse(amountTo.toString()).toStringAsFixed(2) == '0.00')) {
          showSnackbar(
              repoContext,
              repoContext.tr(
                  '__ACTION_TEXT__.FINANCES.ACCOUNT_TRANSFER.DIFFERENT_CURRENCIES_FILL_FIELD_AMOUNT_TO'),
              'warning');
          return false;
        }
        return true;
      });
    }

    if (repoContext.mounted) {
      await _wizardService.create(repoContext, 'addFinancesAccountsTransfer');
    }
    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;
    await _api.saveRecord(
        url: URLS.finances.accountsTransfers, body: wizardFields);
    return true;
  }

  Future<bool> deleteAccountsTransfer(String accountsTransferID) async {
    final response = await showConfirmationDialog(
        context: repoContext,
        title: repoContext.tr(
            '__ACTION_TEXT__.FINANCES.ACCOUNT_TRANSFER.DELETE_ACCOUNT_TRANSFER'),
        message: repoContext
            .tr('__ACTION_TEXT__.GENERAL.OPERATION_CANNOT_BE_UNDONE'),
        confirmButton: repoContext.tr('__ACTION_TEXT__.GENERAL.DELETE'),
        cancelButton: repoContext.tr('__ACTION_TEXT__.GENERAL.CANCEL'));

    if (!response) {
      return response;
    }

    if (repoContext.mounted) {
      await _api.deleteRecord(repoContext, URLS.finances.accountsTransfers,
          accountsTransferID, 'account_transfer_id');
    }

    return true;
  }
}
