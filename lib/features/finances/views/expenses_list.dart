import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/expenses_repository.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';

class FinancesExpensesList extends StatefulWidget {
  final Future<void> Function() refreshMethod;
  final String? totalExpenses;
  final List<dynamic> expenses;
  final List<String> expensesCategories;
  final Map<String, String> categoryColor;

  const FinancesExpensesList(
      {Key? key,
      this.refreshMethod = _defaultRefreshMethod,
      this.totalExpenses,
      this.expenses = const [],
      this.expensesCategories = const [],
      this.categoryColor = const {}})
      : super(key: key);

  static Future<void> _defaultRefreshMethod() async {}

  @override
  State<FinancesExpensesList> createState() => _FinancesExpensesListState();
}

class _FinancesExpensesListState extends State<FinancesExpensesList> {
  final ViewService vs = ViewService();
  bool selectionEnabled = false;
  List<String> selectedIds = [];

  @override
  void initState() {
    super.initState();

    selectionEnabled = vs.objID.isNotEmpty;
    selectedIds = vs.objID;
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
              onTap: () {
                Navigator.pop(context);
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
                      child: Text(widget.totalExpenses!,
                          style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  Icon(Icons.menu),
                ],
              ),
            ),
            ...getExpensesList(context)
          ],
        ),
      ),
    );
  }

  List<Widget> getExpensesList(BuildContext context) {
    final Map<String, List<Widget>> categoryExpenses = {};
    final Map<String, double> categoryTotalExpenses = {};

    for (final expense in widget.expenses) {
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
        title: Text(utf8.decode(expense['description'].toString().codeUnits)),
        subtitle: Text(utf8.decode(expense['amount'].toString().codeUnits)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () async {
            final response = await FinancesExpensesRepository(context)
                .deleteExpense(expenseID);

            if (response) {
              await widget.refreshMethod();
              if (context.mounted) {
                Navigator.pop(context);
              }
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
    print(categoryTotalExpenses);

    for (final category in widget.expensesCategories) {
      final String color = widget.categoryColor[category] as String;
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
                      utf8.decode(category.toString().codeUnits),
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
