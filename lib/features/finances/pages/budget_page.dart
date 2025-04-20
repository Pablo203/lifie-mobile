import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/budget_repository.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:percent_indicator/percent_indicator.dart';

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});

  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  bool isLoading = true;
  String? error;

  List<dynamic> budgets = [];

  @override
  void initState() {
    super.initState();
    getBudgets();
    isLoading = false;
  }

  Future<void> getBudgets() async {
    final response = await FinancesBudgetRepository(context).getBudgets();

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        budgets = data['data'];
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
                    : financesBudget()));
  }

  financesBudget() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesBudgets', onStateChanged: getBudgets),
        Container(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.BUDGETS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: getBudgets,
            child: ListView(
              children: [...budgets.map((budget) => budgetCard(budget))],
            ),
          ),
        ),
      ],
    );
  }

  Widget budgetCard(budget) {
    final percent = budget['progress'] / 100;
    final budgetID = budget['id'];
    MaterialColor color;

    if (percent >= 1.0) {
      color = Colors.red;
    } else if (percent >= 0.66) {
      color = Colors.amber;
    } else if (percent >= 0.33) {
      color = Colors.blue;
    } else {
      color = Colors.green;
    }

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          context.go('/finances/budgets/$budgetID');
        },
        child: Container(
          padding: EdgeInsets.all(8),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: CircularPercentIndicator(
                  radius: 30.0,
                  lineWidth: 5.0,
                  percent: percent > 1.0 ? 1.0 : percent,
                  center: Text(budget['progress'].toString()),
                  progressColor: color,
                ),
              ),
              SizedBox(
                width: 10,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      utf8.decode(budget['category'].toString().codeUnits),
                      style: const TextStyle(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      double.parse(budget['amount'].toString())
                          .toStringAsFixed(2),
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
                      context.go('/finances/budgets/details/$budgetID');
                      break;
                    case 'delete':
                      final response = await FinancesBudgetRepository(context)
                          .deleteBudget(budgetID);
                      if (response) {
                        await getBudgets();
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
