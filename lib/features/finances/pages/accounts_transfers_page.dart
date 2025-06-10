import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/accounts_transfer_repository.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class AccountsTransfersPage extends StatefulWidget {
  const AccountsTransfersPage({super.key});

  @override
  State<AccountsTransfersPage> createState() => _AccountsTransfersPageState();
}

class _AccountsTransfersPageState extends State<AccountsTransfersPage> {
  bool isLoading = true;
  String? error;
  DateTime? startDate;
  DateTime? endDate;

  List<dynamic> accountsTransfers = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);
    getAccountsTransfers();
    isLoading = false;
  }

  Future<void> getAccountsTransfers() async {
    final response = await FinancesAccountsTransferRepository(context)
        .getAccountsTransfers(startDate, endDate);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        accountsTransfers = data['data'];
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
                    : financesAccountsTransfers()));
  }

  financesAccountsTransfers() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesAccountsTransfers',
            onStateChanged: getAccountsTransfers),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios),
              onPressed: () async {
                setState(() {
                  final currentStartMonth =
                      startDate?.month ?? DateTime.now().month;
                  final currentStartYear =
                      startDate?.year ?? DateTime.now().year;
                  startDate =
                      DateTime(currentStartYear, currentStartMonth - 1, 1);
                  endDate = DateTime(currentStartYear, currentStartMonth, 0);
                });
                await getAccountsTransfers();
              },
            ),
            TextButton(
              onPressed: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: startDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null) {
                  setState(() {
                    startDate = picked;
                    if (endDate != null && picked.isAfter(endDate!)) {
                      endDate = picked;
                    }
                  });
                }
                await getAccountsTransfers();
              },
              child: Text(
                '${startDate?.day}/${startDate?.month}/${startDate?.year}',
              ),
            ),
            Text(' - '),
            TextButton(
              onPressed: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: endDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null) {
                  setState(() {
                    endDate = picked;
                    if (startDate != null && picked.isBefore(startDate!)) {
                      startDate = picked;
                    }
                  });
                  await getAccountsTransfers();
                }
              },
              child: Text(
                '${endDate?.day}/${endDate?.month}/${endDate?.year}',
              ),
            ),
            IconButton(
              icon: Icon(Icons.arrow_forward_ios),
              onPressed: () async {
                setState(() {
                  final currentStartMonth =
                      startDate?.month ?? DateTime.now().month;
                  final currentStartYear =
                      startDate?.year ?? DateTime.now().year;
                  startDate =
                      DateTime(currentStartYear, currentStartMonth + 1, 1);
                  endDate =
                      DateTime(currentStartYear, currentStartMonth + 2, 0);
                });

                await getAccountsTransfers();
              },
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.ACCOUNTS_TRANSFERS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: getAccountsTransfers,
            child: ListView(
              children: [
                ...accountsTransfers.map((accountsTransfer) =>
                    accountsTransferCard(accountsTransfer))
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget accountsTransferCard(accountsTransfer) {
    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          final accountsTransferID = accountsTransfer['id'];
          context.go('/finances/accounts-transfers/$accountsTransferID');
        },
        child: Container(
          padding: EdgeInsets.all(8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    accountsTransfer['date_of_transfer'],
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8)
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                      child: accountsTransfer['amount_to'].toStringAsFixed(2) ==
                              '0.00'
                          ? Center(
                              child: Text(
                                '${accountsTransfer['amount_from'].toStringAsFixed(2)} ${accountsTransfer['from_account_currency'] != null ? utf8.decode(accountsTransfer['from_account_currency'].codeUnits) : ''}',
                                style: const TextStyle(fontSize: 14),
                              ),
                            )
                          : Column(
                              spacing: 12,
                              children: [
                                Text(
                                  '${accountsTransfer['amount_from'].toStringAsFixed(2)} ${accountsTransfer['from_account_currency'] != null ? utf8.decode(accountsTransfer['from_account_currency'].codeUnits) : ''}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                Text(
                                  '${accountsTransfer['amount_to'].toStringAsFixed(2)} ${accountsTransfer['to_account_currency'] != null ? utf8.decode(accountsTransfer['to_account_currency'].codeUnits) : ''}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            )),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(left: 8, right: 8),
                      child: Column(
                        children: [
                          Text(
                            utf8.decode(accountsTransfer['from_account']
                                .toString()
                                .codeUnits),
                            style: const TextStyle(fontSize: 16),
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          Icon(Icons.arrow_downward),
                          Text(
                            utf8.decode(accountsTransfer['to_account']
                                .toString()
                                .codeUnits),
                            style: const TextStyle(fontSize: 16),
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      final response =
                          await FinancesAccountsTransferRepository(context)
                              .deleteAccountsTransfer(accountsTransfer['id']);

                      if (response) {
                        await getAccountsTransfers();
                      }
                    },
                    child: Row(
                      children: [
                        const Icon(Icons.delete_outline, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          context.tr('__COMPONENTS__.DATAGRID.DELETE'),
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
