import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/data/repositories/details/details_repository.dart';
import 'package:lifie_mobile/data/repositories/finances/credits_repository.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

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
  dynamic creditData;
  String creditName = '';
  String accountName = '';
  String categoryName = '';

  @override
  void initState() {
    super.initState();

    if (widget.objectID != null) {
      getCreditDetails();
      getCreditData();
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

  Future<void> getCreditData() async {
    final response = await Api(context: context)
        .getEditObjectByID(URLS.finances.credits.basic, widget.objectID);

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'][0];

      String fetchedAccountName = '';
      String fetchedCategoryName = '';

      final accountResponse = await Api(context: context)
          .getEditObjectByID(URLS.finances.accounts.byID, data['account']);
      final categoryResponse = await Api(context: context)
          .getEditObjectByID(URLS.finances.categories.byID, data['category']);

      if (accountResponse.statusCode == 200) {
        final accountData = json.decode(accountResponse.body)['data'][0];
        fetchedAccountName =
            utf8.decode(accountData['name'].toString().codeUnits);
      }
      if (categoryResponse.statusCode == 200) {
        final categoryData = json.decode(categoryResponse.body)['data'][0];
        fetchedCategoryName =
            utf8.decode(categoryData['name'].toString().codeUnits);
      }

      setState(() {
        accountName = fetchedAccountName;
        categoryName = fetchedCategoryName;
        creditData = data;
        creditName = data['name'];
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
        body: Container(
            child: isLoading
                ? Center(child: const CircularProgressIndicator())
                : error != null
                    ? Center(child: Text(error!))
                    : creditDetails()));
  }

  creditDetails() {
    return SingleChildScrollView(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () {
            context.go('/finances/credits');
          },
          child: Icon(Icons.arrow_back),
        ),
        creditInfo(),
        creditCategoryAccount(),
        creditMiscellaneousData(),
        creditStatistics(),
        creditPaymentsProgress(),
        creditPaymentsHeader(),
        ...creditPayments(),
      ],
    ));
  }

  creditInfo() {
    return Center(
      child: Text(
        utf8.decode(creditName.codeUnits),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 28),
      ),
    );
  }

  creditCategoryAccount() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              Text(
                context.tr('__DETAILS__.CREDIT.CATEGORY'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                categoryName,
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
          Column(
            children: [
              Text(
                context.tr('__DETAILS__.CREDIT.ACCOUNT'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                accountName,
                style: TextStyle(fontSize: 16),
              ),
            ],
          )
        ],
      ),
    );
  }

  creditMiscellaneousData() {
    int paymentsLeft = 0;
    String amount = '0';
    int dayOfMonthToCharge = 0;
    if (creditData != null) {
      paymentsLeft = creditData['payments_left'];
      amount = creditData['amount'];
      dayOfMonthToCharge = creditData['day_of_month_to_charge'];
    }
    return Container(
      margin: EdgeInsets.only(top: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              Text(
                context.tr('__DETAILS__.CREDIT.PAYMENTS_LEFT'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                paymentsLeft.toString(),
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
          Column(
            children: [
              Text(
                context.tr('__DETAILS__.CREDIT.AMOUNT'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                amount.toString(),
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
          Column(
            children: [
              Text(
                context.tr('__DETAILS__.CREDIT.DAY_OF_MONTH'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                dayOfMonthToCharge.toString(),
                style: TextStyle(fontSize: 16),
              ),
            ],
          )
        ],
      ),
    );
  }

  creditStatistics() {
    int paymentsLeft = 0;
    int paymentsMade = 0;
    int paymentsTotal = 0;
    if (creditData != null) {
      paymentsLeft = creditData['payments_left'];
      paymentsMade = creditsPayments.length;
      paymentsTotal = paymentsLeft + creditsPayments.length;
    }
    return Container(
        margin: EdgeInsets.only(top: 16),
        child: Center(
          child: Column(
            children: [
              Text(
                context.tr('__DETAILS__.CREDIT.PAYMENTS'),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text('$paymentsMade/$paymentsTotal',
                  style: TextStyle(fontSize: 20)),
            ],
          ),
        ));
  }

  creditPaymentsProgress() {
    int paymentsTotal = 0;
    double progress = 0;

    if (creditData != null) {
      int paymentsLeft = creditData['payments_left'];
      paymentsTotal = paymentsLeft + creditsPayments.length;
      progress = (creditsPayments.length / paymentsTotal);
    }

    return Container(
        margin: EdgeInsets.only(left: 32, right: 32),
        child: LinearProgressIndicator(
          value: progress,
          color: Colors.blue,
          minHeight: 15,
          borderRadius: BorderRadius.all(Radius.circular(32)),
        ));
  }

  financesCreditDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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

  creditPaymentsHeader() {
    return Container(
      padding: const EdgeInsets.only(top: 24, left: 12, bottom: 4),
      child: Text(context.tr('__DATAGRIDS__.NAMES.CREDIT_PAYMENTS'),
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
    );
  }

  creditPayments() {
    return creditsPayments
        .map((creditPayment) => creditPaymentCard(creditPayment));
  }

  creditPaymentCard(creditPayment) {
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
