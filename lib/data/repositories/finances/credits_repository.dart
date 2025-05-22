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

class FinancesCreditsRepository {
  ViewService vs = ViewService();
  BuildContext repoContext;
  late final Api _api;
  final WizardService _wizardService = WizardService();

  FinancesCreditsRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getCreditPayments(String creditID) async {
    return await _api.finances.credit.getCreditPaymentsRequest(creditID);
  }

  Future<Response> getCredits() async {
    return await _api.finances.credit.getCreditsRequest();
  }

  Future<bool> addCredit() async {
    final response = await _api.finances.getUserPrefrences();
    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'][0];
      _wizardService.setValue('category', data['finance_category']);
      _wizardService.setValue('account', data['finance_account']);
    }

    if (repoContext.mounted) {
      await _wizardService.create(repoContext, 'addFinancesCredit');
    }

    final wizardDestroyed = await _wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final wizardFields = wizardDestroyed.savedFields;

    await _api.saveRecord(url: URLS.finances.credits.basic, body: wizardFields);
    return true;
  }

  Future<bool> deleteCredit(String creditID) async {
    final response = await showConfirmationDialog(
        context: repoContext,
        title: repoContext
            .tr('__ACTION_TEXT__.FINANCES.CREDIT.DELETE_CREDIT_QUESTION'),
        message: repoContext
            .tr('__ACTION_TEXT__.GENERAL.OPERATION_CANNOT_BE_UNDONE'),
        confirmButton: repoContext.tr('__ACTION_TEXT__.GENERAL.DELETE'),
        cancelButton: repoContext.tr('__ACTION_TEXT__.GENERAL.CANCEL'));

    if (!response) {
      return response;
    }

    if (repoContext.mounted) {
      await _api.deleteRecord(
          repoContext, URLS.finances.credits.basic, creditID, 'credit_id');
    }

    return true;
  }

  Future<void> markCreditsAsPaid() async {
    if (vs.objID.isEmpty) {
      showSnackbar(repoContext,
          '__ACTION_TEXT__.GENERAL.SELECT_AT_LEAST_ONE_RECORD'.tr(), 'warning');
      return;
    }
    final notificationProvider = repoContext.read<NotificationProvider>();
    final creditsResponse =
        await _api.finances.credit.getCreditsDataRequest(vs.objID);

    if (creditsResponse.statusCode != 200) {
      return;
    }

    final creditsData = json.decode(creditsResponse.body);
    bool allPaid = true;

    for (final credit in creditsData['data']) {
      if (!credit['paid_for_month']) {
        allPaid = false;
      }
    }

    if (allPaid) {
      if (vs.objID.length == 1 && repoContext.mounted) {
        showSnackbar(
            repoContext,
            '__ACTION_TEXT__.FINANCES.CREDIT.CREDIT_ALREADY_MARKED_AS_PAID'
                .tr(),
            'warning');
        return;
      }
      if (vs.objID.length > 1 && repoContext.mounted) {
        showSnackbar(
            repoContext,
            '__ACTION_TEXT__.FINANCES.CREDIT.CREDITS_ALREADY_MARKED_AS_PAID'
                .tr(),
            'warning');
        return;
      }
    }

    final creditPaidResponse =
        await _api.finances.credit.markCreditsAsPaidForMonth(vs.objID);

    if (creditPaidResponse.statusCode != 200) {
      return;
    }
    notificationProvider.fetchNotifications();

    final creditPaidData = json.decode(creditPaidResponse.body);
    if (creditPaidData['data'] == 1 && repoContext.mounted) {
      showSnackbar(
          repoContext,
          '__ACTION_TEXT__.FINANCES.CREDIT.CREDIT_MARKED_AS_PAID'.tr(),
          'success');
    } else if (creditPaidData['data'] > 1 && repoContext.mounted) {
      showSnackbar(
          repoContext,
          '__ACTION_TEXT__.FINANCES.CREDIT.CREDIT_MARKED_AS_PAID'.tr(),
          'success');
    }
  }
}
