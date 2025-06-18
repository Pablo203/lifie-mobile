import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lifie_mobile/core/api/subscriptions_api.dart';
import 'package:lifie_mobile/data/repositories/subscription_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class SubscriptionsPage extends StatefulWidget {
  const SubscriptionsPage({super.key});

  @override
  State<SubscriptionsPage> createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends State<SubscriptionsPage>
    with WidgetsBindingObserver {
  bool refreshView = false;
  bool isLoading = true;
  String? error;

  List<TableRow> tableData = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    getTableData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint("App resumed from Stripe - refreshing data");
      getTableData();
    }
  }

  getTableData() async {
    setState(() {
      tableData = [];
    });

    try {
      final insideContext = context;
      final response =
          await SubscriptionsApi().getSubscriptionsTableDataRequest();

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        if (insideContext.mounted) {
          tableData.add(TableRow(children: [
            Text(insideContext.tr('__COMPONENTS__.SUBSCRIPTIONS.MODULE'),
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text(insideContext.tr('__COMPONENTS__.SUBSCRIPTIONS.EXPIRES'),
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text(insideContext.tr('__COMPONENTS__.SUBSCRIPTIONS.STATUS'),
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text(''),
            Text('')
          ]));
        }

        for (final row in data['data']) {
          final type = row['type'];
          final expires = row['expires'];
          final status = row['status'];
          final subscriptionID = row['subscription_id'];

          Color? buttonColor;

          switch (status) {
            case 'active':
              buttonColor = Colors.green;
              break;
            case 'cancelled':
              buttonColor = Colors.red;
              break;
            case 'trial':
              buttonColor = Colors.amber;
              break;
            case 'promo':
              buttonColor = Colors.blue;
              break;
            default:
              buttonColor = Colors.white;
          }

          if (insideContext.mounted) {
            tableData.add(TableRow(children: [
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.middle,
                child: Text(
                  insideContext.tr("__COMPONENTS__.SUBSCRIPTIONS.TYPES.$type"),
                ),
              ),
              TableCell(
                  verticalAlignment: TableCellVerticalAlignment.middle,
                  child: Text(expires)),
              ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: buttonColor,
                      disabledForegroundColor: Colors.white,
                      padding: EdgeInsets.all(0)),
                  child: Text(insideContext
                      .tr("__COMPONENTS__.SUBSCRIPTIONS.STATUSES.$status"))),
              Text(''),
              ElevatedButton(
                  onPressed: status == 'active'
                      ? () {
                          SubscriptionRepository(context)
                              .cancelSubscription(context, subscriptionID);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          const Color.fromARGB(255, 147, 41, 34),
                      disabledForegroundColor: Colors.white,
                      padding: EdgeInsets.all(0)),
                  child: Text(
                      insideContext.tr('__COMPONENTS__.SUBSCRIPTIONS.CANCEL'))),
            ]));
          }
        }
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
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
                    : subscription()));
  }

  subscription() {
    return ListView(
      children: [
        promoCodeRedeemButton(),
        subscriptionsTable(),
        subscriptionsCards()
      ],
    );
  }

  promoCodeRedeemButton() {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(120, 36),
                ),
                onPressed: () async {
                  final response = await SubscriptionRepository(context)
                      .activatePremiumCode(context);
                  if (response) {
                    await getTableData();
                  }
                },
                child: Text(context.tr(
                    '__ACTIONS_NAMES__.__SUBSCRIPTIONS__.ACTN_USE_PREMIUM_CODE')))
          ],
        ),
      ),
    );
  }

  subscriptionsTable() {
    return Card(
        child: Container(
            margin: EdgeInsets.all(12),
            child: tableData.length == 1
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                          context.tr(
                              '__COMPONENTS__.SUBSCRIPTIONS.NO_ACTIVE_SUBSCRIPTIONS'),
                          style: TextStyle(fontWeight: FontWeight.w600))
                    ],
                  )
                : Table(
                    children: tableData,
                    columnWidths: {
                      0: FlexColumnWidth(3),
                      1: FlexColumnWidth(4),
                      2: FlexColumnWidth(4),
                      3: FlexColumnWidth(1),
                      4: FlexColumnWidth(3),
                    },
                  )));
  }

  subscriptionsCards() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
              'assets/img/subscriptions-imgs/finances_subscription.png'),
          Container(
              margin: EdgeInsets.only(top: 16, left: 16, right: 16),
              child: Text(
                context.tr('__COMPONENTS__.SUBSCRIPTIONS.FINANCES_MODULE'),
                style: TextStyle(fontWeight: FontWeight.bold),
              )),
          Container(
            margin: EdgeInsets.only(top: 8, left: 16, right: 16, bottom: 8),
            child: Text(context
                .tr('__COMPONENTS__.SUBSCRIPTIONS.FINANCE_MODULE_DESCRIPTION')),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                  margin: EdgeInsets.only(bottom: 12),
                  child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white),
                      onPressed: () {
                        showFinanceSubscriptionDetails();
                      },
                      child: Text(context
                          .tr('__COMPONENTS__.SUBSCRIPTIONS.LEARN_MORE'))))
            ],
          )
        ],
      ),
    );
  }

  showFinanceSubscriptionDetails() {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          scrollable: true,
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    context.tr(
                        '__COMPONENTS__.SUBSCRIPTIONS.FINANCES_MODULE_SUBSCRIPTION'),
                    style:
                        TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                Divider(),
                Html(
                  data: context.tr(
                      '__COMPONENTS__.SUBSCRIPTIONS.FINANCE_MODULE_DETAILS'),
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.all(10)),
              onPressed: () async {
                Navigator.of(context).pop();
                await SubscriptionRepository(context)
                    .startTrialSubscription(this, 'finances');

                await getTableData();
              },
              child: Text(
                  context.tr('__COMPONENTS__.SUBSCRIPTIONS.TRIAL_SUBSCRIBE')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.all(10)),
              onPressed: () async {
                Navigator.of(context).pop();
                await SubscriptionRepository(context)
                    .startSubscription(context, 'finances');
                await getTableData();
              },
              child: Text(context.tr('__COMPONENTS__.SUBSCRIPTIONS.SUBSCRIBE')),
            ),
          ],
        );
      },
    );
  }
}
