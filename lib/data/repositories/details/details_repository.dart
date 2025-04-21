import 'package:flutter/material.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/api/api.dart';

class DetailsRepository {
  BuildContext repoContext;
  late final Api _api;

  DetailsRepository(this.repoContext) {
    _api = Api(context: repoContext);
  }

  Future<Response> getFinanceAccountDetails(String accountID) async {
    return await _api.details.getFinanceAccountDetails(accountID);
  }

  Future<Response> getFinanceBudgetDetails(String budgetID) async {
    return await _api.details.getBudgetDetailsRequest(budgetID);
  }

  Future<Response> getFinanceCategoryDetails(String categoryID) async {
    return await _api.details.getCategoryDetailsRequest(categoryID);
  }

  Future<Response> getFinanceCreditDetails(String creditID) async {
    return await _api.details.getCreditsDetailsRequest(creditID);
  }
}
