import 'dart:convert';

import 'package:flutter/material.dart';

class DetailsIncomesList extends StatefulWidget {
  final String? totalIncomes;
  final List<dynamic> incomes;
  final List<String> incomesCategories;
  final Map<String, String> categoryColor;

  const DetailsIncomesList(
      {Key? key,
      this.totalIncomes,
      this.incomes = const [],
      this.incomesCategories = const [],
      this.categoryColor = const {}})
      : super(key: key);

  @override
  State<DetailsIncomesList> createState() => _DetailsIncomesListState();
}

class _DetailsIncomesListState extends State<DetailsIncomesList> {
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
                      child: Text(widget.totalIncomes!,
                          style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  Icon(Icons.menu),
                ],
              ),
            ),
            ...getIncomesList(context)
          ],
        ),
      ),
    );
  }

  List<Widget> getIncomesList(BuildContext context) {
    final Map<String, List<Widget>> categoryIncomes = {};

    for (final income in widget.incomes) {
      final listTileElement = ListTile(
        title: Row(
          children: [
            Text(
              utf8.decode(income['description'].toString().codeUnits),
              style: TextStyle(fontSize: 16),
            ),
            Text('  ${income['date']}', style: TextStyle(fontSize: 12))
          ],
        ),
        subtitle: Text(utf8.decode(income['amount'].toString().codeUnits)),
      );

      if (categoryIncomes.containsKey(income['category'])) {
        categoryIncomes[income['category']]?.add(listTileElement);
      } else {
        categoryIncomes[income['category']] = [listTileElement];
      }
    }

    final List<Widget> categoriesIncomes = [];

    for (final category in widget.incomesCategories) {
      final String color = widget.categoryColor[category] as String;
      final List<String> rgb = color.substring(4, color.length - 1).split(', ');

      categoriesIncomes.add(ExpansionTile(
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
          children: categoryIncomes[category]!));
    }
    return categoriesIncomes;
  }
}
