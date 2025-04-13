import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FinancesExpensesList extends StatelessWidget {
  final String? totalExpenses;
  final List<dynamic> expenses;
  final List<String> expensesCategories;
  final Map<String, String> categoryColor;

  const FinancesExpensesList(
      {Key? key,
      this.totalExpenses,
      this.expenses = const [],
      this.expensesCategories = const [],
      this.categoryColor = const {}})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ListView(
          children: [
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
                      child:
                          Text(totalExpenses!, style: TextStyle(fontSize: 18)),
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

    for (final expense in expenses) {
      final listTileElement = InkWell(
        onTap: () {
          final expenseID = expense['id'];
          context.go('/finances/expenses/$expenseID');
        },
        child: ListTile(
          title: Text(expense['description']),
          subtitle: Text(expense['amount'].toString()),
        ),
      );

      if (categoryExpenses.containsKey(expense['category'])) {
        categoryExpenses[expense['category']]?.add(listTileElement);
      } else {
        categoryExpenses[expense['category']] = [listTileElement];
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
