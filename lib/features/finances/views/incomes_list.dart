import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/incomes_repository.dart';

class FinancesIncomesList extends StatelessWidget {
  final Future<void> Function() refreshMethod;
  final String? totalIncomes;
  final List<dynamic> incomes;
  final List<String> incomesCategories;
  final Map<String, String> categoryColor;

  const FinancesIncomesList(
      {Key? key,
      this.refreshMethod = _defaultRefreshMethod,
      this.totalIncomes,
      this.incomes = const [],
      this.incomesCategories = const [],
      this.categoryColor = const {}})
      : super(key: key);

  static Future<void> _defaultRefreshMethod() async {}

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
                      child:
                          Text(totalIncomes!, style: TextStyle(fontSize: 18)),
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

    for (final income in incomes) {
      final listTileElement = ListTile(
        onTap: () {
          final incomeID = income['id'];
          context.go('/finances/incomes/$incomeID');
        },
        title: Text(income['description']),
        subtitle: Text(income['amount'].toString()),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () async {
            final response = await FinancesIncomesRepository(context)
                .deleteIncome(income['id']);

            if (response) {
              await refreshMethod();
              if (context.mounted) {
                Navigator.pop(context);
              }
            }
          },
        ),
      );

      if (categoryIncomes.containsKey(income['category'])) {
        categoryIncomes[income['category']]?.add(listTileElement);
      } else {
        categoryIncomes[income['category']] = [listTileElement];
      }
    }

    final List<Widget> categoriesIncomes = [];

    for (final category in incomesCategories) {
      final String color = categoryColor[category] as String;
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
