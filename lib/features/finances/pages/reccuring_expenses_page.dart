import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/reccuring_expenses_repository.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class ReccuringExpensesPage extends StatefulWidget {
  const ReccuringExpensesPage({super.key});

  @override
  State<ReccuringExpensesPage> createState() => _ReccuringExpensesPageState();
}

class _ReccuringExpensesPageState extends State<ReccuringExpensesPage> {
  List<dynamic> reccuringExpenses = [];

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    getReccuringExpenses();
    isLoading = false;
  }

  Future<void> getReccuringExpenses() async {
    final response = await FinancesReccuringExpensesRepository(context)
        .getReccuringExpenses();

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        reccuringExpenses = data['data'];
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
                    : financesReccuringExpenses()));
  }

  financesReccuringExpenses() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesReccuringExpenses',
            onStateChanged: getReccuringExpenses),
        Container(
          padding: const EdgeInsets.only(left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.RECCURING_EXPENSES'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: getReccuringExpenses,
            child: ListView(
              children: [
                ...reccuringExpenses.map((reccuringExpense) =>
                    reccuringExpenseCard(reccuringExpense))
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget reccuringExpenseCard(reccuringExpense) {
    final name = utf8.decode(reccuringExpense['name'].toString().codeUnits);
    final amount =
        double.parse(reccuringExpense['amount'].toString()).toStringAsFixed(2);
    final category =
        utf8.decode(reccuringExpense['category'].toString().codeUnits);
    final dayOfMonth = reccuringExpense['day_of_month'].toString();

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          final reccuringExpenseID = reccuringExpense['id'];
          context.go('/finances/reccuring-expenses/$reccuringExpenseID');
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
                  reccuringExpense['is_active'] ? Icons.check : Icons.close,
                  color:
                      reccuringExpense['is_active'] ? Colors.green : Colors.red,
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
                      '$amount - ${context.tr('__COMPONENTS__.FINANCES.RECCURING_EXPENSES.DAY_OF_CHARGE')}: $dayOfMonth',
                      style: const TextStyle(fontSize: 14),
                    )
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final response =
                      await FinancesReccuringExpensesRepository(context)
                          .deleteReccuringExpense(reccuringExpense['id']);

                  if (response) {
                    await getReccuringExpenses();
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
