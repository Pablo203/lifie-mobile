import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/data/repositories/details/details_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class CategoryDetailsPage extends StatefulWidget {
  final String? objectID;

  const CategoryDetailsPage({
    Key? key,
    this.objectID,
  }) : super(key: key);

  @override
  State<CategoryDetailsPage> createState() => _CategoryDetailsPageState();
}

class _CategoryDetailsPageState extends State<CategoryDetailsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  double categoryExpenses = 0.0;
  double categoryIncomes = 0.0;

  double categoryPercentageExpenses = 0.0;
  double categoryPercentageIncomes = 0.0;
  String remainingCategorysName = '';
  String categoryName = '';

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    if (widget.objectID != null) {
      getCategoryDetails();
      getCategory();
    }
    isLoading = false;
  }

  Future<void> getCategoryDetails() async {
    final response = await DetailsRepository(context)
        .getFinanceCategoryDetails(widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'];

      print(data);

      setState(() {
        categoryExpenses = double.tryParse(data['expenses'].toString())!;
        categoryIncomes = double.tryParse(data['incomes'].toString())!;

        categoryPercentageExpenses =
            double.tryParse(data['percentage_expense'].toString())!;
        categoryPercentageIncomes =
            double.tryParse(data['percentage_income'].toString())!;

        remainingCategorysName = data['remaining_categories_name'].toString();
      });
    }
  }

  Future<void> getCategory() async {
    final response = await Api(context: context)
        .getEditObjectByID(URLS.finances.categories.byID, widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        categoryName = data['data'][0]['name'];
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
                    : financesCategoryHistory()));
  }

  financesCategoryHistory() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton(
            onPressed: () {
              context.go('/finances/categories');
            },
            child: Icon(Icons.arrow_back),
          ),
          categoryExpensesCard(),
          categoryIncomesCard(),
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
          categoryExpensesTab(),
          categoryIncomesTab(),
        ],
      ),
    );
  }

  categoryExpensesTab() {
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
                  Text(utf8.decode(categoryName.codeUnits)),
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
                  Text(utf8.decode(remainingCategorysName.codeUnits)),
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
        value: categoryPercentageExpenses,
        title: categoryPercentageExpenses.toStringAsFixed(2),
        radius: 125,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.grey,
        value: 100 - categoryPercentageExpenses,
        title: (100 - categoryPercentageExpenses).toStringAsFixed(2),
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

  categoryIncomesTab() {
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
                  Text(utf8.decode(categoryName.codeUnits)),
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
                  Text(utf8.decode(remainingCategorysName.codeUnits)),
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
        value: categoryPercentageIncomes,
        title: categoryPercentageIncomes.toStringAsFixed(2),
        radius: 125,
        titleStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.grey,
        value: 100 - categoryPercentageIncomes,
        title: (100 - categoryPercentageIncomes).toStringAsFixed(2),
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

  categoryExpensesCard() {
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
                categoryExpenses.toString(),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  categoryIncomesCard() {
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
                categoryIncomes.toString(),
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
