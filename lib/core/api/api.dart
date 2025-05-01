import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/auth_api.dart';
import 'package:lifie_mobile/core/api/base_http_client.dart';
import 'package:lifie_mobile/core/api/dashboard_api.dart';
import 'package:lifie_mobile/core/api/detailsApi/details_api.dart';
import 'package:lifie_mobile/core/api/financesApi/finances_api.dart';
import 'package:lifie_mobile/core/api/subscriptions_api.dart';
import 'package:lifie_mobile/core/api/user_profile_api.dart';
import 'package:lifie_mobile/core/utils/user_notification.dart';
import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/constants/urls_constants.dart';
import 'package:lifie_mobile/env.dart';

class Api {
  final BuildContext context;

  Api({required this.context});

  final BaseHttpClient _client = BaseHttpClient();

  static final AuthApi staticAuth = AuthApi();
  static final UserProfileApi staticUserProfile = UserProfileApi();

  final AuthApi auth = AuthApi();
  final DashboardApi dashboard = DashboardApi();
  final DetailsApi details = DetailsApi();
  final FinancesApi finances = FinancesApi();
  final SubscriptionsApi subscription = SubscriptionsApi();
  final UserProfileApi userProfile = UserProfileApi();

  Future<dynamic> deleteRecord(BuildContext context, String url,
      String objectID, String paramName) async {
    final formatedUrl = url.replaceAll('$baseApp/', '');
    Uri uri = Uri();
    if (isDevMode) {
      uri = Uri.http(noHttpBaseApp, formatedUrl, {paramName: objectID});
    } else {
      uri = Uri.https(noHttpBaseApp, formatedUrl, {paramName: objectID});
    }

    final response = await _client.delete(uri);

    final responseBody = json.decode(response.body);
    if (response.statusCode == 200) {
      if (context.mounted) {
        String message = '';
        if (responseBody['message'] == null) {
          message = '__RESPONSES__.SUCCESS.DELETED.GENERAL';
        } else {
          message = responseBody['message'];
        }
        showSnackbar(context, context.tr(message), 'success');
      }
    }
    return responseBody;
  }

  Future<Response> saveRecord({
    required String url,
    required Map<String, dynamic> body,
    String? objectId,
    Map<String, String>? params,
  }) async {
    final queryParams = params ?? {};

    try {
      Response response;
      if (objectId != null) {
        final uri = Uri.parse(url).replace(queryParameters: queryParams);
        response = await _client.put(uri, body: body);

        if (response.statusCode == 200) {
          final responseBody = jsonDecode(response.body);
          if (context.mounted) {
            String message = '';
            if (responseBody == null) {
              message = '__RESPONSES__.SUCCESS.CREATED.GENERAL';
            } else {
              message = responseBody['detail'];
            }
            showSnackbar(context, context.tr(message), 'success');
          }
        }
      } else {
        final uri = Uri.parse(url).replace(queryParameters: queryParams);
        response = await _client.post(uri, body: body);

        if (response.statusCode == 201) {
          final responseBody = jsonDecode(response.body);
          if (context.mounted) {
            String message = '';
            if (responseBody == null) {
              message = '__RESPONSES__.SUCCESS.CREATED.GENERAL';
            } else {
              message = responseBody['detail'];
            }
            showSnackbar(context, context.tr(message), 'success');
          }
        }
      }

      if (response.statusCode != 201 && response.statusCode != 200) {
        final errorBody = jsonDecode(response.body);
        if (context.mounted) {
          showSnackbar(context, errorBody['detail'], 'error');
        }

        return Response('', response.statusCode);
      }

      return response;
    } catch (e) {
      if (context.mounted) {
        showSnackbar(context, e.toString(), 'error');
      }

      return Response('', 500);
    }
  }

  Future<Response> getEditObjectByID(String url, String? objectId) async {
    final uri = Uri.parse(objectId == null ? url : '$url$objectId');
    return _client.get(uri);
  }
}
