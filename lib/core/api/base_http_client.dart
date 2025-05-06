import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:lifie_mobile/core/utils/jwt.dart';

class BaseHttpClient {
  final http.Client _client = http.Client();

  Future<Map<String, String>> _getHeaders({bool requiresAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'X-Client-Type': 'mobile',
    };

    if (requiresAuth) {
      final jwt = await getJWT();
      headers['Authorization'] = 'Bearer $jwt';
    }

    return headers;
  }

  Future<Response> get(Uri url, {bool requiresAuth = true}) async {
    print(requiresAuth);
    final Map<String, String> headers =
        await _getHeaders(requiresAuth: requiresAuth);

    return _client.get(url, headers: headers);
  }

  Future<Response> post(Uri url,
      {Object? body, bool requiresAuth = true}) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);

    return _client.post(
      url,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<Response> put(Uri url,
      {Object? body, bool requiresAuth = true}) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);
    return _client.put(
      url,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<Response> delete(Uri url, {bool requiresAuth = true}) async {
    final headers = await _getHeaders(requiresAuth: requiresAuth);
    return _client.delete(url, headers: headers);
  }

  void dispose() {
    _client.close();
  }
}
