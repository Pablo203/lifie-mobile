import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/dashboard_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/expenses_repository.dart';
import 'package:lifie_mobile/features/finances/views/expenses_list.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:stroke_text/stroke_text.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  bool isLoading = true;
  String? error;
  DateTime? startDate;
  DateTime? endDate;
  String accountName = '__COMPONENTS__.EXPENSES_INCOMES.ALL_ACCOUNTS';

  List<dynamic> expenses = [];
  List<String> expensesCategories = [];
  Map<String, String> categoryColor = {};
  double totalExpenses = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);
    getExpenses();
    getTotalMonthExpenses();
    isLoading = false;
  }

  Future<void> getTotalMonthExpenses() async {
    final totalExpensesForMonth =
        await DashboardRepository(context).getTotalExpensesForMonth();
    setState(() {
      totalExpenses = totalExpensesForMonth;
    });
  }

  Future<void> getExpenses() async {
    final response = await FinancesExpensesRepository(context)
        .getExpenses(startDate, endDate, accountName);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['data'] != null) {
        final List<String> responseCategories = [];

        for (final expense in data['data']) {
          if (!responseCategories.contains(expense['category'])) {
            responseCategories.add(expense['category']);
          }

          if (!categoryColor.containsKey(expense['category'])) {
            categoryColor[expense['category']] = expense['categoryColor'];
          }
        }

        setState(() {
          expenses = data['data'];
          expensesCategories = responseCategories;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Container(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : temp()));
  }

  temp() {
    return Stack(
      children: [
        Padding(
          padding:
              const EdgeInsets.only(bottom: 60), // space for the bottom widget
          child: financesExpenses(),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: expensesList(),
        ),
      ],
    );
  }

  financesExpenses() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ActionBarWidget(
            viewName: 'financesExpenses', onStateChanged: getExpenses),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(Icons.arrow_back_ios),
              onPressed: () async {
                setState(() {
                  final currentStartMonth =
                      startDate?.month ?? DateTime.now().month;
                  final currentStartYear =
                      startDate?.year ?? DateTime.now().year;
                  startDate =
                      DateTime(currentStartYear, currentStartMonth - 1, 1);
                  endDate = DateTime(currentStartYear, currentStartMonth, 0);
                });
                await getExpenses();
              },
            ),
            TextButton(
              onPressed: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: startDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null) {
                  setState(() {
                    startDate = picked;
                    if (endDate != null && picked.isAfter(endDate!)) {
                      endDate = picked;
                    }
                  });
                }
                await getExpenses();
              },
              child: Text(
                '${startDate?.day}/${startDate?.month}/${startDate?.year}',
              ),
            ),
            Text(' - '),
            TextButton(
              onPressed: () async {
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: endDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (picked != null) {
                  setState(() {
                    endDate = picked;
                    if (startDate != null && picked.isBefore(startDate!)) {
                      startDate = picked;
                    }
                  });
                  await getExpenses();
                }
              },
              child: Text(
                '${endDate?.day}/${endDate?.month}/${endDate?.year}',
              ),
            ),
            IconButton(
              icon: Icon(Icons.arrow_forward_ios),
              onPressed: () async {
                setState(() {
                  final currentStartMonth =
                      startDate?.month ?? DateTime.now().month;
                  final currentStartYear =
                      startDate?.year ?? DateTime.now().year;
                  startDate =
                      DateTime(currentStartYear, currentStartMonth + 1, 1);
                  endDate =
                      DateTime(currentStartYear, currentStartMonth + 2, 0);
                });

                await getExpenses();
              },
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.only(top: 2, left: 12),
          child: Text(context.tr('__DATAGRIDS__.NAMES.EXPENSES'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        expensesChart(),
      ],
    );
  }

  void _openIconButtonPressed() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => FinancesExpensesList(
              totalExpenses: totalExpenses.toString(),
              expenses: expenses,
              expensesCategories: expensesCategories,
              categoryColor: categoryColor,
            ));
  }

  expensesList() {
    return InkWell(
      onTap: _openIconButtonPressed,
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
              child: Text(totalExpenses.toString(),
                  style: TextStyle(fontSize: 18)),
            ),
          ),
          Icon(Icons.menu),
        ],
      ),
    );
  }

  Widget expensesChart() {
    return Container(
      height: 300,
      padding: EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(sections: _getSections()),
              duration: Duration(milliseconds: 150),
              curve: Curves.linear,
            ),
          ),
          SizedBox(
            width: 8,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...expensesCategories.map((category) {
                final String color = categoryColor[category] as String;
                final List<String> rgb =
                    color.substring(4, color.length - 1).split(', ');

                return Row(
                  children: [
                    Container(
                      width: 4,
                      height: 15,
                      margin: EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, int.parse(rgb[0]),
                            int.parse(rgb[1]), int.parse(rgb[2])),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Text(category),
                  ],
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _getSections() {
    final Map<String, double> totalCategoriesExpenses = {};
    for (final category in expensesCategories) {
      double totalExpenses = 0;
      final categoryExpenses = expenses
          .where((expense) => expense['category'] == category)
          .map((expense) => expense['amount']);

      for (final expense in categoryExpenses) {
        totalExpenses += expense;
      }

      totalCategoriesExpenses[category] = totalExpenses;
    }

    List<PieChartSectionData> sections = [];

    for (final category in expensesCategories) {
      final totalExpense = totalCategoriesExpenses[category];

      if (((totalExpense! / totalExpenses) * 100) < 5) {
        continue;
      }

      final String color = categoryColor[category] as String;
      final List<String> rgb = color.substring(4, color.length - 1).split(', ');

      sections.add(PieChartSectionData(
        color: Color.fromARGB(
            255, int.parse(rgb[0]), int.parse(rgb[1]), int.parse(rgb[2])),
        value: totalExpense,
        title: totalExpense.toString(),
        radius: 80,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ));
    }

    return sections;
  }
}
