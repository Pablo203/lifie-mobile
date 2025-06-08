import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/finances/account_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/expenses_repository.dart';
import 'package:lifie_mobile/features/finances/views/expenses_list.dart';
import 'package:lifie_mobile/shared/services/view_service.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:lifie_mobile/data/services/finances_service.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  FinancesService fs = FinancesService();
  ViewService vs = ViewService();
  bool isLoading = true;
  String? error;
  DateTime? startDate;
  DateTime? endDate;
  List<String> accountsOptions = [
    '__COMPONENTS__.EXPENSES_INCOMES.ALL_ACCOUNTS'
  ];
  String selectedAccount = '';

  List<dynamic> expenses = [];
  List<String> expensesCategories = [];
  Map<String, String> categoryColor = {};
  double totalExpenses = 0;

  List<String> displayedCategories = [];
  int touchedIndex = -1;
  Map<String, Map<String, double>> categoriesCurrencyExpenses = {};

  @override
  void initState() {
    super.initState();

    selectedAccount = accountsOptions[0];

    fs.selectedAccount = accountsOptions[0];

    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);

    getExpenses();
    getAccountsOptions();
    vs.objID = [];

    isLoading = false;
  }

  Future<void> getExpenses() async {
    String textValue = '';
    if (selectedAccount == '__COMPONENTS__.EXPENSES_INCOMES.ALL_ACCOUNTS') {
      textValue = selectedAccount;
    } else {
      textValue = utf8.decode(selectedAccount.codeUnits);
    }

    final response = await FinancesExpensesRepository(context)
        .getExpenses(startDate, endDate, textValue);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['data'] != null) {
        final List<String> responseCategories = [];
        double summedExpenses = 0;

        for (final expense in data['data']) {
          if (!responseCategories.contains(expense['category'])) {
            categoriesCurrencyExpenses[expense['category']] = {};
            responseCategories.add(expense['category']);
          }

          if (!categoryColor.containsKey(expense['category'])) {
            categoryColor[expense['category']] = expense['categoryColor'];
          }

          final splittedAmount = expense['amount'].toString().split(' ');
          final parsedAmount = double.parse(splittedAmount[0]);

          summedExpenses += parsedAmount;

          final containsCurrency =
              categoriesCurrencyExpenses[expense['category']]!
                  .containsKey(splittedAmount[1]);

          if (!containsCurrency) {
            categoriesCurrencyExpenses[expense['category']]![
                splittedAmount[1]] = parsedAmount;
          } else {
            final categoryCurrencyAmount = categoriesCurrencyExpenses[
                expense['category']]![splittedAmount[1]]!;

            categoriesCurrencyExpenses[expense['category']]![
                splittedAmount[1]] = categoryCurrencyAmount + parsedAmount;
          }
        }

        setState(() {
          expenses = data['data'];
          expensesCategories = responseCategories;
          totalExpenses = summedExpenses;
        });
      }
    }
  }

  Future<void> getAccountsOptions() async {
    final response =
        await FinancesAccountRepository(context).getAccountsDropdown();

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      List<String> fetchedAccounts = accountsOptions;

      for (final account in data['data']) {
        fetchedAccounts.add(account['name']);
      }

      setState(() {
        accountsOptions = fetchedAccounts;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height,
                ),
                child: IntrinsicHeight(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : error != null
                            ? Center(child: Text(error!))
                            : financesExpenses(),
                  ),
                ),
              ),
            ),
          ),
          Container(padding: const EdgeInsets.all(16), child: expensesList())
        ],
      ),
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
                  '${startDate?.day}/${startDate?.month}/${startDate?.year}'),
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
        DropdownButtonFormField<String>(
            padding: EdgeInsets.only(top: 8),
            isExpanded: true,
            decoration: InputDecoration(
              labelText:
                  context.tr('__COMPONENTS__.EXPENSES_INCOMES.SELECT_ACCOUNT'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              enabledBorder: const OutlineInputBorder(
                borderSide:
                    BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                    color: Color.fromARGB(255, 165, 165, 165), width: 2),
              ),
              errorBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.red, width: 2),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: Colors.red, width: 2),
              ),
            ),
            value: selectedAccount,
            items: accountsOptions.map((account) {
              String textValue = '';
              if (account == '__COMPONENTS__.EXPENSES_INCOMES.ALL_ACCOUNTS') {
                textValue = context.tr(account);
              } else {
                textValue = utf8.decode(account.codeUnits);
              }
              return DropdownMenuItem(
                  value: account,
                  child: Text(
                    textValue,
                    overflow: TextOverflow.ellipsis,
                  ));
            }).toList(),
            onChanged: (value) {
              setState(() {
                final account = value!;
                fs.selectedAccount = account;
                selectedAccount = account;
              });
              getExpenses();
            }),
        expensesChart(),
      ],
    );
  }

  void _openIconButtonPressed() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => FinancesExpensesList(
              refreshMethod: getExpenses,
              totalExpenses: totalExpenses.toStringAsFixed(2),
              expenses: expenses,
              expensesCategories: expensesCategories,
              categoryColor: categoryColor,
            ));
  }

  Widget expensesList() {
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
              child: Text(totalExpenses.toStringAsFixed(2),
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
      child: Stack(
        children: [
          Row(
            children: [
              Expanded(
                child: PieChart(
                  PieChartData(
                    sections: _getSections(),
                    pieTouchData: PieTouchData(
                      enabled: true,
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          setState(() {
                            touchedIndex = -1;
                          });
                          return;
                        }

                        setState(() {
                          touchedIndex = pieTouchResponse
                              .touchedSection!.touchedSectionIndex;
                        });
                      },
                    ),
                  ),
                  duration: Duration(milliseconds: 150),
                  curve: Curves.linear,
                ),
              ),
              SizedBox(width: 8),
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
                            color: Color.fromARGB(
                              255,
                              int.parse(rgb[0]),
                              int.parse(rgb[1]),
                              int.parse(rgb[2]),
                            ),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(utf8.decode(category.codeUnits)),
                      ],
                    );
                  }),
                ],
              ),
            ],
          ),
          if (touchedIndex != -1 &&
              selectedAccount == '__COMPONENTS__.EXPENSES_INCOMES.ALL_ACCOUNTS')
            Positioned(
              top: 20,
              left: 20,
              child: _buildTooltip(touchedIndex),
            ),
        ],
      ),
    );
  }

  Widget _buildTooltip(int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final category = displayedCategories[index];
    final String color = categoryColor[category] as String;
    final List<String> rgb = color.substring(4, color.length - 1).split(', ');

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.black : Colors.white,
        border: Border.all(color: Colors.black12),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(2, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            margin: EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: Color.fromARGB(
                255,
                int.parse(rgb[0]),
                int.parse(rgb[1]),
                int.parse(rgb[2]),
              ),
              shape: BoxShape.circle,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(utf8.decode(category.codeUnits)),
              ...categoriesCurrencyExpenses[category]!.entries.map((entry) {
                return Text(
                    '${entry.value} ${utf8.decode(entry.key.codeUnits)}');
              })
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
          .map((expense) =>
              double.parse(expense['amount'].toString().split(' ')[0]));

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

      displayedCategories.add(category);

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
