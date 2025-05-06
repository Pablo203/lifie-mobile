import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/data/repositories/details/details_repository.dart';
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

class _AccountDetailsPageState extends State<AccountDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  double accountState = 0.0;
  double accountExpenses = 0.0;
  double accountIncomes = 0.0;

  double accountPercentageExpenses = 0.0;
  double accountPercentageIncomes = 0.0;
  String remainingAccountsName = '';
  String accountName = '';

  bool isLoading = true;
  String? error;

  List<dynamic> expenses = [];
  List<String> expensesCategories = [];

  List<dynamic> incomes = [];
  List<String> incomesCategories = [];

  Map<String, String> expensesCategoryColor = {};
  Map<String, String> incomesCategoryColor = {};

  DateTime? startDate;
  DateTime? endDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    final now = DateTime.now();
    startDate = DateTime(now.year, now.month, 1);
    endDate = DateTime(now.year, now.month + 1, 0);

    if (widget.objectID != null) {
      getAccountDetails();
      getAccount();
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

  Future<void> getAccount() async {
    List<dynamic> expensesData = [];
    List<String> expensesCategoriesData = [];
    List<dynamic> incomesData = [];
    List<String> incomesCategoriesData = [];

    final response = await Api(context: context)
        .getEditObjectByID(URLS.finances.accounts.byID, widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final accountNameData = data['data'][0]['name'];

      if (!context.mounted) {
        setState(() {
          accountName = accountNameData;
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
          accountExpensesCard(),
          accountStateCard(),
          accountIncomesCard(),
          tabSelector(),
          tabs()
        ],
      ),
    );
  }

  tabSelector() {
    return Container(
      padding: EdgeInsets.only(left: 16, right: 16, bottom: 16),
      child: TabBar(
          controller: _tabController,
          tabs: [Tab(text: 'Expenses'), Tab(text: 'Incomes')]),
    );
  }

  tabs() {
    return SizedBox(
      height: 300,
      child: TabBarView(
        controller: _tabController,
        children: [
          accountExpensesTab(),
          accountIncomesTab(),
        ],
      ),
    );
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
            width: 150,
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

  Widget accountExpensesTab() {
    return Container(
      height: 300,
      padding: EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(sections: _getExpenseSections()),
                    duration: Duration(milliseconds: 150),
                    curve: Curves.linear,
                  ),
                ),
                SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 15,
                          margin: EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(utf8.decode(accountName.codeUnits)),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 15,
                          margin: EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(utf8.decode(remainingAccountsName.codeUnits)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          expensesList(),
        ],
      ),
    );
  }

  List<PieChartSectionData> _getExpenseSections() {
    List<PieChartSectionData> sections = [
      PieChartSectionData(
        color: Colors.red,
        value: accountPercentageExpenses,
        title: accountPercentageExpenses.toStringAsFixed(2),
        radius: 80,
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
        radius: 80,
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
            width: 150,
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

  Widget accountIncomesTab() {
    return Container(
      height: 300,
      padding: EdgeInsets.only(left: 8, right: 8, bottom: 8),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(sections: _getIncomeSections()),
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
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 15,
                          margin: EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(utf8.decode(accountName.codeUnits)),
                      ],
                    ),
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 15,
                          margin: EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Text(utf8.decode(remainingAccountsName.codeUnits)),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          incomesList(),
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
        radius: 80,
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
        radius: 80,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      )
    ];
    return sections;
  }

  accountExpensesCard() {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            ListTile(
              leading: Container(
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 255, 187, 183),
                    borderRadius: BorderRadius.all(Radius.circular(50))),
                child: const Icon(Icons.attach_money,
                    size: 40, color: Color.fromARGB(255, 144, 41, 34)),
              ),
              title: Text(
                context.tr('__DETAILS__.ACCOUNT.EXPENSES_MONTH'),
                style: TextStyle(fontSize: 18),
              ),
              subtitle: Text(
                accountExpenses.toString(),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  accountStateCard() {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            ListTile(
              leading: Container(
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 183, 229, 255),
                    borderRadius: BorderRadius.all(Radius.circular(50))),
                child: const Icon(Icons.attach_money,
                    size: 40, color: Color.fromARGB(255, 25, 112, 184)),
              ),
              title: Text(
                context.tr('__DETAILS__.ACCOUNT.STATE'),
                style: TextStyle(fontSize: 18),
              ),
              subtitle: Text(
                accountState.toString(),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  accountIncomesCard() {
    return Card(
      elevation: 3,
      child: Container(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            ListTile(
              leading: Container(
                decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 183, 255, 190),
                    borderRadius: BorderRadius.all(Radius.circular(50))),
                child: const Icon(Icons.attach_money,
                    size: 40, color: Color.fromARGB(255, 41, 131, 44)),
              ),
              title: Text(
                context.tr('__DETAILS__.ACCOUNT.INCOMES_MONTH'),
                style: TextStyle(fontSize: 18),
              ),
              subtitle: Text(
                accountIncomes.toString(),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
