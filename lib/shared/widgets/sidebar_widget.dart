import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/subscriptions_api.dart';
import 'package:lifie_mobile/shared/config/sidebar_config.dart';
import 'package:url_launcher/url_launcher.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  List<Widget> financesMenus = [];

  bool financesSubscription = false;

  @override
  void initState() {
    super.initState();
    checkSubscriptions();
  }

  checkSubscriptions() async {
    final response = await SubscriptionsApi().getSubscriptionsRequest();
    var data = json.decode(response.body);
    var subscriptionsData = data['data'][0];

    setState(() {
      financesSubscription = subscriptionsData['finances'];
    });
    setupMenus();
  }

  setupMenus() {
    sidebarConfig['finances']!.forEach((key, value) {
      String name = value['name'].toString();
      String path = value['path'].toString();
      bool requiresSubscription = value['requiresSubscription'] as bool;
      String subscriptionType = value['subscriptionTypeRequired'].toString();

      if (context.mounted) {
        if (!requiresSubscription) {
          financesMenus.add(ListTile(
            title: Text(context.tr(name)),
            onTap: () {
              context.go(path);
            },
          ));
        } else {
          if (subscriptionType == SubscriptionsTypes.finances &&
              financesSubscription) {
            financesMenus.add(ListTile(
              title: Text(context.tr(name)),
              onTap: () {
                context.go(path);
              },
            ));
          }
        }
      }
    });
  }

  void _launchWebsite() async {
    final Uri url = Uri.parse('https://helpdesk.lifie.pl');

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Drawer(
          child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  title: Container(
                      padding: EdgeInsets.all(10),
                      child: Image.asset('assets/img/logo.png')),
                  onTap: () {
                    context.go('/dashboard');
                  },
                ),
                ExpansionTile(
                  leading: Icon(Icons.attach_money),
                  title: Text(
                      context.tr('__MENUS_NAMES__.FINANCES_MENU.MAIN_TITLE'),
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  children: financesMenus,
                ),
                ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text(context.tr('__MENUS_NAMES__.GENERAL.PROFILE'),
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  onTap: () {
                    context.go('/user-profile');
                  },
                ),
                ListTile(
                  leading: Icon(Icons.credit_card),
                  title: Text(
                      context.tr('__MENUS_NAMES__.GENERAL.SUBSCRIPTIONS'),
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  onTap: () {
                    context.go('/subscriptions');
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ListTile(
                leading: Icon(Icons.bug_report_outlined),
                title: Text(context.tr('__MENUS_NAMES__.GENERAL.REPORT_BUG')),
                onTap: () {
                  _launchWebsite();
                },
              ),
            ),
          ),
        ],
      )),
    );
  }
}
