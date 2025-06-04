import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/shared/config/wizard_config.dart';
import 'package:lifie_mobile/shared/models/wizard.dart';
import '../widgets/wizard_dialog.dart';

class WizardService {
  final BaseHttpClient _client = BaseHttpClient();

  bool isSaved = false;
  Map<String, dynamic> savedFields = {};
  List<WizardField> fields = [];
  Map<String, dynamic> formData = {};
  Map<String, dynamic> defaultValues = {};

  bool Function() save = () => true;
  bool Function() requiredSave = () => true;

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
    defaultValues[fieldId] = value;
  }

  Future<WizardDestroyed> destroy() async {
    if (!isSaved) {
      return WizardDestroyed(
        save: isSaved,
        savedFields: savedFields,
      );
    }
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
              decimalPlaces:
                  field['fieldType'] == 'number' && field['isInteger'] == false
                      ? (field['decimalPlaces'] as int?) ?? 2
                      : null,
              classDataUrl: field['classDataUrl'] as String,
              value: field['fieldValue']))
          .toList(),
    );

    return wizardConfig;
  }

  Future<void> create(BuildContext context, String wizardId,
      {String? excludeId}) async {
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
        if (defaultValues[field.name] != null) {
          formData[field.name] = defaultValues[field.name];
        } else {
          formData[field.name] = null;
        }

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

      if (!field.isClass) {
        if (defaultValues[field.name] != null) {
          formData[field.name] = defaultValues[field.name];
        } else {
          formData[field.name] = field.value;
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
          value: field.value));
    }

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
          getAllowSave: save,
        ),
      );
    }
  }
}
