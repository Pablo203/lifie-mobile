import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/subscription_repository.dart';
import 'package:lifie_mobile/shared/config/action_config.dart';
import 'package:lifie_mobile/shared/models/action.dart';
import 'package:lifie_mobile/shared/services/action_service.dart';

class ActionBarWidget extends StatefulWidget {
  final String viewName;
  final Function()? onStateChanged;

  const ActionBarWidget(
      {super.key, required this.viewName, this.onStateChanged});

  @override
  State<ActionBarWidget> createState() => _ActionBarWidgetState();
}

class _ActionBarWidgetState extends State<ActionBarWidget> {
  List<ViewAction> actions = [];
  late ActionService actionService;

  @override
  void initState() {
    super.initState();
    actionService =
        ActionService(context, onStateChanged: widget.onStateChanged);
    getActions();
  }

  Future<void> getActions() async {
    final config = actionConfig[widget.viewName];
    final subscriptions =
        await SubscriptionRepository(context).getUserSubsriptions();

    for (final action in config!['actions']!) {
      final subscriptionRequired = action['subscriptionRequired'] as bool;
      final subscriptionTypeRequired =
          action['subscriptionTypeRequired'].toString();

      if (subscriptionRequired) {
        if (!(subscriptions[subscriptionTypeRequired] as bool)) {
          continue;
        }
      }

      actions.add(ViewAction(
          displayName: action['displayName'] as String,
          actionName: action['actionName'] as String,
          buttonClass: action['buttonClass'] as String));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return Container();

    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: actions.map((action) {
            MaterialColor color = Colors.green;
            if (action.buttonClass == 'btn-success') {
              color = Colors.green;
            } else if (action.buttonClass == 'btn-primary') {
              color = Colors.blue;
            }

            return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(120, 36),
                ),
                onPressed: () async {
                  await actionService.runAction(action.actionName);
                },
                child: Text(context.tr(action.displayName)));
          }).toList(),
        ),
      ),
    );
  }
}
