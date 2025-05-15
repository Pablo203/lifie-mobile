import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/dashboard_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:lifie_mobile/utils/color_utils.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Map<String, dynamic> totalMonthExpenses = {};
  Map<String, dynamic> totalMonthIncomes = {};
  Map<String, dynamic> totalAccountsState = {};

  Map<double, String> labels = {};
  List<FlSpot> expenses = [];
  List<FlSpot> incomes = [];

  List<String> datasetsLabels = [];

  List<LineChartBarData> dashboardData = [];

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
      final Map<String, dynamic> accountState =
          await dashboardRepository.getAccountsState();
      final Map<String, dynamic> totalExpenses =
          await dashboardRepository.getTotalExpensesForMonth();
      final Map<String, dynamic> totalIncomes =
          await dashboardRepository.getTotalIncomessForMonth();

      dynamic dashboardChartData =
          await dashboardRepository.getDashboardChartData();

      final List<String> dashboardLabels =
          List<String>.from(dashboardChartData['data'][1]);

      final List<Map<String, dynamic>> dashboardDatasets =
          (dashboardChartData['data'][0] as List<dynamic>)
              .map((e) => e as Map<String, dynamic>)
              .toList();

      for (final Map<String, dynamic> dataset in dashboardDatasets) {
        datasetsLabels.add(dataset['datasetLabel']);
        double counter = 0;
        final spots = (dataset['datasetData'] as List<dynamic>).map((spot) {
          final double spotValue =
              spot.runtimeType == int ? spot.toDouble() : spot;

          final chartSpot = FlSpot(counter, spotValue);
          counter++;
          return chartSpot;
        });

        dashboardData.add(LineChartBarData(
            spots: spots.toList(),
            isCurved: false,
            color: ColorUtils.getColorFromString(dataset['datasetColor']),
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(show: false)));
      }

      for (var i = 0; i < dashboardLabels.length; i++) {
        labels[i.toDouble()] = dashboardLabels[i];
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
                  subtitle: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: totalAccountsState.entries.map((entry) {
                        final String currency =
                            entry.key == 'empty' ? '' : entry.key;
                        return Text('${entry.value} $currency',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w500));
                      }).toList()),
                ),
              ],
            ),
          ),
        ),
        InkWell(
          onTap: () => context.go('/finances/expenses'),
          child: Card(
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
                    subtitle: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: totalMonthExpenses.entries.map((entry) {
                          final String currency =
                              entry.key == 'empty' ? '' : entry.key;
                          return Text('${entry.value} $currency',
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w500));
                        }).toList()),
                  ),
                ],
              ),
            ),
          ),
        ),
        InkWell(
          onTap: () => context.go('/finances/incomes'),
          child: Card(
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
                    subtitle: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: totalMonthIncomes.entries.map((entry) {
                          final String currency =
                              entry.key == 'empty' ? '' : entry.key;
                          return Text('${entry.value} $currency',
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.w500));
                        }).toList()),
                  ),
                ],
              ),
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
            padding: const EdgeInsets.only(
                left: 16.0, right: 48.0, top: 16.0, bottom: 16.0),
            child: LineChart(
              LineChartData(
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (List<LineBarSpot> touchedSpots) {
                        touchedSpots.sort((a, b) {
                          final aIndex = dashboardData.indexOf(a.bar);
                          final bIndex = dashboardData.indexOf(b.bar);
                          return aIndex.compareTo(bIndex);
                        });

                        return touchedSpots.map((barSpot) {
                          final label = datasetsLabels[barSpot.barIndex];
                          return LineTooltipItem(
                              '$label\n${barSpot.y.toStringAsFixed(1)}',
                              TextStyle(
                                color: barSpot.bar.gradient?.colors.first ??
                                    barSpot.bar.color ??
                                    Colors.blueGrey,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ));
                        }).toList();
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles:
                            SideTitles(showTitles: true, reservedSize: 41),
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
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      topTitles:
                          AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false))),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: Colors.black),
                  ),
                  lineBarsData: dashboardData),
            ),
          ),
        ),
      ],
    );
  }
}
