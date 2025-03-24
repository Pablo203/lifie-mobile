import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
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
                    : financesAccounts()));
  }

  financesAccounts() {
    return ListView(
      children: [],
    );
  }
}
