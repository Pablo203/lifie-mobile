import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/expenses_repository.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';

class FinancesExpensesList extends StatefulWidget {
  final Future<void> Function() refreshMethod;
  final DateTime? startDate;
  final DateTime? endDate;
  final String accountName;

  const FinancesExpensesList(
      {Key? key,
      this.refreshMethod = _defaultRefreshMethod,
      this.startDate,
      this.endDate,
      this.accountName = ''})
      : super(key: key);

  static Future<void> _defaultRefreshMethod() async {}

  @override
  State<FinancesExpensesList> createState() => _FinancesExpensesListState();
}

class _FinancesExpensesListState extends State<FinancesExpensesList> {
  final ViewService vs = ViewService();
  bool selectionEnabled = false;
  List<String> selectedIds = [];
  bool deletedExpense = false;

  List<dynamic> expenses = [];
  List<String> expensesCategories = [];
  double totalExpenses = 0;
  Map<String, String> categoryColor = {};

  @override
  void initState() {
    super.initState();

    getExpenses();

    selectionEnabled = vs.objID.isNotEmpty;
    selectedIds = vs.objID;
  }

  Future<void> getExpenses() async {
    final response = await FinancesExpensesRepository(context)
        .getExpensesInformations(widget.startDate, widget.endDate,
            utf8.decode(widget.accountName.codeUnits));

    setState(() {
      expenses = response.expenses;
      expensesCategories = response.expensesCategories;
      totalExpenses = response.totalExpenses;
      categoryColor = response.categoryColor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ListView(
          children: [
            SizedBox(
              height: 16,
            ),
            InkWell(
              onTap: () async {
                Navigator.pop(context);
                await widget.refreshMethod();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu),
                  SizedBox(
                    height: 50,
                    width: 150,
                    child: Container(
                      margin: EdgeInsets.all(8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.lightGreen),
                      child: Text(totalExpenses.toStringAsFixed(2),
                          style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  Icon(Icons.menu),
                ],
              ),
            ),
            actions(context),
            ...getExpensesList(context)
          ],
        ),
      ),
    );
  }

  Widget actions(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      child: Row(
          spacing: 8,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(120, 36),
                ),
                onPressed: () async {
                  await FinancesExpensesRepository(context)
                      .changeExpenseCategory();
                  await getExpenses();
                },
                child: Text(context.tr(
                    '__ACTIONS_NAMES__.__FINANCES__.ACTN_CHANGE_EXPENSE_CATEGORY'))),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(120, 36),
                ),
                onPressed: () async {
                  await FinancesExpensesRepository(context)
                      .changeExpenseAccount();
                  await getExpenses();
                },
                child: Text(context.tr(
                    '__ACTIONS_NAMES__.__FINANCES__.ACTN_CHANGE_EXPENSE_ACCOUNT')))
          ]),
    );
  }

  List<Widget> getExpensesList(BuildContext context) {
    final Map<String, List<Widget>> categoryExpenses = {};
    final Map<String, double> categoryTotalExpenses = {};

    for (final expense in expenses) {
      double numberAmount = 0;
      String stringAmount = expense['amount'].toString();
      if (stringAmount.contains((' '))) {
        numberAmount = double.tryParse(stringAmount.split(' ')[0])!;
      } else {
        numberAmount = double.tryParse(stringAmount)!;
      }

      final expenseID = expense['id'];
      final listTileElement = ListTile(
        tileColor: vs.objID.contains(expenseID)
            ? Colors.blue.withAlpha(50)
            : Colors.transparent,
        onTap: () {
          if (!selectionEnabled) {
            context.go('/finances/expenses/$expenseID');
          } else {
            if (vs.objID.contains(expenseID)) {
              vs.objID.remove(expenseID);
              setState(() {
                selectedIds = vs.objID;
              });
              if (vs.objID.isEmpty) {
                setState(() {
                  selectionEnabled = false;
                });
              }
            } else {
              vs.objID.add(expenseID);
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
          if (!vs.objID.contains(expenseID)) {
            vs.objID.add(expenseID);
          }
        },
        title: Row(
          children: [
            Text(
              utf8.decode(expense['description'].toString().codeUnits),
              style: TextStyle(fontSize: 16),
            ),
            Text('  ${expense['date']}', style: TextStyle(fontSize: 12))
          ],
        ),
        subtitle: Text(utf8.decode(expense['amount'].toString().codeUnits)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () async {
            final response = await FinancesExpensesRepository(context)
                .deleteExpense(expenseID);

            if (response) {
              setState(() {
                deletedExpense = true;
              });
              await getExpenses();
            }
          },
        ),
      );

      if (categoryExpenses.containsKey(expense['category'])) {
        categoryExpenses[expense['category']]?.add(listTileElement);
        categoryTotalExpenses[expense['category']] =
            categoryTotalExpenses[expense['category']]! + numberAmount;
      } else {
        categoryExpenses[expense['category']] = [listTileElement];
        categoryTotalExpenses[expense['category']] = numberAmount;
      }
    }

    final List<Widget> categoriesExpenses = [];

    for (final category in expensesCategories) {
      final String color = categoryColor[category] as String;
      final List<String> rgb = color.substring(4, color.length - 1).split(', ');

      categoriesExpenses.add(ExpansionTile(
          title: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                margin: EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, int.parse(rgb[0]),
                      int.parse(rgb[1]), int.parse(rgb[2])),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${utf8.decode(category.toString().codeUnits)} - ${categoryTotalExpenses[category]!.toStringAsFixed(2)}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          children: categoryExpenses[category]!));
    }
    return categoriesExpenses;
  }
}
