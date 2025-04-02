import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';
import 'package:lifie_mobile/shared/models/wizard.dart';
import '../widgets/wizard_dialog.dart';

class WizardService {
  final BaseHttpClient _client = BaseHttpClient();

  bool isSaved = false;
  Map<String, dynamic> savedFields = {};
  List<WizardField> fields = [];
  Map<String, dynamic> formData = {};

  bool Function() save = () => true;
  bool Function() requiredSave = () => true;

  void resetSave() {
    isSaved = false;
    save = () => false;
    requiredSave = () => false;
  }

  void allowSave(bool Function() condition) {
    save = condition;
  }

  void allowRequiredSave(bool Function() condition) {
    requiredSave = condition;
  }

  dynamic getValue(String fieldId) {
    return formData[fieldId];
  }

  void setValue(String fieldId, dynamic value) {
    formData[fieldId] = value;
  }

  Future<WizardDestroyed> destroy() async {
    if (save() && requiredSave()) {
      return WizardDestroyed(
        save: isSaved,
        savedFields: savedFields,
      );
    }
    return WizardDestroyed(
      save: isSaved,
      savedFields: savedFields,
    );
  }

  Future<WizardConfig> getWizardConfig(
      BuildContext context, String wizardId) async {
    final configs = {
      'addFinancesCategory': {
        'title': 'Add Finances Category',
        'fields': [
          {
            'fieldLabel': 'Name',
            'fieldType': 'text',
            'fieldName': 'name',
            'isClass': false,
            'isRequired': true,
          },
          {
            'fieldLabel': 'Color',
            'fieldType': 'color',
            'fieldName': 'color',
            'isClass': false,
            'isRequired': true,
          },
        ],
      },
      'addFinancesIncome': {
        'title': 'Add Finances Income',
        'fields': [
          {
            'fieldLabel': 'Description',
            'fieldType': 'text',
            'fieldName': 'description',
            'isClass': false,
            'isRequired': true,
          },
          {
            'fieldLabel': 'Amount',
            'fieldType': 'number',
            'fieldName': 'amount',
            'isClass': false,
            'isRequired': true,
          },
          {
            'fieldLabel': 'Date',
            'fieldType': 'date',
            'fieldName': 'date',
            'isClass': false,
            'isRequired': true,
          },
          {
            'fieldLabel': 'Account',
            'fieldType': 'text',
            'fieldName': 'account',
            'isClass': true,
            'isRequired': true,
          },
          {
            'fieldLabel': 'Category',
            'fieldType': 'text',
            'fieldName': 'category',
            'isClass': true,
            'isRequired': true,
          },
        ],
      },
      'changeExpensesIncomesAccount': {
        'title': '__WIZARDS__.TITLES.SELECT_NEW_ACCOUNT',
        'fields': [
          {
            'fieldLabel': '__WIZARDS__.LABELS.ACCOUNT',
            'fieldType': 'text',
            'fieldName': 'account',
            'isClass': true,
            'isRequired': true,
            'classDataUrl': DROPDOWNS.finances.accounts,
          },
        ],
        'formBuilderGroupFields': [
          {
            'fieldKey': 'account',
            'fieldValue': '',
          },
        ],
      },
    };

    final config = configs[wizardId];
    if (config == null) {
      throw Exception('Wizard configuration not found for ID: $wizardId');
    }

    final wizardConfig = WizardConfig(
      title: context.tr(config['title'] as String),
      fields: (config['fields'] as List)
          .map((field) => WizardField(
              label: context.tr(field['fieldLabel'] as String),
              type: field['fieldType'] as String,
              name: field['fieldName'] as String,
              isClass: field['isClass'] as bool,
              isRequired: field['isRequired'] as bool,
              isInteger:
                  field['fieldType'] == 'number' && field['isInteger'] == true,
              classDataUrl: field['classDataUrl'] as String))
          .toList(),
    );

    return wizardConfig;
  }

  Future<void> create(BuildContext context, String wizardId,
      {String? excludeId}) async {
    resetSave();

    final wizardConfig = await getWizardConfig(context, wizardId);

    Map<String, dynamic> classData = {};
    for (var field in wizardConfig.fields) {
      if (field.isClass) {
        final classDataUrl = field.classDataUrl;
        final url = Uri.parse(classDataUrl);
        final response = await _client.get(url);

        final values = json.decode(response.body)['data'];

        final fieldsValues = [];

        for (final value in values) {
          fieldsValues.add({'id': value['id'], 'name': value['name']});
        }

        classData[field.name] = fieldsValues;
      }
    }

    fields = [];
    for (var field in wizardConfig.fields) {
      List<WizardOption> options = [];
      if (field.isClass && classData.containsKey(field.name)) {
        final data = classData[field.name] as List;
        for (var row in data) {
          if (excludeId != null && row['id'] == excludeId) continue;
          options.add(WizardOption(
            id: row['id'],
            name: row['name'],
            selected: row['name'] == formData[field.name],
          ));
        }
      }

      fields.add(WizardField(
        label: field.label,
        type: field.type,
        name: field.name,
        isClass: field.isClass,
        isRequired: field.isRequired,
        options: field.isClass ? options : null,
        isInteger: field.isInteger,
      ));
    }

    // Show dialog
    if (context.mounted) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => WizardDialog(
          title: wizardConfig.title,
          fields: fields,
          formData: formData,
          onSave: (data) {
            savedFields = data;
            isSaved = true;
          },
          onCancel: () {
            isSaved = false;
          },
        ),
      );
    }
  }

  String hexToRgb(String hex) {
    hex = hex.replaceAll('#', '');
    final r = int.parse(hex.substring(0, 2), radix: 16);
    final g = int.parse(hex.substring(2, 4), radix: 16);
    final b = int.parse(hex.substring(4, 6), radix: 16);
    return 'rgb($r, $g, $b)';
  }
}
