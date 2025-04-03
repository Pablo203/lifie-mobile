class EditField {
  final String label;
  final String type;
  final String name;
  final bool isClass;
  final bool isRequired;
  final String classDataUrl;

  EditField(
      {required this.label,
      required this.type,
      required this.name,
      required this.isClass,
      required this.isRequired,
      required this.classDataUrl});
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
