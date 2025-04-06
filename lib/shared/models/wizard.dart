class WizardField {
  final String label;
  final String type;
  final String name;
  final bool isClass;
  final bool isRequired;
  final List<WizardOption>? options;
  final bool isInteger;
  final String classDataUrl;
  final dynamic value;
  final int?
      decimalPlaces; // Number of decimal places for floating-point numbers

  WizardField({
    required this.label,
    required this.type,
    required this.name,
    required this.isClass,
    required this.isRequired,
    this.options,
    this.isInteger = false,
    this.classDataUrl = '',
    this.value,
    this.decimalPlaces =
        2, // Default to 2 decimal places for floating-point numbers
  });
}

class WizardConfig {
  final String title;
  final List<WizardField> fields;

  WizardConfig({
    required this.title,
    required this.fields,
  });
}

class WizardOption {
  final String id;
  final String name;
  bool selected;

  WizardOption({
    required this.id,
    required this.name,
    this.selected = false,
  });
}

class WizardData {
  final String title;
  final List<WizardField> fields;
  final Map<String, dynamic> formData;

  WizardData({
    required this.title,
    required this.fields,
    required this.formData,
  });
}

class WizardDestroyed {
  final bool save;
  final Map<String, dynamic> savedFields;

  WizardDestroyed({
    required this.save,
    required this.savedFields,
  });
}
