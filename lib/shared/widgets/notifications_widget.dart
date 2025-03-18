import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationsWidget extends StatefulWidget {
  const NotificationsWidget({super.key});

  @override
  State<NotificationsWidget> createState() => _NotificationsWidgetState();
}

class _NotificationsWidgetState extends State<NotificationsWidget> {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: context.tr('__COMPONENTS__.NOTIFICATIONS.TOOLTIP'),
      position: PopupMenuPosition.under,
      onSelected: (String value) {
        if (value != '') {
          context.go(value);
        }
      },
      itemBuilder: (BuildContext context) {
        return [
          PopupMenuItem<String>(
              padding: EdgeInsets.only(left: 9),
              value: '',
              child: Container(
                padding: EdgeInsets.all(5),
                child: Text(
                  context
                      .tr('__COMPONENTS__.NOTIFICATIONS.NO_NEW_NOTIFICATIONS'),
                  textAlign: TextAlign.center,
                ),
              )),
          PopupMenuDivider(),
          PopupMenuItem<String>(
              padding: EdgeInsets.only(left: 9),
              value: '/user-profile',
              child: Container(
                padding: EdgeInsets.all(5),
                child: Text(
                  context.tr(
                      '__COMPONENTS__.NOTIFICATIONS.SHOW_ALL_NOTIFICATIONS'),
                  textAlign: TextAlign.center,
                ),
              )),
        ];
      },
      child: Container(
        margin: const EdgeInsets.all(10),
        child: Icon(Icons.notifications_none),
      ),
    );
  }
}
