import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/data/repositories/details/details_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/budget_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:percent_indicator/percent_indicator.dart';

class BudgetDetailsPage extends StatefulWidget {
  final String? objectID;

  const BudgetDetailsPage({
    Key? key,
    this.objectID,
  }) : super(key: key);

  @override
  State<BudgetDetailsPage> createState() => _BudgetDetailsPageState();
}

class _BudgetDetailsPageState extends State<BudgetDetailsPage> {
  String budgetCategoryID = '';
  double budgetForMonth = 0.0;
  double expensesForMonth = 0.0;
  List<dynamic> budgetHistoryRecords = [];
  bool isLoading = true;
  String? error;
  Color categoryColor = Colors.transparent;
  String categoryName = '';

  @override
  void initState() {
    super.initState();

    if (widget.objectID != null) {
      getBudgetDetails();
      getBudgetHistory();
    }
    isLoading = false;
  }

  Future<void> getBudgetDetails() async {
    BuildContext pageContext = context;
    final response = await DetailsRepository(pageContext)
        .getFinanceBudgetDetails(widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      Color catColor = Colors.transparent;
      String catName = '';

      budgetCategoryID = data['data'][0]['category'];
      if (pageContext.mounted) {
        final expensesResponse = await Api(context: pageContext)
            .finances
            .expense
            .getTotalExpensesForMonthByCategoryRequest(budgetCategoryID);
        final categoryResponse = await Api(context: pageContext)
            .getEditObjectByID(URLS.finances.categories.byID, budgetCategoryID);

        if (categoryResponse.statusCode == 200) {
          final categoryData = json.decode(categoryResponse.body);

          catName = categoryData['data'][0]['name'];
          String dataColor = categoryData['data'][0]['color'];
          dataColor = dataColor.replaceAll(' ', '');
          dataColor = dataColor.substring(4, dataColor.length - 1);
          final List<String> rgb = dataColor.split(',');

          catColor = Color.fromARGB(
              255, int.parse(rgb[0]), int.parse(rgb[1]), int.parse(rgb[2]));
        }

        if (expensesResponse.statusCode == 200) {
          final expensesData = json.decode(expensesResponse.body);

          setState(() {
            expensesForMonth = double.tryParse(
                expensesData['data']['total_expenses'].toString())!;
            categoryName = catName;
            categoryColor = catColor;
          });
        }
      }
      setState(() {
        budgetForMonth = double.tryParse(data['data'][0]['amount'].toString())!;
      });
    }
  }

  Future<void> getBudgetHistory() async {
    final response = await FinancesBudgetRepository(context)
        .getBudgetHistory(widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        budgetHistoryRecords = data['data'];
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
                    : financesBudgetDetails()));
  }

  financesBudgetDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () {
            context.go('/finances/budgets');
          },
          child: Icon(Icons.arrow_back),
        ),
        budgetHistoryCategoryInfo(),
        budgetProgressInfo(),
        budgetProgress(),
        ...budgetHistory()
      ],
    );
  }

  budgetHistoryCategoryInfo() {
    return Center(
      child: Text(
        utf8.decode(categoryName.codeUnits),
        textAlign: TextAlign.center,
        style: TextStyle(
            decoration: TextDecoration.underline,
            decorationColor: categoryColor,
            fontSize: 32,
            decorationThickness: 2.5),
      ),
    );
  }

  budgetProgressInfo() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Center(
        child: Text(
            '${expensesForMonth.toString()} / ${budgetForMonth.toString()}',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
      ),
    );
  }

  budgetProgress() {
    MaterialColor color;
    double progress =
        double.parse((expensesForMonth / budgetForMonth).toStringAsFixed(2));

    if (progress.isNaN) {
      progress = 0;
    }
    if (progress >= 1.0) {
      color = Colors.red;
    } else if (progress >= 0.66) {
      color = Colors.amber;
    } else if (progress >= 0.33) {
      color = Colors.blue;
    } else {
      color = Colors.green;
    }
    return Container(
        margin: EdgeInsets.only(left: 32, right: 32),
        child: LinearProgressIndicator(
          value: progress,
          color: color,
          minHeight: 15,
          borderRadius: BorderRadius.all(Radius.circular(32)),
        ));
  }

  List<Widget> budgetHistory() {
    return [
      Container(
        padding: const EdgeInsets.only(top: 8, left: 12, bottom: 4),
        child: Text(context.tr('__DATAGRIDS__.NAMES.BUDGET_HISTORY'),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      Expanded(
          child: ListView(
        children: [
          ...budgetHistoryRecords
              .map((budgetHistory) => budgetHistoryCard(budgetHistory))
        ],
      ))
    ];
  }

  budgetHistoryCard(budgetHistory) {
    final percent = budgetHistory['progress'] / 100;
    MaterialColor color;

    if (percent >= 1.0) {
      color = Colors.red;
    } else if (percent >= 0.66) {
      color = Colors.amber;
    } else if (percent >= 0.33) {
      color = Colors.blue;
    } else {
      color = Colors.green;
    }

    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: Container(
        padding: EdgeInsets.all(8),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              child: CircularPercentIndicator(
                radius: 30.0,
                lineWidth: 5.0,
                percent: percent > 1.0 ? 1.0 : percent,
                center: Text(budgetHistory['progress'].toString()),
                progressColor: color,
              ),
            ),
            SizedBox(
              width: 10,
            ),
            Text(
              budgetHistory['date'],
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(' - '),
            Text(
              double.parse(budgetHistory['amount'].toString())
                  .toStringAsFixed(2),
              style: const TextStyle(fontSize: 16),
            )
          ],
        ),
      ),
    );
  }
}
