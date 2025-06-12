import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/reccuring_incomes_repository.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class ReccuringIncomesPage extends StatefulWidget {
  const ReccuringIncomesPage({super.key});

  @override
  State<ReccuringIncomesPage> createState() => _ReccuringIncomesPageState();
}

class _ReccuringIncomesPageState extends State<ReccuringIncomesPage> {
  List<dynamic> reccuringIncomes = [];

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    getReccuringIncomes();
    isLoading = false;
  }

  Future<void> getReccuringIncomes() async {
    final response =
        await FinancesReccuringIncomesRepository(context).getReccuringIncomes();

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        reccuringIncomes = data['data'];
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
                    : financesReccuringIncomes()));
  }

  financesReccuringIncomes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesReccuringIncomes',
            onStateChanged: getReccuringIncomes),
        Container(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.RECCURING_EXPENSES'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: getReccuringIncomes,
            child: ListView(
              children: [
                ...reccuringIncomes.map(
                    (reccuringIncome) => reccuringIncomeCard(reccuringIncome))
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget reccuringIncomeCard(reccuringIncome) {
    final name = utf8.decode(reccuringIncome['name'].toString().codeUnits);
    final amount =
        double.parse(reccuringIncome['amount'].toString()).toStringAsFixed(2);
    final category =
        utf8.decode(reccuringIncome['category'].toString().codeUnits);
    final dayOfMonth = reccuringIncome['day_of_month'].toString();

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          final reccuringIncomeID = reccuringIncome['id'];
          context.go('/finances/reccuring-incomes/$reccuringIncomeID');
        },
        child: Container(
          padding: EdgeInsets.all(8),
          child: Row(
            children: [
              Container(
                margin: EdgeInsets.only(right: 8),
                decoration: const BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(50))),
                child: Icon(
                  reccuringIncome['is_active'] ? Icons.check : Icons.close,
                  color:
                      reccuringIncome['is_active'] ? Colors.green : Colors.red,
                  size: 40,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$name - $category',
                      style: const TextStyle(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$amount - ${context.tr('__COMPONENTS__.FINANCES.RECCURING_INCOMES.DAY_OF_DEPOSIT')} $dayOfMonth',
                      style: const TextStyle(fontSize: 14),
                    )
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final response =
                      await FinancesReccuringIncomesRepository(context)
                          .deleteReccuringIncome(reccuringIncome['id']);

                  if (response) {
                    await getReccuringIncomes();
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
        ),
      ),
    );
  }
}
