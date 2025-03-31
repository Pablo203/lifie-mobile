import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/financesApi/category_api.dart';

class FinancesCategoryRepository {
  final CategoryApi _categoryApi = CategoryApi();

  Future<Response> getCategories() async {
    final response = await _categoryApi.getCategoriesRequest();
    return response;
  }
}
