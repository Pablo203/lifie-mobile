import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/data/providers/notifications_provider.dart';
import 'package:provider/provider.dart';

class NotificationsWidget extends StatefulWidget {
  const NotificationsWidget({super.key});

  @override
  State<NotificationsWidget> createState() => _NotificationsWidgetState();
}

class _NotificationsWidgetState extends State<NotificationsWidget> {
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<NotificationProvider>();
      provider.fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final notificationService = context.watch<NotificationProvider>();
    final notifications = notificationService.notifications;

    Widget buttonIcon = Icon(Icons.notifications_none);

    if (notifications.isNotEmpty) {
      buttonIcon = Badge.count(
        backgroundColor: const Color.fromARGB(255, 13, 110, 253),
        textColor: Colors.white,
        count: notifications.length,
        child: Icon(Icons.notifications),
      );
    }

    List<PopupMenuItem<String>> notificationsList = [];

    if (notifications.isEmpty) {
      notificationsList.add(PopupMenuItem<String>(
          padding: EdgeInsets.only(left: 9),
          value: '',
          child: Container(
            padding: EdgeInsets.all(5),
            child: Text(
              context.tr('__COMPONENTS__.NOTIFICATIONS.NO_NEW_NOTIFICATIONS'),
              textAlign: TextAlign.center,
            ),
          )));
    } else {
      for (final notification in notifications) {
        Icon notificationIcon = Icon(Icons.check_circle_outline_outlined);

        if (notification['type'] == 'success') {
          notificationIcon =
              Icon(Icons.check_circle_outline_outlined, color: Colors.green);
        } else if (notification['type'] == 'warning') {
          notificationIcon =
              Icon(Icons.warning_amber_outlined, color: Colors.amber);
        } else if (notification['type'] == 'danger') {
          notificationIcon = Icon(Icons.dangerous_outlined, color: Colors.red);
        } else if (notification['type'] == 'info') {
          notificationIcon = Icon(Icons.info_outline, color: Colors.blue);
        }

        String notificationMessage = context.tr(notification['message']!);

        if (notification['extraInfo'] != null) {
          notificationMessage += notification['extraInfo']!;
        }

        notificationsList.add(PopupMenuItem<String>(
            value: '',
            child: Container(
              padding: EdgeInsets.all(5),
              child: Row(
                children: [
                  Container(
                    alignment: Alignment.center,
                    child: SizedBox(
                        width: 24, height: 24, child: notificationIcon),
                  ),
                  SizedBox(
                    width: 16,
                  ),
                  Expanded(
                    flex: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.tr(notification['title']!),
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          notificationMessage,
                          softWrap: true,
                        )
                      ],
                    ),
                  ),
                ],
              ),
            )));
      }
    }

    return PopupMenuButton<String>(
      tooltip: context.tr('__COMPONENTS__.NOTIFICATIONS.TOOLTIP'),
      position: PopupMenuPosition.under,
      onOpened: () async {
        await Api(context: context).userProfile.setNotificationsAsReadRequest();
        setState(() {
          _isOpen = true;
        });
      },
      onSelected: (String value) {
        if (value != '') {
          context.go(value);
        }
      },
      itemBuilder: (BuildContext context) {
        return [
          ...notificationsList,
          PopupMenuDivider(),
          PopupMenuItem<String>(
              value: '/user-profile',
              child: Container(
                padding: EdgeInsets.all(5),
                child: Center(
                  child: Text(
                    context.tr(
                        '__COMPONENTS__.NOTIFICATIONS.SHOW_ALL_NOTIFICATIONS'),
                    textAlign: TextAlign.center,
                  ),
                ),
              )),
        ];
      },
      child: Container(
        margin: const EdgeInsets.all(10),
        child: _isOpen ? Icon(Icons.notifications_none) : buttonIcon,
      ),
    );
  }
}
