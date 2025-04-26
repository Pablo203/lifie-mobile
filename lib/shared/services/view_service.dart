class ViewService {
  List<String> objID = [];

  static final ViewService _singleton = ViewService._internal();

  factory ViewService() {
    return _singleton;
  }

  ViewService._internal();
}
