import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/data/repositories/details/details_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/accounts_transfer_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/expenses_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/incomes_repository.dart';
import 'package:lifie_mobile/features/finances/views/details_expenses_list.dart';
import 'package:lifie_mobile/features/finances/views/details_incomes_list.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class AccountDetailsPage extends StatefulWidget {
  final String? objectID;

  const AccountDetailsPage({
    Key? key,
    this.objectID,
  }) : super(key: key);

  @override
  State<AccountDetailsPage> createState() => _AccountDetailsPageState();
}

class _AccountDetailsPageState extends State<AccountDetailsPage> {
  double accountState = 0.0;
  double accountExpenses = 0.0;
  double accountIncomes = 0.0;

  double accountPercentageExpenses = 0.0;
  double accountPercentageIncomes = 0.0;
  String remainingAccountsName = '';
  String accountName = '';
  List<String> accountColor = [];

  bool isLoading = true;
  String? error;

  List<dynamic> expenses = [];
  List<String> expensesCategories = [];

  List<dynamic> incomes = [];
  List<String> incomesCategories = [];

  Map<String, String> expensesCategoryColor = {};
  Map<String, String> incomesCategoryColor = {};

  dynamic accountsTransferData;

  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);

    if (widget.objectID != null) {
      getAccountDetails();
      getAccount();
      getAccountsTransfers();
    }
    isLoading = false;
  }

  Future<void> getAccountDetails() async {
    final response = await DetailsRepository(context)
        .getFinanceAccountDetails(widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'];

      setState(() {
        accountState = double.tryParse(data['state'].toString())!;
        accountExpenses = double.tryParse(data['expenses'].toString())!;
        accountIncomes = double.tryParse(data['incomes'].toString())!;

        accountPercentageExpenses =
            double.tryParse(data['percentage_expense'].toString())!;
        accountPercentageIncomes =
            double.tryParse(data['percentage_income'].toString())!;

        remainingAccountsName = data['remaining_accounts_name'].toString();
      });
    }
  }

  Future<void> getAccountsTransfers() async {
    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);

    final response = await FinancesAccountsTransferRepository(context)
        .getAccountsTransfers(startDate, endDate);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        accountsTransferData = data['data'];
      });
    }
  }

  Future<void> getAccount() async {
    List<dynamic> expensesData = [];
    List<String> expensesCategoriesData = [];
    List<dynamic> incomesData = [];
    List<String> incomesCategoriesData = [];

    final response = await Api(context: context)
        .getEditObjectByID(URLS.finances.accounts.byID, widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'][0];
      final accountNameData = data['name'];
      String dataColor = data['color'];
      dataColor = dataColor.replaceAll(' ', '');
      dataColor = dataColor.substring(4, dataColor.length - 1);
      final List<String> rgb = dataColor.split(',');

      if (!context.mounted) {
        setState(() {
          accountName = accountNameData;
          accountColor = rgb;
        });
        return;
      }

      final expensesResponse = await FinancesExpensesRepository(context)
          .getExpenses(startDate, endDate,
              utf8.decode(accountNameData.toString().codeUnits));

      if (expensesResponse.statusCode == 200) {
        final data = json.decode(expensesResponse.body);

        if (data['data'] != null) {
          final List<String> expensesResponseCategories = [];

          for (final expense in data['data']) {
            if (!expensesResponseCategories.contains(expense['category'])) {
              expensesResponseCategories.add(expense['category']);
            }

            if (!expensesCategoryColor.containsKey(expense['category'])) {
              expensesCategoryColor[expense['category']] =
                  expense['categoryColor'];
            }
          }

          expensesData = data['data'];
          expensesCategoriesData = expensesResponseCategories;
        }
      }

      if (!context.mounted) {
        setState(() {
          accountName = accountNameData;
          accountColor = rgb;
          expenses = expensesData;
          expensesCategories = expensesCategoriesData;
        });
        return;
      }

      final incomesResponse = await FinancesIncomesRepository(context)
          .getIncomes(startDate, endDate,
              utf8.decode(accountNameData.toString().codeUnits));

      if (incomesResponse.statusCode == 200) {
        final data = json.decode(incomesResponse.body);

        if (data['data'] != null) {
          final List<String> incomesResponseCategories = [];

          for (final income in data['data']) {
            if (!incomesResponseCategories.contains(income['category'])) {
              incomesResponseCategories.add(income['category']);
            }

            if (!incomesCategoryColor.containsKey(income['category'])) {
              incomesCategoryColor[income['category']] =
                  income['categoryColor'];
            }
          }

          incomesData = data['data'];
          incomesCategoriesData = incomesResponseCategories;
        }
      }

      setState(() {
        accountName = accountNameData;
        accountColor = rgb;
        expenses = expensesData;
        expensesCategories = expensesCategoriesData;
        incomes = incomesData;
        incomesCategories = incomesCategoriesData;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.objectID == null) {
      return BaseLoggedWidget(body: Container());
    }

    return BaseLoggedWidget(
        body: Container(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(child: Text(error!))
                    : financesAccountHistory()));
  }

  financesAccountHistory() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton(
            onPressed: () {
              context.go('/finances/accounts');
            },
            child: Icon(Icons.arrow_back),
          ),
          accountInfoCard(),
          accountInformations(),
          accountCharts(),
          accountTransfers(),
        ],
      ),
    );
  }

  accountInfoCard() {
    TextDecoration textDecor = TextDecoration.none;
    Color textDecorColor = Color.fromARGB(0, 0, 0, 0);
    if (accountColor.isNotEmpty) {
      textDecor = TextDecoration.underline;
      textDecorColor = Color.fromARGB(255, int.parse(accountColor[0]),
          int.parse(accountColor[1]), int.parse(accountColor[2]));
    }

    return Center(
      child: Text(
        utf8.decode(accountName.codeUnits),
        textAlign: TextAlign.center,
        style: TextStyle(
            decoration: textDecor,
            decorationColor: textDecorColor,
            fontSize: 28,
            decorationThickness: 2.5),
      ),
    );
  }

  accountInformations() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: Card(
              elevation: 3,
              child: Container(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Container(
                      height: 2,
                      decoration: BoxDecoration(
                          border: Border(
                              top: BorderSide(color: Colors.red, width: 2))),
                    ),
                    Text(
                      context.tr('__DETAILS__.ACCOUNT.EXPENSES'),
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      accountExpenses.toStringAsFixed(2),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Card(
              elevation: 3,
              child: Container(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Container(
                      height: 2,
                      decoration: BoxDecoration(
                          border: Border(
                              top: BorderSide(
                                  color: Colors.lightBlue, width: 2))),
                    ),
                    Text(
                      context.tr('__DETAILS__.ACCOUNT.STATE'),
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      accountState.toStringAsFixed(2),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Card(
              elevation: 3,
              child: Container(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Container(
                      height: 2,
                      decoration: BoxDecoration(
                          border: Border(
                              top: BorderSide(color: Colors.green, width: 2))),
                    ),
                    Text(
                      context.tr('__DETAILS__.ACCOUNT.INCOMES'),
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      accountIncomes.toStringAsFixed(2),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  accountCharts() {
    return Container(
      margin: EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Card(
              child: Column(
                children: [
                  Text(context.tr('__DETAILS__.ACCOUNT.EXPENSES'),
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 200,
                    child: Container(
                      margin: EdgeInsets.all(8),
                      child: PieChart(
                        PieChartData(sections: _getExpenseSections()),
                        duration: Duration(milliseconds: 150),
                        curve: Curves.linear,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16 *
                            ((utf8.decode(accountName.codeUnits).length / 19) <
                                    1
                                ? 1
                                : utf8.decode(accountName.codeUnits).length /
                                    19),
                        margin: EdgeInsets.only(right: 4, left: 8),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          utf8.decode(accountName.codeUnits),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        margin: EdgeInsets.only(right: 4, left: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Text(utf8.decode(remainingAccountsName.codeUnits)),
                    ],
                  ),
                  SizedBox(height: 8),
                  expensesList(),
                ],
              ),
            ),
          ),
          Expanded(
            child: Card(
              child: Column(
                children: [
                  Text(context.tr('__DETAILS__.ACCOUNT.INCOMES'),
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  SizedBox(
                    height: 200,
                    child: Container(
                      margin: EdgeInsets.all(8),
                      child: PieChart(
                        PieChartData(sections: _getIncomeSections()),
                        duration: Duration(milliseconds: 150),
                        curve: Curves.linear,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16 *
                            ((utf8.decode(accountName.codeUnits).length / 19) <
                                    1
                                ? 1
                                : utf8.decode(accountName.codeUnits).length /
                                    19),
                        margin: EdgeInsets.only(right: 4, left: 8),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          utf8.decode(accountName.codeUnits),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 15,
                        margin: EdgeInsets.only(right: 4, left: 8),
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Text(utf8.decode(remainingAccountsName.codeUnits)),
                    ],
                  ),
                  SizedBox(height: 8),
                  incomesList(),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  List<Widget> getAccountsTransfersData() {
    List<Widget> elements = [];
    for (final row in accountsTransferData) {
      if (row['from_account'] == accountName ||
          row['to_account'] == accountName) {
        final fromCurrency =
            utf8.decode(row['from_account_currency'].toString().codeUnits);
        final toCurrency =
            utf8.decode(row['to_account_currency'].toString().codeUnits);

        Widget arrowElement = Row();

        if (fromCurrency == toCurrency) {
          arrowElement = Row(
            children: [
              Row(
                children: [
                  Text(row['amount_from'].toStringAsFixed(2)),
                  SizedBox(width: 2),
                  Text(fromCurrency)
                ],
              ),
              SizedBox(width: 4),
              Icon(Icons.arrow_forward),
              SizedBox(width: 4),
              Row(
                children: [
                  Text(row['amount_from'].toStringAsFixed(2)),
                  SizedBox(width: 2),
                  Text(fromCurrency)
                ],
              ),
            ],
          );
        } else {
          arrowElement = Expanded(
            child: Row(
              children: [
                Row(
                  children: [
                    Text(row['amount_from'].toStringAsFixed(2)),
                    SizedBox(width: 2),
                    Text(fromCurrency)
                  ],
                ),
                Icon(Icons.arrow_forward),
                Row(
                  children: [
                    Text(row['amount_to'].toStringAsFixed(2)),
                    SizedBox(width: 2),
                    Text(toCurrency)
                  ],
                ),
              ],
            ),
          );
        }

        elements.add(Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  row['date_of_transfer'],
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8)
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                    child: Text(
                  utf8.decode(row['from_account'].toString().codeUnits),
                  textAlign: TextAlign.center,
                )),
                arrowElement,
                Expanded(
                    child: Text(
                  utf8.decode(row['to_account'].toString().codeUnits),
                  textAlign: TextAlign.center,
                ))
              ],
            ),
            Divider()
          ],
        ));
      }
    }

    return elements.isEmpty
        ? [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(context.tr('__DETAILS__.ACCOUNT.NO_TRANSFERS')),
              ],
            )
          ]
        : elements;
  }

  Widget accountTransfers() {
    return Card(
      elevation: 2,
      child: Container(
        margin: EdgeInsets.all(8),
        child: Column(
          children: [
            Text(context.tr('__DETAILS__.ACCOUNT.TRANSFERS'),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ...(accountsTransferData == null
                ? [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(context.tr('__DETAILS__.ACCOUNT.NO_TRANSFERS')),
                      ],
                    )
                  ]
                : getAccountsTransfersData()),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _getExpenseSections() {
    List<PieChartSectionData> sections = [
      PieChartSectionData(
        color: Colors.red,
        value: accountPercentageExpenses,
        title: accountPercentageExpenses.toStringAsFixed(2),
        radius: 60,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.grey,
        value: 100 - accountPercentageExpenses,
        title: (100 - accountPercentageExpenses).toStringAsFixed(2),
        radius: 60,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      )
    ];
    return sections;
  }

  void _openIncomesIconButtonPressed() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => DetailsIncomesList(
              totalIncomes: accountIncomes.toString(),
              incomes: incomes,
              incomesCategories: incomesCategories,
              categoryColor: incomesCategoryColor,
            ));
  }

  Widget incomesList() {
    return InkWell(
      onTap: _openIncomesIconButtonPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu),
          SizedBox(
            height: 50,
            width: 120,
            child: Container(
              margin: EdgeInsets.all(8),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.lightGreen),
              child: Text(accountIncomes.toString(),
                  style: TextStyle(fontSize: 18)),
            ),
          ),
          Icon(Icons.menu),
        ],
      ),
    );
  }

  List<PieChartSectionData> _getIncomeSections() {
    List<PieChartSectionData> sections = [
      PieChartSectionData(
        color: Colors.green,
        value: accountPercentageIncomes,
        title: accountPercentageIncomes.toStringAsFixed(2),
        radius: 60,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.grey,
        value: 100 - accountPercentageIncomes,
        title: (100 - accountPercentageIncomes).toStringAsFixed(2),
        radius: 60,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      )
    ];
    return sections;
  }

  void _openExpensesIconButtonPressed() {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (ctx) => DetailsExpensesList(
              totalExpenses: accountExpenses.toString(),
              expenses: expenses,
              expensesCategories: expensesCategories,
              categoryColor: expensesCategoryColor,
            ));
  }

  Widget expensesList() {
    return InkWell(
      onTap: _openExpensesIconButtonPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu),
          SizedBox(
            height: 50,
            width: 120,
            child: Container(
              margin: EdgeInsets.all(8),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.lightGreen),
              child: Text(accountExpenses.toString(),
                  style: TextStyle(fontSize: 18)),
            ),
          ),
          Icon(Icons.menu),
        ],
      ),
    );
  }
}
