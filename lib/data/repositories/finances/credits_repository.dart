import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';

class FinancesCreditsRepository {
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
    await _wizardService.create(repoContext, 'addFinancesCredit');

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
}
