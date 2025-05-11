import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/incomes_repository.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';

class FinancesIncomesList extends StatefulWidget {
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
  State<FinancesIncomesList> createState() => _FinancesIncomesListState();
}

class _FinancesIncomesListState extends State<FinancesIncomesList> {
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
      final incomeID = income['id'];
      final listTileElement = ListTile(
        tileColor: vs.objID.contains(incomeID)
            ? Colors.blue.withAlpha(50)
            : Colors.transparent,
        onTap: () {
          if (!selectionEnabled) {
            context.go('/finances/incomes/$incomeID');
          } else {
            if (vs.objID.contains(incomeID)) {
              vs.objID.remove(incomeID);
              setState(() {
                selectedIds = vs.objID;
              });
              if (vs.objID.isEmpty) {
                setState(() {
                  selectionEnabled = false;
                });
              }
            } else {
              vs.objID.add(incomeID);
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
          if (!vs.objID.contains(incomeID)) {
            vs.objID.add(incomeID);
          }
        },
        title: Text(utf8.decode(income['description'].toString().codeUnits)),
        subtitle: Text(utf8.decode(income['amount'].toString().codeUnits)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () async {
            final response =
                await FinancesIncomesRepository(context).deleteIncome(incomeID);

            if (response) {
              await widget.refreshMethod();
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
