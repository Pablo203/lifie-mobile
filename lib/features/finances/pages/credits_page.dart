import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/data/repositories/finances/credits_repository.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class CreditsPage extends StatefulWidget {
  const CreditsPage({super.key});

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
  bool isLoading = true;
  String? error;

  List<dynamic> credits = [];

  @override
  void initState() {
    super.initState();
    getCredits();
    isLoading = false;
  }

  Future<void> getCredits() async {
    final response = await FinancesCreditsRepository(context).getCredits();

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        credits = data['data'];
      });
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
                    : financesCredits()));
  }

  financesCredits() {
    return Stack(
      children: [
        Container(
          margin: EdgeInsets.only(top: 88),
          child: RefreshIndicator(
            onRefresh: getCredits,
            child: ListView(
              children: [...credits.map((credit) => creditCard(credit))],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.only(top: 12, left: 12),
          margin: EdgeInsets.only(top: 45),
          child: Text(context.tr('__DATAGRIDS__.NAMES.CREDITS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        ActionBarWidget(
            viewName: 'financesCredits', onStateChanged: getCredits),
      ],
    );
  }

  Widget creditCard(credit) {
    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: InkWell(
        onTap: () {
          final creditID = credit['id'];
          context.go('/finances/credits/$creditID');
        },
        child: Container(
          padding: EdgeInsets.all(8),
          child: Row(
            children: [
              // Container(
              //   decoration: const BoxDecoration(
              //       borderRadius: BorderRadius.all(Radius.circular(50))),
              //   child: Icon(
              //     reccuringExpense['is_active'] ? Icons.check : Icons.close,
              //     size: 40,
              //   ),
              // ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      credit['name'],
                      style: const TextStyle(fontSize: 16),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      credit['amount'].toString(),
                      style: const TextStyle(fontSize: 14),
                    )
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final response = await FinancesCreditsRepository(context)
                      .deleteCredit(credit['id']);

                  if (response) {
                    await getCredits();
                  }
                },
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      context.tr('__COMPONENTS__.DATAGRID.DELETE'),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
