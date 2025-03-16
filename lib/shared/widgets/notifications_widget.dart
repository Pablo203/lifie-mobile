import 'package:flutter/material.dart';

class NotificationsWidget extends StatefulWidget {
  const NotificationsWidget({super.key});

  @override
  State<NotificationsWidget> createState() => _NotificationsWidgetState();
}

class _NotificationsWidgetState extends State<NotificationsWidget> {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      position: PopupMenuPosition.under,
      onSelected: (String selectedFlag) {},
      itemBuilder: (BuildContext context) {
        return [
          PopupMenuItem<String>(
              padding: EdgeInsets.only(left: 9),
              value: 'my-profile',
              child: Container(
                padding: EdgeInsets.all(5),
                child: Text(
                  'No new notifications',
                  textAlign: TextAlign.center,
                ),
              )),
          PopupMenuDivider(),
          PopupMenuItem<String>(
              padding: EdgeInsets.only(left: 9),
              value: 'my-profile',
              child: Container(
                padding: EdgeInsets.all(5),
                child: Text(
                  'Show all notifications',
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
