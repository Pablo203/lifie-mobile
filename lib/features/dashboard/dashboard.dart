import 'package:flutter/material.dart';
import 'package:lifie_mobile/data/repositories/dashboard_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:easy_localization/easy_localization.dart';

class MyData {
  final List<List<double>> numbers;
  final List<String> labels;

  MyData({required this.numbers, required this.labels});
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  double totalMonthExpenses = 0;
  double totalMonthIncomes = 0;
  double totalAccountsState = 0;

  Map<double, String> labels = {};
  List<FlSpot> expenses = [];
  List<FlSpot> incomes = [];

  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  Future<void> fetchDashboardData() async {
    try {
      DashboardRepository dashboardRepository = DashboardRepository(context);
      final accountState = await dashboardRepository.getAccountsState();
      final totalExpenses =
          await dashboardRepository.getTotalExpensesForMonth();
      final totalIncomes = await dashboardRepository.getTotalIncomessForMonth();

      dynamic dashboardData = await dashboardRepository.getDashboardChartData();

      final List<String> dashboardLabels =
          List<String>.from(dashboardData['data'][1]);
      final List<double> expensesData = [];
      final List<double> incomesData = [];

      for (final expense in dashboardData['data'][0][0]) {
        final castExpense =
            expense.runtimeType == int ? expense.toDouble() : expense;
        expensesData.add(castExpense);
      }

      for (final income in dashboardData['data'][0][1]) {
        final castIncome =
            income.runtimeType == int ? income.toDouble() : income;
        incomesData.add(castIncome);
      }

      for (var i = 0; i < dashboardLabels.length; i++) {
        labels[i.toDouble()] = dashboardLabels[i];
        expenses.add(FlSpot(i.toDouble(), expensesData[i]));
        incomes.add(FlSpot(i.toDouble(), incomesData[i]));
      }

      setState(() {
        totalAccountsState = accountState;
        totalMonthExpenses = totalExpenses;
        totalMonthIncomes = totalIncomes;
        isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : dashboard()));
  }

  dashboard() {
    return ListView(
      children: [financesCards(), dashboardChart()],
    );
  }

  financesCards() {
    return Column(
      children: [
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
                    context.tr('__COMPONENTS__.GENERAL_DASHBOARD.STATE'),
                    style: TextStyle(fontSize: 20),
                  ),
                  subtitle: Text(
                    totalAccountsState.toString(),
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
                    context.tr('__COMPONENTS__.GENERAL_DASHBOARD.EXPENSES'),
                    style: TextStyle(fontSize: 20),
                  ),
                  subtitle: Text(
                    totalMonthExpenses.toString(),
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
                        color: Color.fromARGB(255, 183, 255, 190),
                        borderRadius: BorderRadius.all(Radius.circular(50))),
                    child: const Icon(Icons.attach_money,
                        size: 40, color: Color.fromARGB(255, 41, 131, 44)),
                  ),
                  title: Text(
                    context.tr('__COMPONENTS__.GENERAL_DASHBOARD.INCOMES'),
                    style: TextStyle(fontSize: 20),
                  ),
                  subtitle: Text(
                    totalMonthIncomes.toString(),
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  dashboardChart() {
    return Column(
      children: [
        Card(
          elevation: 3,
          child: Container(
            height: 300,
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            child: LineChart(
              LineChartData(
                titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles:
                          SideTitles(showTitles: true, reservedSize: 32),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          return Transform.rotate(
                            angle: -0.5,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 48),
                              child: Text(
                                labels[value] ?? "",
                                style: TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        AxisTitles(sideTitles: SideTitles(showTitles: false))),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(color: Colors.black),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: expenses,
                    isCurved: false,
                    color: Colors.red,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    belowBarData: BarAreaData(
                      show: false,
                    ),
                  ),
                  LineChartBarData(
                    spots: incomes,
                    isCurved: false,
                    color: Colors.green,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    belowBarData: BarAreaData(
                      show: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
