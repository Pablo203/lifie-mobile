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
import 'package:lifie_mobile/features/finances/views/details_category_expenses_list.dart';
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

class _CategoryDetailsPageState extends State<CategoryDetailsPage> {
  double categoryExpenses = 0.0;
  double categoryIncomes = 0.0;

  double categoryPercentageExpenses = 0.0;
  double categoryPercentageIncomes = 0.0;
  String remainingCategorysName = '';
  String categoryName = '';
  List<String> categoryColor = [];

  // List<dynamic> expenses = [];
  // List<dynamic> incomes = [];

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();

    if (widget.objectID != null) {
      getCategoryDetails();
      getCategory();
      // getCategoryIncomesExpenses();
    }
    isLoading = false;
  }

  Future<void> getCategoryDetails() async {
    final response = await DetailsRepository(context)
        .getFinanceCategoryDetails(widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'];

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

      String dataColor = data['data'][0]['color'];
      dataColor = dataColor.replaceAll(' ', '');
      dataColor = dataColor.substring(4, dataColor.length - 1);
      final List<String> rgb = dataColor.split(',');

      setState(() {
        categoryName = data['data'][0]['name'];
        categoryColor = rgb;
      });
    }
  }

  // Future<void> getCategoryIncomesExpenses() async {
  //   final expensesResponse = await FinancesExpensesRepository(context)
  //       .getExpensesByCategory(widget.objectID!);
  //   final incomesResponse = await FinancesIncomesRepository(context)
  //       .getIncomesByCategory(widget.objectID!);

  //   if (expensesResponse.statusCode == 200 &&
  //       incomesResponse.statusCode == 200) {
  //     final expensesData = json.decode(expensesResponse.body)['data'];
  //     final incomesData = json.decode(incomesResponse.body)['data'];
  //     print(expensesData);
  //     setState(() {
  //       expenses = expensesData;
  //       incomes = incomesData;
  //     });
  //   }
  // }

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
                    : financesCategoryDetails()));
  }

  financesCategoryDetails() {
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
          categoryInfoCard(),
          categoryInformations(),
          categoryCharts()
        ],
      ),
    );
  }

  categoryInfoCard() {
    TextDecoration textDecor = TextDecoration.none;
    Color textDecorColor = Color.fromARGB(0, 0, 0, 0);
    if (categoryColor.isNotEmpty) {
      textDecor = TextDecoration.underline;
      textDecorColor = Color.fromARGB(255, int.parse(categoryColor[0]),
          int.parse(categoryColor[1]), int.parse(categoryColor[2]));
    }

    return Center(
      child: Text(
        utf8.decode(categoryName.codeUnits),
        textAlign: TextAlign.center,
        style: TextStyle(
            decoration: textDecor,
            decorationColor: textDecorColor,
            fontSize: 28,
            decorationThickness: 2.5),
      ),
    );
  }

  categoryInformations() {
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
                      categoryExpenses.toStringAsFixed(2),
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
                      categoryIncomes.toStringAsFixed(2),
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

  categoryCharts() {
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
                            ((utf8.decode(categoryName.codeUnits).length / 19) <
                                    1
                                ? 1
                                : utf8.decode(categoryName.codeUnits).length /
                                    19),
                        margin: EdgeInsets.only(right: 4, left: 8),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          utf8.decode(categoryName.codeUnits),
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
                      Text(utf8.decode(remainingCategorysName.codeUnits)),
                    ],
                  ),
                  SizedBox(height: 8),
                  // expensesList()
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
                            ((utf8.decode(categoryName.codeUnits).length / 19) <
                                    1
                                ? 1
                                : utf8.decode(categoryName.codeUnits).length /
                                    19),
                        margin: EdgeInsets.only(right: 4, left: 8),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          utf8.decode(categoryName.codeUnits),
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
                      Text(utf8.decode(remainingCategorysName.codeUnits)),
                    ],
                  ),
                  SizedBox(height: 8),
                ],
              ),
            ),
          )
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
        radius: 60,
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

  // void _openExpensesIconButtonPressed() {
  //   showModalBottomSheet(
  //       context: context,
  //       isScrollControlled: true,
  //       builder: (ctx) => DetailsCategoryExpensesList(
  //             totalExpenses: categoryExpenses.toString(),
  //             expenses: expenses,
  //           ));
  // }

  // Widget expensesList() {
  //   return InkWell(
  //       onTap: _openExpensesIconButtonPressed,
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Icon(Icons.menu),
  //           SizedBox(
  //             height: 50,
  //             width: 120,
  //             child: Container(
  //               margin: EdgeInsets.all(8),
  //               alignment: Alignment.center,
  //               decoration: BoxDecoration(color: Colors.lightGreen),
  //               child: Text(categoryExpenses.toStringAsFixed(2),
  //                   style: TextStyle(fontSize: 18)),
  //             ),
  //           ),
  //           Icon(Icons.menu),
  //         ],
  //       ));
  // }

  List<PieChartSectionData> _getIncomeSections() {
    List<PieChartSectionData> sections = [
      PieChartSectionData(
        color: Colors.green,
        value: categoryPercentageIncomes,
        title: categoryPercentageIncomes.toStringAsFixed(2),
        radius: 60,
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
}
