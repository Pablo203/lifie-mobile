import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';

class FinancesCategoryRepository {
  final Api _api = Api();

  Future<Response> getCategories() async {
    final response = await _api.finances.category.getCategoriesRequest();
    return response;
  }
}
