import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class AccountsTransfersPage extends StatefulWidget {
  const AccountsTransfersPage({super.key});

  @override
  State<AccountsTransfersPage> createState() => _AccountsTransfersPageState();
}

class _AccountsTransfersPageState extends State<AccountsTransfersPage> {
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
                    : financesAccountsTransfers()));
  }

  financesAccountsTransfers() {
    return ListView(
      children: [],
    );
  }
}
