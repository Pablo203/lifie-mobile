import 'dart:convert';
import 'package:flutter/material.dart';

class DetailsCategoryExpensesList extends StatefulWidget {
  final String? totalExpenses;
  final List<dynamic> expenses;

  const DetailsCategoryExpensesList(
      {Key? key, this.totalExpenses, this.expenses = const []})
      : super(key: key);

  @override
  State<DetailsCategoryExpensesList> createState() =>
      _DetailsCategoryExpensesListState();
}

class _DetailsCategoryExpensesListState
    extends State<DetailsCategoryExpensesList> {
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
    List<Widget> expensesRows = [];

    for (final expense in widget.expenses) {
      print(expense);
      final listTileElement = Column(
        children: [
          Text(utf8.decode(expense['description'].toString().codeUnits)),
          Text(utf8.decode(expense['amount'].toString().codeUnits))
        ],
      );

      expensesRows.add(listTileElement);
    }
    return expensesRows;
  }
}
