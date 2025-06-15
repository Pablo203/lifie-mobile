import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';

class FinancesSettingsPage extends StatefulWidget {
  const FinancesSettingsPage({super.key});

  @override
  State<FinancesSettingsPage> createState() => _FinancesSettingsPageState();
}

class _FinancesSettingsPageState extends State<FinancesSettingsPage> {
  Map<String, dynamic> _formData = {};
  List<Map<String, String>> categories = [];
  List<Map<String, String>> accounts = [];
  final _formKey = GlobalKey<FormState>();
  late Api _api;

  String accountID = '';
  String categoryID = '';
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _api = Api(context: context);
    fetchDefaultCategoryAndAccount();
    fetchCategories();
    fetchAccounts();
    isLoading = false;
  }

  Future<void> fetchDefaultCategoryAndAccount() async {
    final response = await _api.finances.getUserPrefrences();
    final data = json.decode(response.body)['data'][0];
    categoryID = data['finance_category'];
    accountID = data['finance_account'];
    setState(() {
      _formData = {'financeAccount': accountID, 'financeCategory': categoryID};
    });
  }

  Future<void> fetchCategories() async {
    final response =
        await _api.finances.category.getCategoriesDropdownRequest();
    final data = json.decode(response.body)['data'];
    final List<Map<String, String>> categoriesOptions = [];

    for (final row in data) {
      categoriesOptions.add({'id': row['id'], 'name': row['name']});
    }

    setState(() {
      categories = categoriesOptions;
    });
  }

  Future<void> fetchAccounts() async {
    final response = await _api.finances.account.getAccountsDropdownRequest();
    final data = json.decode(response.body)['data'];
    final List<Map<String, String>> accountsOptions = [];

    for (final row in data) {
      accountsOptions.add({'id': row['id'], 'name': row['name']});
    }
    setState(() {
      accounts = accountsOptions;
    });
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
      children: [
        Container(
          padding: const EdgeInsets.only(top: 8, left: 12, bottom: 4),
          child: Text(context.tr('__DATAGRIDS__.NAMES.SETTINGS'),
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        ),
        Container(
          margin: const EdgeInsets.only(left: 15, right: 15, top: 16),
          child: Form(
              key: _formKey,
              child: Column(
                spacing: 16,
                children: [
                  DropdownButtonFormField(
                    decoration: InputDecoration(
                      labelText: context.tr(
                          '__COMPONENTS__.USER_MODULE_SETTINGS.DEFAULT_ACCOUNT'),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(
                            color: Color.fromARGB(255, 215, 215, 215)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(
                            color: Color.fromARGB(255, 165, 165, 165),
                            width: 2),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      ),
                    ),
                    value: _formData['financeAccount'],
                    items: accounts.map((account) {
                      return DropdownMenuItem(
                          value: account['id'],
                          child: Text(
                            utf8.decode(account['name']!.toString().codeUnits),
                            overflow: TextOverflow.ellipsis,
                          ));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _formData['financeAccount'] = value;
                      });
                    },
                  ),
                  DropdownButtonFormField(
                    decoration: InputDecoration(
                      labelText: context.tr(
                          '__COMPONENTS__.USER_MODULE_SETTINGS.DEFAULT_CATEGORY'),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(
                            color: Color.fromARGB(255, 215, 215, 215)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(
                            color: Color.fromARGB(255, 165, 165, 165),
                            width: 2),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                        borderSide: BorderSide(color: Colors.red, width: 2),
                      ),
                    ),
                    value: _formData['financeCategory'],
                    items: categories.map((category) {
                      return DropdownMenuItem(
                          value: category['id'],
                          child: Text(
                            utf8.decode(category['name']!.toString().codeUnits),
                            overflow: TextOverflow.ellipsis,
                          ));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _formData['financeCategory'] = value;
                      });
                    },
                  )
                ],
              )),
        ),
        const SizedBox(height: 16),
        Container(
          margin: EdgeInsets.only(left: 8, right: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () async {
                  final insideContext = context;
                  final response =
                      await _api.finances.updateUserPrefrences(_formData);
                  if (response.statusCode == 200 && insideContext.mounted) {
                    showSnackbar(
                        insideContext,
                        insideContext.tr(
                            '__COMPONENTS__.USER_MODULE_SETTINGS.PREFRENCES_UPDATED_SUCCESSFULLY'),
                        'success');
                  }
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white),
                child: Text(context.tr('__ACTION_TEXT__.GENERAL.SAVE')),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
