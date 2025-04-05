import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/subscriptions_api.dart';
import 'package:lifie_mobile/data/repositories/finances/account_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:lifie_mobile/core/utils/logger.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  final _logger = AppLogger();

  bool enableDelete = false;
  bool enableDetails = false;
  bool enableEdit = false;

  bool isLoading = true;
  String? error;
  List<dynamic> accounts = [];

  @override
  void initState() {
    super.initState();

    checkSubscriptions();
    getAccounts();

    isLoading = false;
  }

  Future<void> checkSubscriptions() async {
    final response = await SubscriptionsApi().getSubscriptionsRequest();
    var data = json.decode(response.body);
    var subscriptionsData = data['data'][0];
    final bool isFinanceSubscription = subscriptionsData['finances'];

    setState(() {
      enableDelete = isFinanceSubscription;
      enableDetails = isFinanceSubscription;
      enableEdit = isFinanceSubscription;
    });
  }

  Future<void> getAccounts() async {
    final response = await FinancesAccountRepository(context).getAccounts();
    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        accounts = data['data'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : financesAccounts()));
  }

  financesAccounts() {
    return Stack(
      children: [
        Container(
          margin: EdgeInsets.only(top: 88),
          child: ListView(
            children: [...accounts.map((account) => accountCard(account))],
          ),
        ),
        Container(
          padding: const EdgeInsets.only(top: 12, left: 12),
          margin: EdgeInsets.only(top: 45),
          child: Text(context.tr('__DATAGRIDS__.NAMES.ACCOUNTS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Card(
            child: Container(
          padding: EdgeInsets.all(8),
          child: Row(
            spacing: 2,
            children: [
              ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    final response =
                        await FinancesAccountRepository(context).addAccount();
                    if (response) {
                      await getAccounts();
                    }
                  },
                  child: Text(context
                      .tr('__ACTIONS_NAMES__.__FINANCES__.ACTN_ADD_ACCOUNT'))),
            ],
          ),
        ))
      ],
    );
  }

  Widget accountCard(account) {
    final String color = account['color'];
    final List<String> rgb = color.substring(4, color.length - 1).split(', ');

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          final accountID = account['id'];
          if (enableEdit) {
            context.go('/finances/accounts/$accountID');
          }
        },
        child: Container(
          padding: EdgeInsets.all(8),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, int.parse(rgb[0]),
                      int.parse(rgb[1]), int.parse(rgb[2])),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(50))),
                child: const Icon(
                  Icons.attach_money,
                  size: 40,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      utf8.decode(account['name'].toString().codeUnits),
                      style: const TextStyle(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      double.parse(account['state'].toString())
                          .toStringAsFixed(2),
                      style: const TextStyle(fontSize: 14),
                    )
                  ],
                ),
              ),
              if (enableDelete || enableDetails)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) async {
                    switch (value) {
                      case 'details':
                        // Handle details action
                        _logger.info('Details for account: ${account['name']}');
                        break;
                      case 'delete':
                        final response =
                            await FinancesAccountRepository(context)
                                .deleteAccount(account['id']);
                        if (response) {
                          await getAccounts();
                        }
                        break;
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    List<PopupMenuItem<String>> items = [];

                    if (enableDetails) {
                      items.add(
                        PopupMenuItem<String>(
                          value: 'details',
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline),
                              const SizedBox(width: 8),
                              Text(
                                  context.tr('__COMPONENTS__.DATAGRID.DETAIL')),
                            ],
                          ),
                        ),
                      );
                    }

                    if (enableDelete) {
                      items.add(
                        PopupMenuItem<String>(
                          value: 'delete',
                          child: Row(
                            children: [
                              const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              const SizedBox(width: 8),
                              Text(
                                context.tr('__COMPONENTS__.DATAGRID.DELETE'),
                                style: const TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return items;
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
