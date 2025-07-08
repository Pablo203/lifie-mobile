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
    return Container(
        margin: EdgeInsets.only(top: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: InkWell(
                onTap: () => context.go('/finances/expenses'),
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
                                  top:
                                      BorderSide(color: Colors.red, width: 2))),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            context.tr(
                                '__COMPONENTS__.GENERAL_DASHBOARD.EXPENSES'),
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w600),
                          ),
                        ),
                        SizedBox(height: 8),
                        ...totalMonthExpenses.entries.map((entry) {
                          final String currency =
                              entry.key == 'empty' ? '' : entry.key;
                          return Text('${entry.value} $currency',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w500));
                        })
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () => context.go('/finances/accounts'),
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
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            context
                                .tr('__COMPONENTS__.GENERAL_DASHBOARD.STATE'),
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w600),
                          ),
                        ),
                        SizedBox(height: 8),
                        ...totalAccountsState.entries.map((entry) {
                          final String currency =
                              entry.key == 'empty' ? '' : entry.key;
                          return Text('${entry.value} $currency',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w500));
                        })
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () => context.go('/finances/incomes'),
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
                                      color: Colors.green, width: 2))),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            context
                                .tr('__COMPONENTS__.GENERAL_DASHBOARD.INCOMES'),
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w600),
                          ),
                        ),
                        SizedBox(height: 8),
                        ...totalMonthIncomes.entries.map((entry) {
                          final String currency =
                              entry.key == 'empty' ? '' : entry.key;
                          return Text('${entry.value} $currency',
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w500));
                        })
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ));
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
                left: 12.0, right: 12.0, top: 16.0, bottom: 16.0),
            child: LineChart(
              LineChartData(
                  minY: 0,
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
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
                            SideTitles(showTitles: true, reservedSize: 49),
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
                          sideTitles:
                              SideTitles(showTitles: true, reservedSize: 49))),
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
