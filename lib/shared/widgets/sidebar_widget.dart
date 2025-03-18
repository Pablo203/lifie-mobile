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
            title:
                Text('Finances', style: TextStyle(fontWeight: FontWeight.w500)),
            children: [
              ListTile(
                title: Text('Summaries'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Expenses'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Incomes'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Categories'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Accounts'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Accounts transfers'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Budget'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Reccuring expenses'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Credits'),
                onTap: () {
                  context.go('');
                },
              ),
              ListTile(
                title: Text('Settings'),
                onTap: () {
                  context.go('');
                },
              ),
            ],
          ),
          ListTile(
            leading: Icon(Icons.person_outline),
            title: const Text('Profile',
                style: TextStyle(fontWeight: FontWeight.w500)),
            onTap: () {
              context.go('/user-profile');
            },
          ),
          ListTile(
            leading: Icon(Icons.credit_card),
            title: const Text('Subscriptions',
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
