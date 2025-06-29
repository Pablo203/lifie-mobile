import 'dart:convert';

import 'package:flutter/material.dart';

class DetailsExpensesList extends StatefulWidget {
  final String? totalExpenses;
  final List<dynamic> expenses;
  final List<String> expensesCategories;
  final Map<String, String> categoryColor;

  const DetailsExpensesList(
      {Key? key,
      this.totalExpenses,
      this.expenses = const [],
      this.expensesCategories = const [],
      this.categoryColor = const {}})
      : super(key: key);

  @override
  State<DetailsExpensesList> createState() => _DetailsExpensesListState();
}

class _DetailsExpensesListState extends State<DetailsExpensesList> {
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

    for (final expense in widget.expenses) {
      final listTileElement = ListTile(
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
      );

      if (categoryExpenses.containsKey(expense['category'])) {
        categoryExpenses[expense['category']]?.add(listTileElement);
      } else {
        categoryExpenses[expense['category']] = [listTileElement];
      }
    }

    final List<Widget> categoriesExpenses = [];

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
