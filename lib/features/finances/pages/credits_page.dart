import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/credits_repository.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class CreditsPage extends StatefulWidget {
  const CreditsPage({super.key});

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
  ViewService vs = ViewService();

  bool selectionEnabled = false;
  List<String> selectedIds = [];

  bool isLoading = true;
  String? error;

  List<dynamic> credits = [];

  @override
  void initState() {
    super.initState();

    getCredits();
    vs.objID = [];

    isLoading = false;
  }

  Future<void> getCredits() async {
    final response = await FinancesCreditsRepository(context).getCredits();

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        credits = data['data'];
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
                    : financesCredits()));
  }

  financesCredits() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesCredits', onStateChanged: getCredits),
        Container(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.CREDITS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: getCredits,
            child: ListView(
              children: [...credits.map((credit) => creditCard(credit))],
            ),
          ),
        ),
      ],
    );
  }

  Widget creditCard(credit) {
    final String decodedName = utf8.decode(credit['name'].toString().codeUnits);
    final String decodedAccount =
        utf8.decode((credit['account'].toString()).codeUnits);
    String creditInfo = '$decodedName - $decodedAccount';
    final creditID = credit['id'];
    String paymentsLeft = context.tr('__DATAGRIDS__.TITLES.PAYMENTS_LEFT');
    String dayOfPayment = context.tr('__DATAGRIDS__.TITLES.DAY_OF_MONTH');

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          if (!selectionEnabled) {
            context.go('/finances/credits/$creditID');
          }

          if (selectionEnabled) {
            if (vs.objID.contains(creditID)) {
              vs.objID.remove(creditID);
              setState(() {
                selectedIds = vs.objID;
              });
              if (vs.objID.isEmpty) {
                setState(() {
                  selectionEnabled = false;
                });
              }
            } else {
              vs.objID.add(creditID);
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
          if (!vs.objID.contains(creditID)) {
            vs.objID.add(creditID);
          }
        },
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: vs.objID.contains(creditID)
                ? Colors.blue.withAlpha(50)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Container(
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(50))),
                child: Icon(
                  credit['is_paid_for_month'] ? Icons.check : Icons.close,
                  color:
                      credit['is_paid_for_month'] ? Colors.green : Colors.red,
                  size: 40,
                ),
              ),
              SizedBox(
                width: 8,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      creditInfo,
                      softWrap: true,
                    ),
                    Text(
                      '$paymentsLeft - ${credit['payments_left']}, $dayOfPayment - ${credit['day_of_month']}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text(
                      credit['amount'].toString(),
                      style: const TextStyle(fontSize: 14),
                    )
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) async {
                  switch (value) {
                    case 'details':
                      context.go('/finances/credits/details/$creditID');
                      break;
                    case 'delete':
                      final response = await FinancesCreditsRepository(context)
                          .deleteCredit(creditID);

                      if (response) {
                        await getCredits();
                      }
                      break;
                  }
                },
                itemBuilder: (BuildContext context) {
                  List<PopupMenuItem<String>> items = [];

                  items.add(
                    PopupMenuItem<String>(
                      value: 'details',
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline),
                          const SizedBox(width: 8),
                          Text(context.tr('__COMPONENTS__.DATAGRID.DETAIL')),
                        ],
                      ),
                    ),
                  );

                  items.add(
                    PopupMenuItem<String>(
                      value: 'delete',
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
                    ),
                  );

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
