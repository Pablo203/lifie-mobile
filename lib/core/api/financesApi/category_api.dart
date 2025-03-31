import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/utils/urls.dart';

class CategoryApi {
  final BaseHttpClient _client = BaseHttpClient();

  Future<Response> getCategoryByNameRequest(String categoryName) async {
    final url = Uri.parse(URLS.finances.categories.byName + categoryName);
    return _client.get(url);
  }

  Future<Response> getCategoriesDropdownRequest() async {
    final url = Uri.parse(DROPDOWNS.finances.categories);
    return _client.get(url);
  }

  Future<Response> getCategoriesRequest() async {
    final url = Uri.parse(URLS.finances.categories.basic);
    return _client.get(url);
  }
}
