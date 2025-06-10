import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/subscriptions_api.dart';
import 'package:lifie_mobile/data/repositories/finances/account_repository.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  ViewService vs = ViewService();
  bool enableDelete = false;
  bool enableDetails = false;
  bool enableEdit = false;

  bool selectionEnabled = false;

  bool isLoading = true;
  String? error;
  List<dynamic> accounts = [];
  List<String> selectedIds = [];

  @override
  void initState() {
    super.initState();

    checkSubscriptions();
    getAccounts();
    vs.objID = [];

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesAccounts', onStateChanged: getAccounts),
        Container(
          padding: const EdgeInsets.only(top: 8, left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.ACCOUNTS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: getAccounts,
            child: ListView(
              children: [...accounts.map((account) => accountCard(account))],
            ),
          ),
        ),
      ],
    );
  }

  Widget accountCard(account) {
    print(account);
    final String color = account['color'];
    final List<String> rgb = color.substring(4, color.length - 1).split(', ');
    final String accountID = account['id'];

    String currencySymbol =
        utf8.decode(account['currencySymbol'].toString().codeUnits);

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          if (enableEdit && !selectionEnabled) {
            context.go('/finances/accounts/$accountID');
          }

          if (selectionEnabled) {
            if (vs.objID.contains(accountID)) {
              vs.objID.remove(accountID);
              setState(() {
                selectedIds = vs.objID;
              });
              if (vs.objID.isEmpty) {
                setState(() {
                  selectionEnabled = false;
                });
              }
            } else {
              vs.objID.add(accountID);
              setState(() {
                selectedIds = vs.objID;
              });
            }
          }
        },
        onLongPress: () {
          setState(() {
            selectionEnabled = true;
          });
          if (!vs.objID.contains(accountID)) {
            vs.objID.add(accountID);
          }
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: vs.objID.contains(accountID)
                ? Colors.blue.withAlpha(50)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 64,
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, int.parse(rgb[0]),
                      int.parse(rgb[1]), int.parse(rgb[2])),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                  padding: EdgeInsets.only(left: 8, right: 8),
                  decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(50))),
                  child: Text(currencySymbol,
                      style: TextStyle(
                          fontSize: 32, fontWeight: FontWeight.w500))),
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
                    Row(
                      children: [
                        Text(context.tr(
                            '__COMPONENTS__.FINANCES.ACCOUNTS.EXCLUDED_FROM_BALANCE')),
                        Icon(
                          account['exclude_from_total_balance']
                              ? Icons.check
                              : Icons.close,
                          color: account['exclude_from_total_balance']
                              ? Colors.green
                              : Colors.red,
                          size: 20,
                        )
                      ],
                    ),
                    Text(
                      '${double.parse(account['state'].toString()).toStringAsFixed(2)} ${utf8.decode(account['currencySymbol'].codeUnits)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              if (enableDelete || enableDetails)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) async {
                    switch (value) {
                      case 'details':
                        context.go('/finances/accounts/details/$accountID');
                        break;
                      case 'delete':
                        final response =
                            await FinancesAccountRepository(context)
                                .deleteAccount(accountID);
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
