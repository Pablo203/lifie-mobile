import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/finances/summaries_repository.dart';
import 'package:lifie_mobile/features/finances/models/summaries_models.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class SummariesPage extends StatefulWidget {
  const SummariesPage({super.key});

  @override
  State<SummariesPage> createState() => _SummariesPageState();
}

class _SummariesPageState extends State<SummariesPage>
    with TickerProviderStateMixin {
  bool isLoading = true;
  String? error;

  bool isExpensesTabControllerInitialized = false;
  bool isIncomesTabControllerInitialized = false;

  late TabController _expensesCategoryTabController;
  late TabController _incomesCategoryTabController;

  bool areExpensesLoaded = false;
  bool areIncomesLoaded = false;

  DateTime? accountsExpensesStartDate;
  DateTime? accountsExpensesEndDate;
  List<String> accountsExpensesLegendLables = [];
  Map<double, String> accountsExpensesLabels = {};
  Map<String, List<FlSpot>> accountsExpenses = {};
  Map<String, String> accountsExpensesColors = {};
  List<String> accountExpensesDisabledAccount = [];

  DateTime? accountsIncomesStartDate;
  DateTime? accountsIncomesEndDate;
  List<String> accountsIncomesLegendLables = [];
  Map<double, String> accountsIncomesLabels = {};
  Map<String, List<FlSpot>> accountsIncomes = {};
  Map<String, String> accountsIncomesColors = {};
  List<String> accountIncomesDisabledAccount = [];

  DateTime? categoriesExpensesStartDate;
  DateTime? categoriesExpensesEndDate;
  List<String> categoriesExpensesCurrencies = [];
  Map<String, SummaryCurrencyInfo> categoriesExpensesChartInfo = {};
  List<String> categoriesExpensesLegendLables = [];
  Map<String, List<String>> categoryExpensesDisabledCategories = {};

  DateTime? categoriesIncomesStartDate;
  DateTime? categoriesIncomesEndDate;
  List<String> categoriesIncomesCurrencies = [];
  Map<String, SummaryCurrencyInfo> categoriesIncomesChartInfo = {};
  List<String> categoriesIncomesLegendLables = [];
  Map<String, List<String>> categoryIncomesDisabledCategories = {};

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    accountsExpensesStartDate = DateTime(now.year, now.month, 1);
    accountsExpensesEndDate = DateTime(now.year, now.month + 1, 0);

    accountsIncomesStartDate = DateTime(now.year, now.month, 1);
    accountsIncomesEndDate = DateTime(now.year, now.month + 1, 0);

    categoriesExpensesStartDate = DateTime(now.year, now.month, 1);
    categoriesExpensesEndDate = DateTime(now.year, now.month + 1, 0);

    categoriesIncomesStartDate = DateTime(now.year, now.month, 1);
    categoriesIncomesEndDate = DateTime(now.year, now.month + 1, 0);

    getAccountsExpenses();
    getAccountsIncomes();
    getCategoriesExpenses();
    getCategoriesIncomes();

    isLoading = false;
  }

  Future<void> getAccountsExpenses() async {
    if (accountsExpensesStartDate == null || accountsExpensesEndDate == null) {
      return;
    }
    final accountsExpensesData = await FinancesSummariesRepository(context)
        .getAccountsExpenses(
            accountsExpensesStartDate!, accountsExpensesEndDate!);

    final labelsList = accountsExpensesData['chartLabels'] as List;

    for (var i = 0; i < labelsList.length; i++) {
      accountsExpensesLabels[i.toDouble()] = labelsList[i];
    }

    final List<String> datasetLabelsList = [];

    final chartDatasetsLabelsList =
        accountsExpensesData['chartDatasetsLabels'] as List;

    for (final label in chartDatasetsLabelsList) {
      datasetLabelsList.add(label);
    }

    final chartDataList = accountsExpensesData['chartData'] as List;
    final chartColorList = accountsExpensesData['chartColors'] as List;

    for (var byAccount = 0; byAccount < datasetLabelsList.length; byAccount++) {
      final List<FlSpot> spotsList = [];

      for (var periodValue = 0;
          periodValue < (chartDataList[byAccount] as List).length;
          periodValue++) {
        spotsList.add(FlSpot(
            periodValue.toDouble(), chartDataList[byAccount][periodValue]));
      }

      accountsExpenses[datasetLabelsList[byAccount]] = spotsList;
      accountsExpensesColors[datasetLabelsList[byAccount]] =
          chartColorList[byAccount];
    }

    accountsExpensesLegendLables = datasetLabelsList;
  }

  Future<void> getAccountsIncomes() async {
    if (accountsIncomesStartDate == null || accountsExpensesEndDate == null) {
      return;
    }
    final accountsIncomesData = await FinancesSummariesRepository(context)
        .getAccountsIncomes(accountsIncomesStartDate!, accountsIncomesEndDate!);

    final labelsList = accountsIncomesData['chartLabels'] as List;

    for (var i = 0; i < labelsList.length; i++) {
      accountsIncomesLabels[i.toDouble()] = labelsList[i];
    }

    final List<String> datasetLabelsList = [];

    final chartDatasetsLabelsList =
        accountsIncomesData['chartDatasetsLabels'] as List;

    for (final label in chartDatasetsLabelsList) {
      datasetLabelsList.add(label);
    }

    final chartDataList = accountsIncomesData['chartData'] as List;
    final chartColorList = accountsIncomesData['chartColors'] as List;

    for (var byAccount = 0; byAccount < datasetLabelsList.length; byAccount++) {
      final List<FlSpot> spotsList = [];

      for (var periodValue = 0;
          periodValue < (chartDataList[byAccount] as List).length;
          periodValue++) {
        spotsList.add(FlSpot(
            periodValue.toDouble(), chartDataList[byAccount][periodValue]));
      }

      accountsIncomes[datasetLabelsList[byAccount]] = spotsList;
      accountsIncomesColors[datasetLabelsList[byAccount]] =
          chartColorList[byAccount];
    }

    accountsIncomesLegendLables = datasetLabelsList;
  }

  Future<void> getCategoriesExpenses() async {
    if (categoriesExpensesStartDate == null ||
        categoriesExpensesEndDate == null) {
      return;
    }
    final categoriesExpensesData = await FinancesSummariesRepository(context)
        .getCategoriesExpenses(
            categoriesExpensesStartDate!, categoriesExpensesEndDate!);

    final List<String> labelsList = [];
    final List<String> currencies = [];

    for (var currency in categoriesExpensesData['chartCurrencies']) {
      currencies.add(currency.toString());
    }

    for (var i = 0; i < categoriesExpensesData['chartLabels'].length; i++) {
      labelsList.add(categoriesExpensesData['chartLabels'][i]);
    }

    categoriesExpensesLegendLables = labelsList;

    final chartData =
        categoriesExpensesData['chartData'] as Map<String, dynamic>;

    for (final entry in chartData.entries) {
      final List<String> categories = (entry.value['category'] as List)
          .map((category) => category.toString())
          .toList();
      final List<String> colors = (entry.value['color'] as List)
          .map((color) => color.toString())
          .toList();

      final List<List<double>> chartAmounts = [];

      for (final amounts in entry.value['amount']) {
        final List<double> responseAmount =
            (amounts as List).map((amount) => amount as double).toList();

        chartAmounts.add(responseAmount);
      }

      categoriesExpensesChartInfo[entry.key] = SummaryCurrencyInfo(
          category: categories, amount: chartAmounts, color: colors);
    }

    if (isExpensesTabControllerInitialized) {
      _expensesCategoryTabController.dispose();
    }

    _expensesCategoryTabController = TabController(
        length: categoriesExpensesData['chartCurrencies'].length, vsync: this);
    isExpensesTabControllerInitialized = true;

    categoriesExpensesCurrencies = currencies;

    setState(() {
      areExpensesLoaded = true;
    });
  }

  Future<void> getCategoriesIncomes() async {
    if (categoriesIncomesStartDate == null ||
        categoriesIncomesEndDate == null) {
      return;
    }
    final categoriesIncomesData = await FinancesSummariesRepository(context)
        .getCategoriesIncomes(
            categoriesIncomesStartDate!, categoriesIncomesEndDate!);

    final List<String> labelsList = [];
    final List<String> currencies = [];

    for (var currency in categoriesIncomesData['chartCurrencies']) {
      currencies.add(currency.toString());
    }

    for (var i = 0; i < categoriesIncomesData['chartLabels'].length; i++) {
      labelsList.add(categoriesIncomesData['chartLabels'][i]);
    }

    categoriesIncomesLegendLables = labelsList;

    final chartData =
        categoriesIncomesData['chartData'] as Map<String, dynamic>;

    for (final entry in chartData.entries) {
      final List<String> categories = (entry.value['category'] as List)
          .map((category) => category.toString())
          .toList();
      final List<String> colors = (entry.value['color'] as List)
          .map((color) => color.toString())
          .toList();

      final List<List<double>> chartAmounts = [];

      for (final amounts in entry.value['amount']) {
        final List<double> responseAmount =
            (amounts as List).map((amount) => amount as double).toList();

        chartAmounts.add(responseAmount);
      }

      categoriesIncomesChartInfo[entry.key] = SummaryCurrencyInfo(
          category: categories, amount: chartAmounts, color: colors);
    }

    if (isIncomesTabControllerInitialized) {
      _incomesCategoryTabController.dispose();
    }

    _incomesCategoryTabController = TabController(
        length: categoriesIncomesData['chartCurrencies'].length, vsync: this);
    isIncomesTabControllerInitialized = true;

    categoriesIncomesCurrencies = currencies;

    setState(() {
      areIncomesLoaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Center(
            child: isLoading || !areExpensesLoaded
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : financesSummaries()));
  }

  financesSummaries() {
    return ListView(
      children: [
        Text(
          context.tr('__COMPONENTS__.SUMMARIES.ACCOUNTS_EXPENSES_CHART'),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        datesWidget('accountsExpenses', accountsExpensesStartDate,
            accountsExpensesEndDate, getAccountsExpenses),
        chartWidget(
            accountsExpensesLabels,
            accountsExpenses,
            accountsExpensesLegendLables,
            accountsExpensesColors,
            'accountExpenses'),
        chartLegendWidget(accountsExpensesLegendLables, accountsExpensesColors,
            'accountExpenses'),
        Text(
          context.tr('__COMPONENTS__.SUMMARIES.ACCOUNTS_INCOMES_CHART'),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        datesWidget('accountsIncomes', accountsIncomesStartDate,
            accountsIncomesEndDate, getAccountsIncomes),
        chartWidget(
            accountsIncomesLabels,
            accountsIncomes,
            accountsIncomesLegendLables,
            accountsIncomesColors,
            'accountIncomes'),
        chartLegendWidget(accountsIncomesLegendLables, accountsIncomesColors,
            'accountIncomes'),
        Text(
          context.tr('__COMPONENTS__.SUMMARIES.CATEGORIES_EXPENSES_CHART'),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        datesWidget('categoriesExpenses', categoriesExpensesStartDate,
            categoriesExpensesEndDate, getCategoriesExpenses),
        categoriesTabSelector(
            _expensesCategoryTabController, categoriesExpensesCurrencies),
        categoriesTabs(
            _expensesCategoryTabController, categoriesExpensesCurrencies, true),
        Text(
          context.tr('__COMPONENTS__.SUMMARIES.CATEGORIES_INCOMES_CHART'),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        datesWidget('categoriesIncomes', categoriesIncomesStartDate,
            categoriesIncomesEndDate, getCategoriesIncomes),
        categoriesTabSelector(
            _incomesCategoryTabController, categoriesIncomesCurrencies),
        categoriesTabs(
            _incomesCategoryTabController, categoriesIncomesCurrencies, false),
      ],
    );
  }

  List<DateTime> updateDates(DateTime? date, bool moveMonthBack) {
    final currentStartMonth = date?.month ?? DateTime.now().month;
    final currentStartYear = date?.year ?? DateTime.now().year;
    DateTime startDate;
    DateTime endDate;

    if (moveMonthBack) {
      startDate = DateTime(currentStartYear, currentStartMonth - 1, 1);
      endDate = DateTime(currentStartYear, currentStartMonth, 0);
    } else {
      startDate = DateTime(currentStartYear, currentStartMonth + 1, 1);
      endDate = DateTime(currentStartYear, currentStartMonth + 2, 0);
    }

    return [startDate, endDate];
  }

  Widget datesWidget(String chartType, DateTime? startDate, DateTime? endDate,
      Function() getInfo) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back_ios),
          onPressed: () async {
            setState(() {
              switch (chartType) {
                case 'accountsExpenses':
                  final newDates = updateDates(accountsExpensesStartDate, true);
                  accountsExpensesStartDate = newDates[0];
                  accountsExpensesEndDate = newDates[1];
                  break;
                case 'accountsIncomes':
                  final newDates = updateDates(accountsIncomesStartDate, true);
                  accountsIncomesStartDate = newDates[0];
                  accountsIncomesEndDate = newDates[1];
                  break;
                case 'categoriesExpenses':
                  final newDates =
                      updateDates(categoriesExpensesStartDate, true);
                  categoriesExpensesStartDate = newDates[0];
                  categoriesExpensesEndDate = newDates[1];
                  break;
                case 'categoriesIncomes':
                  final newDates =
                      updateDates(categoriesIncomesStartDate, true);
                  categoriesIncomesStartDate = newDates[0];
                  categoriesIncomesEndDate = newDates[1];
                  break;
              }
            });
            await getInfo();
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
                switch (chartType) {
                  case 'accountsExpenses':
                    if (accountsExpensesEndDate != null &&
                        picked.isAfter(accountsExpensesEndDate!)) {
                      accountsExpensesEndDate = picked;
                    }
                    accountsExpensesStartDate = picked;
                    break;
                  case 'accountsIncomes':
                    if (accountsIncomesEndDate != null &&
                        picked.isAfter(accountsIncomesEndDate!)) {
                      accountsIncomesEndDate = picked;
                    }
                    accountsIncomesStartDate = picked;
                    break;
                  case 'categoriesExpenses':
                    if (categoriesExpensesEndDate != null &&
                        picked.isAfter(categoriesExpensesEndDate!)) {
                      categoriesExpensesEndDate = picked;
                    }
                    categoriesExpensesStartDate = picked;
                    break;
                  case 'categoriesIncomes':
                    if (categoriesIncomesEndDate != null &&
                        picked.isAfter(categoriesIncomesEndDate!)) {
                      categoriesIncomesEndDate = picked;
                    }
                    categoriesIncomesStartDate = picked;
                    break;
                }
              });
            }
            await getInfo();
          },
          child: Text(
              '${startDate?.day.toString().padLeft(2, '0')}/${startDate?.month.toString().padLeft(2, '0')}/${startDate?.year}'),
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
                switch (chartType) {
                  case 'accountsExpenses':
                    if (accountsExpensesStartDate != null &&
                        picked.isBefore(accountsExpensesStartDate!)) {
                      accountsExpensesStartDate = picked;
                    }
                    accountsExpensesEndDate = picked;
                    break;
                  case 'accountsIncomes':
                    if (accountsIncomesStartDate != null &&
                        picked.isBefore(accountsIncomesStartDate!)) {
                      accountsIncomesStartDate = picked;
                    }
                    accountsIncomesEndDate = picked;
                    break;
                  case 'categoriesExpenses':
                    if (categoriesExpensesStartDate != null &&
                        picked.isBefore(categoriesExpensesStartDate!)) {
                      categoriesExpensesStartDate = picked;
                    }
                    categoriesExpensesEndDate = picked;
                    break;
                  case 'categoriesIncomes':
                    if (categoriesIncomesStartDate != null &&
                        picked.isBefore(categoriesIncomesStartDate!)) {
                      categoriesIncomesStartDate = picked;
                    }
                    categoriesIncomesEndDate = picked;
                    break;
                }
              });
              await getInfo();
            }
          },
          child: Text(
            '${endDate?.day.toString().padLeft(2, '0')}/${endDate?.month.toString().padLeft(2, '0')}/${endDate?.year}',
          ),
        ),
        IconButton(
          icon: Icon(Icons.arrow_forward_ios),
          onPressed: () async {
            setState(() {
              switch (chartType) {
                case 'accountsExpenses':
                  final newDates =
                      updateDates(accountsExpensesStartDate, false);
                  accountsExpensesStartDate = newDates[0];
                  accountsExpensesEndDate = newDates[1];
                  break;
                case 'accountsIncomes':
                  final newDates = updateDates(accountsIncomesStartDate, false);
                  accountsIncomesStartDate = newDates[0];
                  accountsIncomesEndDate = newDates[1];
                  break;
                case 'categoriesExpenses':
                  final newDates =
                      updateDates(categoriesExpensesStartDate, false);
                  categoriesExpensesStartDate = newDates[0];
                  categoriesExpensesEndDate = newDates[1];
                  break;
                case 'categoriesIncomes':
                  final newDates =
                      updateDates(categoriesIncomesStartDate, false);
                  categoriesIncomesStartDate = newDates[0];
                  categoriesIncomesEndDate = newDates[1];
                  break;
              }
            });

            await getInfo();
          },
        ),
      ],
    );
  }

  Widget chartWidget(
      Map<double, String> labels,
      Map<String, List<FlSpot>> dataSpots,
      List<String> legendLabels,
      Map<String, String> labelsColors,
      String chartType) {
    double reservedSizeAmount = 50;

    if (legendLabels.isEmpty) {
      reservedSizeAmount = 0;
    }
    if (legendLabels.isNotEmpty && labels[0.0] != null) {
      if (labels[0.0]!.contains('Week')) {
        reservedSizeAmount = 80;
      }
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Container(
        height: 600,
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        child: LineChart(
          LineChartData(
              titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 41),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: reservedSizeAmount,
                      getTitlesWidget: (value, meta) {
                        if (legendLabels.isEmpty) {
                          return Container();
                        }
                        final labelValue = labels[value] == null
                            ? ''
                            : labels[value]!.replaceAll('Week ', '');
                        return Transform.rotate(
                          angle: -0.8,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 20, right: 48),
                            child: Text(
                              labelValue,
                              style: TextStyle(
                                  fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: AxisTitles(
                      sideTitles: SideTitles(
                    showTitles: false,
                  )),
                  rightTitles: AxisTitles(sideTitles: SideTitles())),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.black),
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                ),
              ),
              lineBarsData: legendLabels.map((label) {
                if (chartType == 'accountExpenses' &&
                    accountExpensesDisabledAccount.contains(label)) {
                  return LineChartBarData();
                } else if (chartType == 'accountIncomes' &&
                    accountIncomesDisabledAccount.contains(label)) {
                  return LineChartBarData();
                }
                if (labelsColors[label] == null) {
                  return LineChartBarData();
                }
                final color = labelsColors[label].toString();
                final List<String> rgb =
                    color.substring(4, color.length - 1).split(', ');
                return LineChartBarData(
                  spots: dataSpots[label]!,
                  isCurved: false,
                  color: Color.fromARGB(255, int.parse(rgb[0]),
                      int.parse(rgb[1]), int.parse(rgb[2])),
                  barWidth: 3,
                  isStrokeCapRound: true,
                  belowBarData: BarAreaData(
                    show: false,
                  ),
                );
              }).toList()),
        ),
      ),
    );
  }

  Widget chartLegendWidget(List<String> legendLabels,
      Map<String, String> labelsColors, String legendType) {
    if (legendLabels.isEmpty) {
      return Container();
    }

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0, right: 8.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: legendLabels.map((label) {
              if (labelsColors[label] == null) {
                return Container();
              }
              final color = labelsColors[label].toString();
              final List<String> rgb =
                  color.substring(4, color.length - 1).split(', ');

              bool textStrike = false;

              if (legendType == 'accountExpenses' &&
                  accountExpensesDisabledAccount.contains(label)) {
                textStrike = true;
              } else if (legendType == 'accountIncomes' &&
                  accountIncomesDisabledAccount.contains(label)) {
                textStrike = true;
              }

              return InkWell(
                onTap: () {
                  if (legendType == 'accountExpenses') {
                    final tempArray = accountExpensesDisabledAccount;
                    tempArray.contains(label)
                        ? tempArray.remove(label)
                        : tempArray.add(label);
                    setState(() {
                      accountExpensesDisabledAccount = tempArray;
                    });
                  } else if (legendType == 'accountIncomes') {
                    final tempArray = accountIncomesDisabledAccount;
                    tempArray.contains(label)
                        ? tempArray.remove(label)
                        : tempArray.add(label);
                    setState(() {
                      accountIncomesDisabledAccount = tempArray;
                    });
                  }
                },
                child: Row(
                  children: [
                    SizedBox(width: 8),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, int.parse(rgb[0]),
                            int.parse(rgb[1]), int.parse(rgb[2])),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(
                      width: 8,
                    ),
                    Text(
                      utf8.decode(label.codeUnits),
                      style: TextStyle(
                        decoration: textStrike
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    )
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget categoriesTabSelector(
      TabController tabController, List<String> currenciesList) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(16),
        child: TabBar(
            controller: tabController,
            tabs: currenciesList
                .map((currency) =>
                    Tab(text: utf8.decode(context.tr(currency).codeUnits)))
                .toList()),
      ),
    );
  }

  Widget categoriesTabs(TabController tabController,
      List<String> currenciesList, bool isExpenses) {
    if (currenciesList.isEmpty) {
      return Container();
    }
    for (final currency in currenciesList) {
      if (isExpenses && categoryExpensesDisabledCategories[currency] == null) {
        categoryExpensesDisabledCategories[currency] = [];
      } else if (!isExpenses &&
          categoryIncomesDisabledCategories[currency] == null) {
        categoryIncomesDisabledCategories[currency] = [];
      }
    }
    return SizedBox(
        height: 605,
        child: TabBarView(
          controller: tabController,
          children: currenciesList
              .map((currency) => Tab(
                      child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: isExpenses
                        ? [
                            categoryTab(
                                currency,
                                SummaryChartModel(
                                    chartData: categoriesExpensesChartInfo,
                                    chartLabels: categoriesExpensesLegendLables,
                                    chartCurrencies:
                                        categoriesExpensesCurrencies),
                                true),
                            categoryTabLegend(
                                currency, categoriesExpensesChartInfo, true)
                          ]
                        : [
                            categoryTab(
                                currency,
                                SummaryChartModel(
                                    chartData: categoriesIncomesChartInfo,
                                    chartLabels: categoriesIncomesLegendLables,
                                    chartCurrencies:
                                        categoriesIncomesCurrencies),
                                false),
                            categoryTabLegend(
                                currency, categoriesIncomesChartInfo, false)
                          ],
                  )))
              .toList(),
        ));
  }

  Widget categoryTabLegend(String currency,
      Map<String, SummaryCurrencyInfo> chartData, bool isExpenses) {
    final chartInformation = chartData[currency];

    if (chartInformation == null) {
      return Container();
    }

    Map<String, String> categoryColorMap = {};

    for (var i = 0; i < chartInformation.category.length; i++) {
      categoryColorMap[chartInformation.category[i]] =
          chartInformation.color[i];
    }

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 8.0, bottom: 8.0, right: 8.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints:
                BoxConstraints(minWidth: MediaQuery.of(context).size.width),
            child: Row(
              children: chartInformation.category.map((category) {
                if (categoryColorMap[category] == null) {
                  return Container();
                }
                final color = categoryColorMap[category].toString();
                final List<String> rgb =
                    color.substring(4, color.length - 1).split(', ');

                bool textStrike = false;

                if (isExpenses &&
                    categoryExpensesDisabledCategories[currency]!
                        .contains(category)) {
                  textStrike = true;
                } else if (!isExpenses &&
                    categoryIncomesDisabledCategories[currency]!
                        .contains(category)) {
                  textStrike = true;
                }

                return InkWell(
                  onTap: () {
                    if (isExpenses) {
                      final tempArray =
                          categoryExpensesDisabledCategories[currency]!;
                      tempArray.contains(category)
                          ? tempArray.remove(category)
                          : tempArray.add(category);
                      setState(() {
                        categoryExpensesDisabledCategories[currency] =
                            tempArray;
                      });
                    } else {
                      final tempArray =
                          categoryIncomesDisabledCategories[currency]!;
                      tempArray.contains(category)
                          ? tempArray.remove(category)
                          : tempArray.add(category);

                      final tempMap = categoryIncomesDisabledCategories;
                      tempMap[currency] = tempArray;
                      setState(() {
                        categoryIncomesDisabledCategories = tempMap;
                      });
                    }
                  },
                  child: Row(
                    children: [
                      SizedBox(width: 8),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Color.fromARGB(255, int.parse(rgb[0]),
                              int.parse(rgb[1]), int.parse(rgb[2])),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      SizedBox(
                        width: 8,
                      ),
                      Text(
                        utf8.decode(category.codeUnits),
                        style: TextStyle(
                          decoration: textStrike
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      )
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget categoryTab(
      String currency, SummaryChartModel chartData, bool isExpenses) {
    if (!chartData.chartData.containsKey(currency)) {
      return Card();
    }
    final summaryChartData = chartData.chartData[currency]!;

    double reservedSizeAmount = 50;

    final legendLabels = summaryChartData.category;
    final chartLabels = chartData.chartLabels;

    Map<double, String> chartLabelsMap = {};
    Map<String, List<FlSpot>> chartDataMap = {};
    Map<String, String> chartLabelsColorsMap = {};

    for (var i = 0; i < chartLabels.length; i++) {
      chartLabelsMap[i.toDouble()] = chartLabels[i];
    }

    for (var i = 0; i < legendLabels.length; i++) {
      final categoryName = legendLabels[i];
      int counter = 0;
      chartDataMap[categoryName] = summaryChartData.amount[i].map((amount) {
        final spot = FlSpot(counter.toDouble(), amount);
        counter++;
        return spot;
      }).toList();
      chartLabelsColorsMap[categoryName] = summaryChartData.color[i];
    }

    if (legendLabels.isEmpty) {
      reservedSizeAmount = 0;
    }
    if (legendLabels.isNotEmpty && chartLabelsMap[0.0] != null) {
      if (chartLabelsMap[0.0]!.contains('Week')) {
        reservedSizeAmount = 80;
      }
    }
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
      ),
      child: SizedBox(
        height: 550,
        child: Container(
          height: 550,
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          child: LineChart(
            LineChartData(
                titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 41),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: reservedSizeAmount,
                        getTitlesWidget: (value, meta) {
                          if (legendLabels.isEmpty) {
                            return Container();
                          }
                          final labelValue = chartLabelsMap[value] == null
                              ? ''
                              : chartLabelsMap[value]!.replaceAll('Week ', '');
                          return Transform.rotate(
                            angle: -0.8,
                            child: Padding(
                              padding:
                                  const EdgeInsets.only(top: 20, right: 48),
                              child: Text(
                                labelValue,
                                style: TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                        sideTitles: SideTitles(
                      showTitles: false,
                    )),
                    rightTitles: AxisTitles(sideTitles: SideTitles())),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.black),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                  ),
                ),
                lineBarsData: legendLabels.map((label) {
                  if (chartLabelsColorsMap[label] == null) {
                    return LineChartBarData();
                  }

                  if (isExpenses &&
                      categoryExpensesDisabledCategories[currency]!
                          .contains(label)) {
                    return LineChartBarData();
                  } else if (!isExpenses &&
                      categoryIncomesDisabledCategories[currency]!
                          .contains(label)) {
                    return LineChartBarData();
                  }

                  final color = chartLabelsColorsMap[label].toString();
                  final List<String> rgb =
                      color.substring(4, color.length - 1).split(', ');
                  return LineChartBarData(
                    spots: chartDataMap[label]!,
                    isCurved: false,
                    color: Color.fromARGB(255, int.parse(rgb[0]),
                        int.parse(rgb[1]), int.parse(rgb[2])),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    belowBarData: BarAreaData(
                      show: false,
                    ),
                  );
                }).toList()),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _expensesCategoryTabController.dispose();
    _incomesCategoryTabController.dispose();
    super.dispose();
  }
}
