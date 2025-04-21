import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/data/repositories/details/details_repository.dart';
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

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
    final response = await Api(context: context)
        .getEditObjectByID(URLS.finances.accounts.byID, widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        accountName = data['data'][0]['name'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.objectID == null) {
      return BaseLoggedWidget(body: Container());
    }

    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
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
      padding: EdgeInsets.all(16),
      child: TabBar(
          controller: _tabController,
          tabs: [Tab(text: 'Expenses'), Tab(text: 'Incomes')]),
    );
  }

  tabs() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: TabBarView(
        controller: _tabController,
        children: [
          accountExpensesTab(),
          accountIncomesTab(),
        ],
      ),
    );
  }

  accountExpensesTab() {
    return Container(
      height: 300,
      padding: EdgeInsets.all(8),
      child: Column(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(sections: _getExpenseSections()),
              duration: Duration(milliseconds: 150),
              curve: Curves.linear,
            ),
          ),
          SizedBox(
            height: 8,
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
    );
  }

  List<PieChartSectionData> _getExpenseSections() {
    List<PieChartSectionData> sections = [
      PieChartSectionData(
        color: Colors.red,
        value: accountPercentageExpenses,
        title: accountPercentageExpenses.toStringAsFixed(2),
        radius: 125,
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
        radius: 125,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      )
    ];
    return sections;
  }

  accountIncomesTab() {
    return Container(
      height: 300,
      padding: EdgeInsets.all(8),
      child: Column(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(sections: _getIncomeSections()),
              duration: Duration(milliseconds: 150),
              curve: Curves.linear,
            ),
          ),
          SizedBox(
            height: 8,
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
    );
  }

  List<PieChartSectionData> _getIncomeSections() {
    List<PieChartSectionData> sections = [
      PieChartSectionData(
        color: Colors.green,
        value: accountPercentageIncomes,
        title: accountPercentageIncomes.toStringAsFixed(2),
        radius: 125,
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
        radius: 125,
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
