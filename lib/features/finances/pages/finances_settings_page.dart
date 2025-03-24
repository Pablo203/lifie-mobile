import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class FinancesSettingsPage extends StatefulWidget {
  const FinancesSettingsPage({super.key});

  @override
  State<FinancesSettingsPage> createState() => _FinancesSettingsPageState();
}

class _FinancesSettingsPageState extends State<FinancesSettingsPage> {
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
                    : financesSettings()));
  }

  financesSettings() {
    return ListView(
      children: [],
    );
  }
}
