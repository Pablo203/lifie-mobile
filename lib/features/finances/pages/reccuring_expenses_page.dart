import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class ReccuringExpensesPage extends StatefulWidget {
  const ReccuringExpensesPage({super.key});

  @override
  State<ReccuringExpensesPage> createState() => _ReccuringExpensesPageState();
}

class _ReccuringExpensesPageState extends State<ReccuringExpensesPage> {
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
                    : financesReccuringExpenses()));
  }

  financesReccuringExpenses() {
    return ListView(
      children: [],
    );
  }
}
