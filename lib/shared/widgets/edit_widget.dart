import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifie_mobile/core/api/api.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:lifie_mobile/core/utils/validators.dart';
import 'package:lifie_mobile/shared/models/edit.dart';
import 'package:lifie_mobile/shared/widgets/base_logged_widget.dart';
import 'package:lifie_mobile/shared/config/edit_config.dart';
import 'dart:convert';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:lifie_mobile/utils/color_utils.dart';

class EditWidget extends StatefulWidget {
  final String? objectID;
  final String? editConfigID;

  const EditWidget({
    Key? key,
    this.objectID,
    this.editConfigID,
  }) : super(key: key);

  @override
  State<EditWidget> createState() => _EditWidgetState();
}

class _EditWidgetState extends State<EditWidget> {
  late Api _api;

  final BaseHttpClient _client = BaseHttpClient();
  late EditConfig editConfig;
  bool isLoading = true;
  String? error;
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, dynamic> _numberValues = {};
  final Map<String, String> _dropdownValues = {};
  final Map<String, bool> _booleanValues = {};
  final Map<String, Color> _colorValues = {};
  Map<String, dynamic>? _initialValues;

  @override
  void initState() {
    super.initState();
    _api = Api(context: context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.editConfigID != null) {
      getEditConfig(widget.editConfigID!).then((config) {
        if (mounted) {
          setState(() {
            editConfig = config;
            isLoading = false;
          });
          _setInitialValues();
        }
      }).catchError((error) {
        if (mounted) {
          setState(() {
            this.error = error.toString();
            isLoading = false;
          });
        }
      });
    } else {
      setState(() {
        error = 'Edit configuration ID is required';
        isLoading = false;
      });
    }
  }

  Future<void> _setInitialValues() async {
    if (widget.objectID != null) {
      try {
        final response =
            await _api.getEditObjectByID(editConfig.baseUrl, widget.objectID);

        if (response.statusCode == 200) {
          final data = json.decode(response.body)['data'][0];
          setState(() {
            _initialValues = data;

            for (var field in editConfig.fields) {
              if (_initialValues?.containsKey(field.name) ?? false) {
                if (field.type == 'text') {
                  if (!field.isClass) {
                    _controllers[field.name]?.text = utf8.decode(
                        _initialValues![field.name].toString().codeUnits);
                  } else {
                    _dropdownValues[field.name] = utf8.decode(
                        _initialValues![field.name].toString().codeUnits);
                  }
                } else if (field.type == 'checkbox') {
                  _booleanValues[field.name] =
                      _initialValues![field.name] as bool;
                } else if (field.type == 'color') {
                  final colorStr = _initialValues![field.name].toString();
                  if (colorStr.startsWith('rgb(')) {
                    final rgb = colorStr
                        .substring(4, colorStr.length - 1)
                        .split(',')
                        .map(int.parse)
                        .toList();
                    _colorValues[field.name] =
                        Color.fromRGBO(rgb[0], rgb[1], rgb[2], 1);
                  } else {
                    _colorValues[field.name] =
                        Color(int.parse('0xFF$colorStr'));
                  }
                } else if (field.type == 'number') {
                  _controllers[field.name]?.text =
                      _initialValues![field.name].toString();
                } else if (field.type == 'date') {
                  _controllers[field.name]?.text =
                      _initialValues![field.name].toString();
                }
              }
            }
          });
        } else {
          setState(() => error = 'Failed to load initial values');
        }
      } catch (e) {
        setState(() => error = e.toString());
      }
    }
  }

  Future<EditConfig> getEditConfig(String editConfigID) async {
    final config = editConfigs[widget.editConfigID];
    if (config == null) {
      throw Exception('Edit configuration not found for ID: $editConfigID');
    }

    final editConfig = EditConfig(
        baseUrl: config['baseUrl'] as String,
        goBackPath: config['goBackPath'] as String,
        rerouteOnCancel: config['rerouteOnCancel'] as String,
        modalTitle: config['modalTitle'] as String,
        checkNameUrl: config['checkNameUrl'] as String,
        fields: await _getFields(config['fields']));

    return editConfig;
  }

  Future<List<EditField>> _getFields(Object? configFields) async {
    List<EditField> fields = [];

    for (final field in configFields as List) {
      if (!field['isClass']) {
        fields.add(EditField(
            label: context.tr(field['fieldLabel'] as String),
            type: field['fieldType'] as String,
            name: field['fieldName'] as String,
            isClass: field['isClass'] as bool,
            isRequired: field['isRequired'] as bool,
            classDataUrl: field['classDataUrl'] as String));
        continue;
      }

      final classDataUrl = field['classDataUrl'];
      final url = Uri.parse(classDataUrl);
      final response = await _client.get(url);

      final values = json.decode(response.body)['data'];

      List<EditOption> options = [];

      for (final value in values) {
        options.add(EditOption(id: value['id'], name: value['name']));
      }

      fields.add(EditField(
          label: context.tr(field['fieldLabel'] as String),
          type: field['fieldType'] as String,
          name: field['fieldName'] as String,
          isClass: field['isClass'] as bool,
          isRequired: field['isRequired'] as bool,
          options: options,
          classDataUrl: field['classDataUrl'] as String));
    }

    return fields;
  }

  @override
  Widget build(BuildContext context) {
    return BaseLoggedWidget(
        body: Center(
            child: isLoading
                ? const CircularProgressIndicator()
                : error != null
                    ? Text(error!)
                    : editView()));
  }

  editView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          onPressed: () {
            context.go(editConfig.goBackPath);
          },
          child: Icon(Icons.arrow_back),
        ),
        editFields(),
        SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed:
                  isLoading ? null : () => context.go(editConfig.goBackPath),
              child: Text(context.tr('__COMPONENTS__.WIZARD.CANCEL')),
            ),
            SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: isLoading ? null : _handleSubmit,
              child: Text(context.tr('__COMPONENTS__.WIZARD.SAVE')),
            ),
            SizedBox(width: 16),
          ],
        ),
      ],
    );
  }

  editFields() {
    return Container(
        margin: EdgeInsets.only(top: 16, left: 16, right: 16),
        child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: editConfig.fields.map<Widget>((field) {
                if (field.type == 'text') {
                  if (!field.isClass) {
                    return textField(field);
                  } else {
                    return dropdownField(field);
                  }
                } else if (field.type == 'checkbox') {
                  return booleanField(field);
                } else if (field.type == 'color') {
                  return colorField(field);
                } else if (field.type == 'number') {
                  if (field.isInteger) {
                    return integerField(field);
                  }
                  return decimalField(field);
                } else if (field.type == 'date') {
                  return dateField(field);
                }
                return Container();
              }).toList(),
            )));
  }

  void _showColorPicker(EditField field) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(field.label),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _colorValues[field.name] ?? Colors.white,
            onColorChanged: (color) {
              setState(() {
                _colorValues[field.name] = color;
              });
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  integerField(EditField field) {
    if (!_controllers.containsKey(field.name)) {
      _controllers[field.name] = TextEditingController();
    }

    return TextFormField(
      controller: _controllers[field.name],
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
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
      validator: validateInteger,
      onChanged: (value) {
        if (value.isNotEmpty &&
            value != _numberValues[field.name]?.toString()) {
          _numberValues[field.name] = num.tryParse(value);
        }
      },
    );
  }

  void _onDecimalInput(String fieldName, String value) {
    final decimalPlaces = 2;
    final pattern = r'^(\d+([.,]\d{0,' +
        decimalPlaces.toString() +
        r'})?|[.,]?\d{1,' +
        decimalPlaces.toString() +
        r'})$';
    final valid = RegExp(pattern).hasMatch(value);
    if (!valid) {
      if ((double.tryParse(value) ?? 0) < 0) {
        setState(() {
          _controllers[fieldName]!.text = '0';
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
          _controllers[fieldName]!.text = formattedValue;
        });
      }
    } else {
      value = value.replaceAll(',', '.');
      setState(() {
        _controllers[fieldName]!.text = value;
      });
    }
  }

  decimalField(EditField field) {
    if (!_controllers.containsKey(field.name)) {
      _controllers[field.name] = TextEditingController();
    }

    return TextFormField(
        controller: _controllers[field.name],
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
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
        validator: validateDecimal,
        onChanged: (value) => _onDecimalInput(field.name, value));
  }

  dateField(EditField field) {
    if (!_controllers.containsKey(field.name)) {
      _controllers[field.name] = TextEditingController();
    }

    final date =
        _controllers[field.name] == null || _controllers[field.name]!.text == ''
            ? DateTime.now()
            : DateTime.parse(_controllers[field.name]!.text);

    return TextFormField(
      controller: _controllers[field.name],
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
            _controllers[field.name]?.text =
                DateFormat('yyyy-MM-dd').format(picked);
          });
        }
      },
    );
  }

  dropdownField(EditField field) {
    final dropdownValue = _dropdownValues[field.name] == 'null'
        ? null
        : _dropdownValues[field.name];

    return DropdownButtonFormField<String>(
      value: dropdownValue,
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
          _dropdownValues[field.name] = value!;
        });
      },
    );
  }

  colorField(EditField field) {
    return InkWell(
      onTap: () => _showColorPicker(field),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Text(field.isRequired ? '${field.label}*' : field.label),
            Spacer(),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _colorValues[field.name] ?? Colors.white,
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  booleanField(EditField field) {
    return CheckboxListTile(
      title: Text(
        field.isRequired ? '${field.label}*' : field.label,
        overflow: TextOverflow.ellipsis,
      ),
      value: _booleanValues[field.name] ?? false,
      onChanged: (value) => _changeCheckboxValue(field.name),
    );
  }

  textField(EditField field) {
    if (!_controllers.containsKey(field.name)) {
      _controllers[field.name] = TextEditingController();
    }
    return TextFormField(
      controller: _controllers[field.name],
      decoration: InputDecoration(
        labelText: field.label,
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
    );
  }

  bool _checkRequiredFields() {
    final emptyTypeValues = {
      'text': '',
      'number': 0,
    };

    for (var field in editConfig.fields) {
      if (field.type == 'text') {
        if (!field.isClass &&
            _controllers[field.name]?.text == emptyTypeValues['text']) {
          showSnackbar(
              context,
              context
                  .tr('__ACTION_TEXT__.FILL_FIELD.${field.name.toUpperCase()}'),
              'warning');
          return false;
        } else if (field.isClass &&
            _dropdownValues[field.name] == emptyTypeValues['text']) {
          showSnackbar(
              context,
              context
                  .tr('__ACTION_TEXT__.FILL_FIELD.${field.name.toUpperCase()}'),
              'warning');
          return false;
        }
      } else if (field.type == 'number') {
        if (_controllers[field.name]?.text == '' ||
            _controllers[field.name]?.text == '0') {
          showSnackbar(
              context,
              context
                  .tr('__ACTION_TEXT__.FILL_FIELD.${field.name.toUpperCase()}'),
              'warning');
          return false;
        }
      } else if (field.type == 'date' &&
          _controllers[field.name]!.text.toString() ==
              emptyTypeValues['text']) {
        showSnackbar(
            context,
            context
                .tr('__ACTION_TEXT__.FILL_FIELD.${field.name.toUpperCase()}'),
            'warning');
        return false;
      }
    }

    return true;
  }

  Future<void> _handleSubmit() async {
    final insideContext = context;
    if (!_checkRequiredFields()) {
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      setState(() => isLoading = true);
      try {
        final formData = <String, dynamic>{};
        for (var field in editConfig.fields) {
          if (field.type == 'text') {
            if (!field.isClass) {
              formData[field.name] = _controllers[field.name]?.text;
            } else {
              formData[field.name] = _dropdownValues[field.name];
            }
          } else if (field.type == 'checkbox') {
            formData[field.name] = _booleanValues[field.name] ?? false;
          } else if (field.type == 'color') {
            final color = _colorValues[field.name]
                    ?.value
                    .toRadixString(16)
                    .substring(2) ??
                'ffffff';
            formData[field.name] = ColorUtils().hexToRgb(color);
          } else if (field.type == 'number') {
            formData[field.name] = _controllers[field.name]?.text;
          } else if (field.type == 'date') {
            final date =
                DateTime.parse(_controllers[field.name]!.text.toString());

            formData[field.name] =
                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
          }
        }
        formData['id'] = widget.objectID;

        await _api.saveRecord(
            url: editConfig.rerouteOnCancel,
            body: formData,
            objectId: widget.objectID);
        if (insideContext.mounted) {
          insideContext.go(editConfig.goBackPath);
        }
      } catch (e) {
        setState(() => error = e.toString());
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  void _changeCheckboxValue(String fieldName) {
    setState(() {
      _booleanValues[fieldName] = !(_booleanValues[fieldName] ?? false);
    });
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }
}
