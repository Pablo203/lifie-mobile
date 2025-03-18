import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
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
            title: Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.MAIN_TITLE'),
                style: TextStyle(fontWeight: FontWeight.w500)),
            children: [
              ListTile(
                title:
                    Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.SUMMARIES')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title:
                    Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.EXPENSES')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title:
                    Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.INCOMES')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text(
                    context.tr('__MENUS_NAMES__.FINANCES_MENU.CATEGORIES')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title:
                    Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.ACCOUNTS')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text(context
                    .tr('__MENUS_NAMES__.FINANCES_MENU.ACCOUNTS_TRANSFERS')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title:
                    Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.BUDGETS')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text(context
                    .tr('__MENUS_NAMES__.FINANCES_MENU.RECCURING_EXPENSES')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title:
                    Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.CREDITS')),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title:
                    Text(context.tr('__MENUS_NAMES__.FINANCES_MENU.SETTINGS')),
                onTap: () {
                  context.go('');
                },
              ),
            ],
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
            title: Text(context.tr('__MENUS_NAMES__.GENERAL.SUBSCRIPTIONS'),
                style: TextStyle(fontWeight: FontWeight.w500)),
            onTap: () {
              context.go('');
            },
          ),
        ],
      ),
    );
  }
}
