class EditField {
  final String label;
  final String type;
  final String name;
  final bool isClass;
  final bool isRequired;
  final List<EditOption>? options;
  final bool isInteger;
  final String classDataUrl;
  final int? decimalPlaces;

  EditField({
    required this.label,
    required this.type,
    required this.name,
    required this.isClass,
    required this.isRequired,
    this.options,
    this.isInteger = false,
    required this.classDataUrl,
    this.decimalPlaces = 2,
  });
}

class EditOption {
  final String id;
  final String name;
  bool selected;

  EditOption({
    required this.id,
    required this.name,
    this.selected = false,
  });
}

class EditConfig {
  final String baseUrl;
  final String goBackPath;
  final String rerouteOnCancel;
  final String modalTitle;
  final String checkNameUrl;
  final List<EditField> fields;

  EditConfig(
      {required this.baseUrl,
      required this.goBackPath,
      required this.rerouteOnCancel,
      required this.modalTitle,
      required this.checkNameUrl,
      required this.fields});
}
