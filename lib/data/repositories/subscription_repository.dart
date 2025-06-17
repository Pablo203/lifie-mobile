import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/data/providers/notifications_provider.dart';
import 'package:lifie_mobile/shared/services/wizard_service.dart';
import 'package:lifie_mobile/shared/widgets/confirm_widget.dart';
import 'package:provider/provider.dart';

class SubscriptionRepository {
  BuildContext repoContext;
  late final Api _api;

  SubscriptionRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<void> startTrialSubscription(
      State state, String subscriptionType) async {
    final insideContext = state.context;
    final notificationProvider = insideContext.read<NotificationProvider>();

    final nonExpiredSubscriptionResponse = await _api.subscription
        .getNonExpiredSubscriptionForUserByTypeRequest(subscriptionType);
    final trialSubscriptionResponse = await _api.subscription
        .getUsedTrialSubscriptionForUserByTypeRequest(subscriptionType);

    final nonExpiredSubscriptionData =
        jsonDecode(nonExpiredSubscriptionResponse.body);
    final trialSubscriptionData = jsonDecode(trialSubscriptionResponse.body);

    if (nonExpiredSubscriptionData['data'].length > 0) {
      if (insideContext.mounted) {
        showSnackbar(
            insideContext,
            insideContext
                .tr('__COMPONENTS__.SUBSCRIPTIONS.SUBSCRIPTION_ACTIVE'),
            'warning');
      }
      return;
    }

    if (trialSubscriptionData['data'].length > 0) {
      if (insideContext.mounted) {
        showSnackbar(
            insideContext,
            insideContext.tr(
                '__COMPONENTS__.SUBSCRIPTIONS.TRIAL_SUBSCRIPTION_ALREADY_USED'),
            'warning');
      }
      return;
    }

    if (insideContext.mounted) {
      showPopupDialog(
          insideContext,
          Icons.check_circle_outline_outlined,
          insideContext
              .tr('__COMPONENTS__.SUBSCRIPTIONS.TRIAL_SUBSCRIPTION_ACTIVATED'),
          Colors.green);
    }
    await _api.subscription
        .startTrialSubscriptionForUserByTypeRequest(subscriptionType);
    notificationProvider.fetchNotifications();
  }

  Future<void> startSubscription(
      BuildContext context, String subscriptionType) async {
    final insideContext = context;

    final nonExpiredSubscriptionResponse = await _api.subscription
        .getNonExpiredSubscriptionForUserByTypeRequest(subscriptionType);

    final nonExpiredSubscriptionData =
        jsonDecode(nonExpiredSubscriptionResponse.body);

    if (nonExpiredSubscriptionData['data'].length > 0) {
      if (insideContext.mounted) {
        showSnackbar(
            insideContext,
            insideContext
                .tr('__COMPONENTS__.SUBSCRIPTIONS.SUBSCRIPTION_ACTIVE'),
            'warning');
      }
      return;
    }

    final checkoutSessionResponse =
        await _api.subscription.createCheckoutSessionRequest(subscriptionType);

    final checkoutSessionData = jsonDecode(checkoutSessionResponse.body);
    final checkoutUrl = checkoutSessionData['url'];

    await _api.subscription.redirectToCheckout(checkoutUrl);
  }

  cancelSubscription(BuildContext context, String subscriptionID) async {
    final insideContext = context;
    final cancelResponse = await showConfirmationDialog(
        context: context,
        title: context.tr('__ACTION_TEXT__.SUBSCRIPTIONS.CANCEL_SUBSCRIPTION'),
        message:
            context.tr('__ACTION_TEXT__.SUBSCRIPTIONS.CANCEL_SUBSCRIPTION_MSG'),
        cancelButton: context.tr('__ACTION_TEXT__.GENERAL.CANCEL'),
        confirmButton: context
            .tr('__ACTION_TEXT__.SUBSCRIPTIONS.CANCEL_SUBSCRIPTION_BTN'));

    if (!cancelResponse) {
      return;
    }

    await _api.subscription.cancelSubscriptionRequest(subscriptionID);

    if (insideContext.mounted) {
      showSnackbar(
          insideContext,
          insideContext.tr(
              '__COMPONENTS__.SUBSCRIPTIONS.SUBSCRIPTION_CANCELLED_SUCCESSFULLY'),
          'warning');
    }
  }

  Future<bool> activatePremiumCode(BuildContext context) async {
    final WizardService wizardService = WizardService();

    wizardService.allowSave(() {
      final codeLength = wizardService.getValue('code').toString().length;
      if (codeLength > 15) {
        showSnackbar(
            repoContext,
            '__ACTION_TEXT__.SUBSCRIPTIONS.PREMIUM_CODE_TOO_LONG'.tr(),
            'warning');
        return false;
      }
      return true;
    });

    await wizardService.create(context, 'usePremiumCode');

    final wizardDestroyed = await wizardService.destroy();

    if (!wizardDestroyed.save) {
      return false;
    }

    final String code = wizardDestroyed.savedFields['code'];

    final response =
        await _api.subscription.usePremiumCode(code.toUpperCase().trim());

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (!data['data']) {
        if (data['message'] != '') {
          showSnackbar(context, context.tr(data['message']), 'warning');
        } else {
          showSnackbar(
              context,
              '__ACTION_TEXT__.SUBSCRIPTIONS.PREMIUM_CODE_INVALID'.tr(),
              'warning');
        }
        return false;
      }
      showPopupDialog(
          context,
          Icons.check_circle_outline_outlined,
          context.tr('__ACTION_TEXT__.SUBSCRIPTIONS.PREMIUM_CODE_ACTIVATED'),
          Colors.green);
    }

    return true;
  }

  Future<Map<String, bool>> getUserSubsriptions() async {
    final response = await _api.subscription.getSubscriptionsRequest();
    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final Map<String, bool> subscriptions = {};
      body['data'][0]
          .keys
          .forEach((key) => subscriptions[key] = body['data'][0][key]);
      return subscriptions;
    }

    return {};
  }
}
