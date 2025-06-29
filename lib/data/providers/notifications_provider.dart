import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:lifie_mobile/core/api/api.dart';

class NotificationProvider extends ChangeNotifier {
  List<Map<String, String>> _notifications = [];
  List<Map<String, String>> get notifications => _notifications;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> fetchNotifications() async {
    _isLoading = true;
    notifyListeners();

    _notifications = [];

    final response = await Api.staticUserProfile.getNotificationsRequest(true);
    final data = json.decode(response.body);

    if (data['data'] == null) {
      _isLoading = false;
      return;
    }

    for (final row in data['data']) {
      _notifications.add({
        'type': row['type'] ?? '',
        'title': row['title'] ?? '',
        'message': row['message'] ?? '',
        'extraInfo': row['extra_info'] ?? ''
      });
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearNotifications() {
    _notifications = [];
    notifyListeners();
  }
}
