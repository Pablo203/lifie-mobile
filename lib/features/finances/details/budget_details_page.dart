import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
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

      budgetCategoryID = data['data'][0]['category'];
      if (pageContext.mounted) {
        final expensesResponse = await Api(context: pageContext)
            .finances
            .expense
            .getTotalExpensesForMonthByCategoryRequest(budgetCategoryID);
        if (expensesResponse.statusCode == 200) {
          final expensesData = json.decode(expensesResponse.body);
          print(expensesData);

          setState(() {
            expensesForMonth = double.tryParse(
                expensesData['data']['total_expenses'].toString())!;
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
                    : financesBudgetHistory()));
  }

  financesBudgetHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () {
            context.go('/finances/budgets');
          },
          child: Icon(Icons.arrow_back),
        ),
        Card(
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
                    context.tr('__DETAILS__.BUDGET.BUDGET_AMOUNT'),
                    style: TextStyle(fontSize: 20),
                  ),
                  subtitle: Text(
                    budgetForMonth.toString(),
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
        Card(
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
                    context.tr('__DETAILS__.BUDGET.EXPENSES_MONTH'),
                    style: TextStyle(fontSize: 20),
                  ),
                  subtitle: Text(
                    expensesForMonth.toString(),
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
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
      ],
    );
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
