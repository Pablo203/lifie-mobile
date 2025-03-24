import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class SummariesPage extends StatefulWidget {
  const SummariesPage({super.key});

  @override
  State<SummariesPage> createState() => _SummariesPageState();
}

class _SummariesPageState extends State<SummariesPage> {
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    isLoading = false;
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : financesSummaries()));
  }

  financesSummaries() {
    return ListView(
      children: [],
    );
  }
}
