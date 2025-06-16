import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/shared/models/wizard.dart';
import 'package:lifie_mobile/utils/color_utils.dart';
import 'package:lifie_mobile/core/utils/validators.dart';

class WizardDialog extends StatefulWidget {
  final String title;
  final List<WizardField> fields;
  final Map<String, dynamic> formData;
  final bool Function()? getAllowSave;
  final Function(Map<String, dynamic>) onSave;
  final VoidCallback onCancel;

  const WizardDialog({
    super.key,
    required this.title,
    required this.fields,
    required this.formData,
    required this.onSave,
    required this.onCancel,
    this.getAllowSave,
  });

  @override
  State<WizardDialog> createState() => _WizardDialogState();
}

class _WizardDialogState extends State<WizardDialog> {
  late Map<String, dynamic> _formData;
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _formData = widget.formData;
  }

  void _changeCheckboxValue(String fieldName) {
    setState(() {
      _formData[fieldName] = !(_formData[fieldName] ?? false);
    });
  }

  void _onInput(String fieldName, String value, String fieldType) {
    if (value.isEmpty) {
      setState(() {
        _formData[fieldName] = '';
      });
      return;
    }

    final field = widget.fields.firstWhere((f) => f.name == fieldName);
    final isInteger = field.isInteger;
    final decimalPlaces = field.decimalPlaces ?? 2;

    if (isInteger) {
      final valid = RegExp(r'^\d+$').hasMatch(value);
      if (!valid) {
        setState(() {
          _formData[fieldName] = value.substring(0, value.length - 1);
        });
      } else {
        setState(() {
          _formData[fieldName] = value;
        });
      }
    } else {
      final pattern = r'^(\d+([.,]\d{0,' +
          decimalPlaces.toString() +
          r'})?|[.,]?\d{1,' +
          decimalPlaces.toString() +
          r'})$';
      final valid = RegExp(pattern).hasMatch(value);
      if (!valid) {
        if ((double.tryParse(value) ?? 0) < 0) {
          setState(() {
            _formData[fieldName] = '0';
          });
        } else {
          String newValue = value.replaceAll(',', '.');
          if (newValue.endsWith('.') &&
              newValue.indexOf('.') != newValue.lastIndexOf('.')) {
            newValue = newValue.substring(0, newValue.length - 1);
          }
          List<String> splittedValue = newValue.split('.');

          splittedValue[1] = splittedValue[1].padLeft(2, '0').substring(0, 2);
          final formattedValue = splittedValue.join('.');
          _controllers[fieldName]!.text = formattedValue;

          setState(() {
            _formData[fieldName] = formattedValue;
          });
        }
      } else {
        if (fieldType == 'number') {
          value = value.replaceAll(',', '.');
        }
        setState(() {
          _formData[fieldName] = value;
        });
      }
    }
  }

  void _onBlur(String fieldName) {
    final value = _formData[fieldName];
    if (value != null && value.isNotEmpty) {
      final field = widget.fields.firstWhere((f) => f.name == fieldName);
      final isInteger = field.isInteger;
      final decimalPlaces = field.decimalPlaces ?? 2;

      setState(() {
        if (isInteger) {
          _formData[fieldName] = int.parse(value).toString();
        } else {
          _formData[fieldName] =
              double.parse(value).toStringAsFixed(decimalPlaces);
        }
      });
    }
  }

  bool _checkRequiredFields() {
    final emptyTypeValues = {
      'text': '',
      'number': 0,
      'color': '',
    };

    for (var field in widget.fields) {
      if (!field.isRequired) continue;

      final fieldValue = _formData[field.name];
      final typeKey = field.type;

      if (!field.isClass) {
        if (fieldValue != emptyTypeValues[typeKey] && fieldValue != null) {
          continue;
        }

        final String fieldName = field.name.toUpperCase();

        showSnackbar(context,
            context.tr('__ACTION_TEXT__.FILL_FIELD.$fieldName'), 'warning');
        return false;
      } else if (field.isClass) {
        if (fieldValue != null && fieldValue != '') continue;
        final String fieldName = field.name.toUpperCase();

        showSnackbar(context,
            context.tr('__ACTION_TEXT__.FILL_FIELD.$fieldName'), 'warning');
        return false;
      }
    }
    return true;
  }

  void _save() {
    if (_checkRequiredFields()) {
      if (widget.getAllowSave != null && !widget.getAllowSave!()) {
        return;
      }

      if (_formData.containsKey('color')) {
        _formData['color'] = ColorUtils().hexToRgb(_formData['color']);
      }
      widget.onSave(_formData);
      Navigator.of(context).pop();
    }
  }

  void _cancel() {
    widget.onCancel();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      widget.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: widget.fields.map((field) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildField(field),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _cancel,
                          child: Text(
                              context.tr('__ACTION_TEXT__.GENERAL.CANCEL')),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _save,
                          child:
                              Text(context.tr('__ACTION_TEXT__.GENERAL.SAVE')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildField(WizardField field) {
    if (field.isClass) {
      return dropdownField(field);
    }

    switch (field.type) {
      case 'checkbox':
        return booleanField(field);

      case 'number':
        final currentField =
            widget.fields.firstWhere((f) => f.name == field.name);

        if (field.isInteger) {
          return integerField(field, currentField);
        }
        return decimalField(field, currentField);

      case 'color':
        return colorField(field);
      case 'date':
        return dateField(field);
      default:
        return TextFormField(
          initialValue: _formData[field.name] ?? '',
          decoration: InputDecoration(
            labelText: field.isRequired ? '${field.label}*' : field.label,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
              borderSide: BorderSide(
                  color: Color.fromARGB(255, 165, 165, 165), width: 2),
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
          onChanged: (value) {
            setState(() {
              _formData[field.name] = value;
            });
          },
        );
    }
  }

  dropdownField(WizardField field) {
    return DropdownButtonFormField<String>(
      value: _formData[field.name],
      isExpanded: true,
      decoration: InputDecoration(
        labelText: field.isRequired ? '${field.label}*' : field.label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide:
              BorderSide(color: Color.fromARGB(255, 165, 165, 165), width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
      ),
      items: field.options?.map((option) {
        return DropdownMenuItem(
          value: option.id,
          child: Text(
            utf8.decode(option.name.codeUnits),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _formData[field.name] = value;
        });
      },
    );
  }

  booleanField(WizardField field) {
    return CheckboxListTile(
      title: Text(
        field.isRequired ? '${field.label}*' : field.label,
        overflow: TextOverflow.ellipsis,
      ),
      value: _formData[field.name] ?? false,
      onChanged: (value) => _changeCheckboxValue(field.name),
    );
  }

  integerField(WizardField field, WizardField currentField) {
    return TextFormField(
      initialValue: _formData[field.name]?.toString() ?? '',
      decoration: InputDecoration(
        labelText: field.isRequired ? '${field.label}*' : field.label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide:
              BorderSide(color: Color.fromARGB(255, 165, 165, 165), width: 2),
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
      validator: validateInteger,
      keyboardType: TextInputType.number,
      onChanged: (value) => _onInput(field.name, value, field.type),
      onEditingComplete: () => _onBlur(field.name),
    );
  }

  decimalField(WizardField field, WizardField currentField) {
    if (!_controllers.containsKey(field.name)) {
      _controllers[field.name] = TextEditingController();
      _controllers[field.name]!.text = _formData[field.name]?.toString() ?? '';
    }

    return TextFormField(
      controller: _controllers[field.name],
      decoration: InputDecoration(
        labelText: field.isRequired ? '${field.label}*' : field.label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide:
              BorderSide(color: Color.fromARGB(255, 165, 165, 165), width: 2),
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
      validator: validateDecimal,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      onChanged: (value) => _onInput(field.name, value, field.type),
      onEditingComplete: () => _onBlur(field.name),
    );
  }

  colorField(WizardField field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          field.isRequired ? '${field.label}*' : field.label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text(context.tr('__ACTION_TEXT__.GENERAL.PICK_COLOR')),
                  content: SingleChildScrollView(
                    child: ColorPicker(
                      pickerColor: ColorUtils()
                          .hexToColor(_formData[field.name] ?? '#000000'),
                      onColorChanged: (color) {
                        setState(() {
                          _formData[field.name] =
                              color.value.toRadixString(16).substring(2);
                        });
                      },
                      pickerAreaHeightPercent: 0.8,
                    ),
                  ),
                  actions: <Widget>[
                    TextButton(
                      child: Text(context.tr('__ACTION_TEXT__.GENERAL.DONE')),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                );
              },
            );
          },
          child: Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              color:
                  ColorUtils().hexToColor(_formData[field.name] ?? '#000000'),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  dateField(WizardField field) {
    final fieldController = TextEditingController();

    final date = _formData[field.name] == null || _formData[field.name] == ''
        ? DateTime.now()
        : DateTime.parse(_formData[field.name]);

    _formData[field.name] = DateFormat('yyyy-MM-dd').format(date);

    fieldController.text = DateFormat('yyyy-MM-dd').format(date);

    return TextFormField(
      controller: fieldController,
      decoration: InputDecoration(
        suffixIcon: Icon(Icons.calendar_today),
        labelText: field.isRequired ? '${field.label}*' : field.label,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color.fromARGB(255, 215, 215, 215)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide:
              BorderSide(color: Color.fromARGB(255, 165, 165, 165), width: 2),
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
      readOnly: true,
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2000),
          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
        );

        if (picked != null) {
          setState(() {
            final formattedDate = DateFormat('yyyy-MM-dd').format(picked);
            fieldController.text = formattedDate;
            _formData[field.name] = formattedDate;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }
}
