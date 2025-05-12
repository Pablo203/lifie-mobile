class SummaryCurrencyInfo {
  final List<String> category;
  final List<List<double>> amount;
  final List<String> color;

  SummaryCurrencyInfo(
      {required this.category, required this.amount, required this.color});
}

class SummaryChartModel {
  final Map<String, SummaryCurrencyInfo> chartData;
  final List<String> chartLabels;
  final List<String> chartCurrencies;

  SummaryChartModel(
      {required this.chartData,
      required this.chartLabels,
      required this.chartCurrencies});
}
