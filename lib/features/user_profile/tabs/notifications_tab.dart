import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/user_profile_repository.dart';

class NotificationsTab extends StatefulWidget {
  const NotificationsTab({super.key});

  @override
  State<NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<NotificationsTab> {
  List<Widget> userNotifications = [];

  @override
  void initState() {
    super.initState();
    fetchNotifications(context);
  }

  String formatDate(String isoString) {
    DateTime parsedDate = DateTime.parse(isoString);
    String formattedDate = DateFormat('yyyy-MM-dd').format(parsedDate);
    return formattedDate;
  }

  Future<void> fetchNotifications(BuildContext context) async {
    final notifications =
        await UserProfileRepository(context).getNotifications();

    final List<Widget> fetchedNotifications = [];
    if (context.mounted) {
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

        fetchedNotifications.add(Padding(
            padding: const EdgeInsets.all(0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  alignment: Alignment.center,
                  child: SizedBox(width: 50, child: notificationIcon),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    context.tr(notification['message']) +
                        notification['extra_info'],
                    softWrap: true,
                  ),
                ),
                SizedBox(
                  width: 85,
                  child: Text(
                    formatDate(notification['date']),
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            )));
        fetchedNotifications.add(Divider());
      }
    }

    setState(() {
      userNotifications = fetchedNotifications;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: Stack(
        children: [
          Container(
            margin: EdgeInsets.only(top: 40),
            child: ListView(
              children: [Divider(), ...userNotifications],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              alignment: Alignment.topLeft,
              color: Theme.of(context).scaffoldBackgroundColor,
              height: 20,
              child:
                  Text(context.tr('__COMPONENTS__.USER_PROFILE.NOTIFICATIONS')),
            ),
          ),
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: Container(
              alignment: Alignment.topLeft,
              color: Theme.of(context).scaffoldBackgroundColor,
              height: 30,
              child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        alignment: Alignment.center,
                        child: SizedBox(
                            width: 50,
                            child: Text(
                                context.tr('__SCROLL_TABLES__.TITLES.TYPE'),
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.bold))),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                            context.tr('__SCROLL_TABLES__.TITLES.MESSAGE'),
                            softWrap: true,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      SizedBox(
                        width: 85,
                        child: Text(context.tr('__SCROLL_TABLES__.TITLES.DATE'),
                            textAlign: TextAlign.left,
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
