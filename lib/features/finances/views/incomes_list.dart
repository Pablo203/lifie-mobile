import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/incomes_repository.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';

class FinancesIncomesList extends StatefulWidget {
  final Future<void> Function() refreshMethod;
  final DateTime? startDate;
  final DateTime? endDate;
  final String accountName;

  const FinancesIncomesList(
      {Key? key,
      this.refreshMethod = _defaultRefreshMethod,
      this.startDate,
      this.endDate,
      this.accountName = ''})
      : super(key: key);

  static Future<void> _defaultRefreshMethod() async {}

  @override
  State<FinancesIncomesList> createState() => _FinancesIncomesListState();
}

class _FinancesIncomesListState extends State<FinancesIncomesList> {
  final ViewService vs = ViewService();
  bool selectionEnabled = false;
  List<String> selectedIds = [];
  bool deletedIncome = false;

  List<dynamic> incomes = [];
  List<String> incomesCategories = [];
  double totalIncomes = 0;
  Map<String, String> categoryColor = {};

  @override
  void initState() {
    super.initState();

    getIncomes();

    selectionEnabled = vs.objID.isNotEmpty;
    selectedIds = vs.objID;
  }

  Future<void> getIncomes() async {
    final response = await FinancesIncomesRepository(context)
        .getIncomesInformations(widget.startDate, widget.endDate,
            utf8.decode(widget.accountName.codeUnits));

    setState(() {
      incomes = response.incomes;
      incomesCategories = response.incomesCategories;
      totalIncomes = response.totalIncomes;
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
                      child: Text(totalIncomes.toStringAsFixed(2),
                          style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  Icon(Icons.menu),
                ],
              ),
            ),
            actions(context),
            ...getIncomesList(context)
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
                  await FinancesIncomesRepository(context)
                      .changeIncomeCategory();
                  await getIncomes();
                },
                child: Text(context.tr(
                    '__ACTIONS_NAMES__.__FINANCES__.ACTN_CHANGE_INCOME_CATEGORY'))),
            ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(120, 36),
                ),
                onPressed: () async {
                  await FinancesIncomesRepository(context)
                      .changeIncomeAccount();
                  await getIncomes();
                },
                child: Text(context.tr(
                    '__ACTIONS_NAMES__.__FINANCES__.ACTN_CHANGE_INCOME_ACCOUNT')))
          ],
        ));
  }

  List<Widget> getIncomesList(BuildContext context) {
    final Map<String, List<Widget>> categoryIncomes = {};
    final Map<String, double> categoryTotalIncomes = {};

    for (final income in incomes) {
      double numberAmount = 0;
      String stringAmount = income['amount'].toString();
      if (stringAmount.contains((' '))) {
        numberAmount = double.tryParse(stringAmount.split(' ')[0])!;
      } else {
        numberAmount = double.tryParse(stringAmount)!;
      }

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
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () async {
            final response =
                await FinancesIncomesRepository(context).deleteIncome(incomeID);

            if (response) {
              setState(() {
                deletedIncome = true;
              });
              await getIncomes();
            }
          },
        ),
      );

      if (categoryIncomes.containsKey(income['category'])) {
        categoryIncomes[income['category']]?.add(listTileElement);
        categoryTotalIncomes[income['category']] =
            categoryTotalIncomes[income['category']]! + numberAmount;
      } else {
        categoryIncomes[income['category']] = [listTileElement];
        categoryTotalIncomes[income['category']] = numberAmount;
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
                      '${utf8.decode(category.toString().codeUnits)} - ${categoryTotalIncomes[category]!.toStringAsFixed(2)}',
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
