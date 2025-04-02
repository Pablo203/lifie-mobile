import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';

class FinancesCategoryRepository {
  BuildContext repoContext;
  late final Api _api;

  FinancesCategoryRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getCategories() async {
    final response = await _api.finances.category.getCategoriesRequest();
    return response;
  }
}
