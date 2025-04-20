import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/api/subscriptions_api.dart';
import 'package:lifie_mobile/data/repositories/details/details_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/account_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/credits_repository.dart';
import 'package:lifie_mobile/shared/widgets/action_bar_widget.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:lifie_mobile/core/utils/logger.dart';

class CreditsDetailsPage extends StatefulWidget {
  final String? objectID;

  const CreditsDetailsPage({
    Key? key,
    this.objectID,
  }) : super(key: key);

  @override
  State<CreditsDetailsPage> createState() => _CreditsDetailsPageState();
}

class _CreditsDetailsPageState extends State<CreditsDetailsPage> {
  double totalPaidAmount = 0.0;
  List<dynamic> creditsPayments = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();

    if (widget.objectID != null) {
      getCreditDetails();
      getCreditPayments();
    }
    isLoading = false;
  }

  Future<void> getCreditDetails() async {
    final response = await DetailsRepository(context)
        .getFinanceCreditDetails(widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        totalPaidAmount = data['data'];
      });
    }
  }

  Future<void> getCreditPayments() async {
    final response = await FinancesCreditsRepository(context)
        .getCreditPayments(widget.objectID!);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      setState(() {
        creditsPayments = data['data'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.objectID == null) {
      return BaseLoggedWidget(body: Container());
    }

    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : financesCreditDetails()));
  }

  financesCreditDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () {
            context.go('/finances/credits');
          },
          child: Icon(Icons.arrow_back),
        ),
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
                    context.tr('__DETAILS__.CREDIT.TOTAL_AMOUNT_PAID'),
                    style: TextStyle(fontSize: 20),
                  ),
                  subtitle: Text(
                    totalPaidAmount.toString(),
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.only(top: 8, left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.CREDIT_PAYMENTS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Expanded(
            child: ListView(
          children: [
            ...creditsPayments
                .map((creditPayment) => creditPaymentCard(creditPayment))
          ],
        ))
      ],
    );
  }

  creditPaymentCard(creditPayment) {
    print(creditPayment);
    return Card(
      margin: EdgeInsets.only(left: 8, right: 8, bottom: 12),
      child: Container(
        padding: EdgeInsets.all(8),
        child: Row(
          children: [
            Text(
              creditPayment['date'],
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(' - '),
            Text(
              double.parse(creditPayment['amount'].toString())
                  .toStringAsFixed(2),
              style: const TextStyle(fontSize: 16),
            )
          ],
        ),
      ),
    );
  }
}
