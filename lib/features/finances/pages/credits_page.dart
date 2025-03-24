import 'package:flutter/material.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class CreditsPage extends StatefulWidget {
  const CreditsPage({super.key});

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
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
                    : financesCredits()));
  }

  financesCredits() {
    return ListView(
      children: [],
    );
  }
}
