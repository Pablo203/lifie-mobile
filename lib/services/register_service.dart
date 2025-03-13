import 'package:flutter/material.dart';
import 'package:lifie_mobile/pages/login.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_timezone/flutter_timezone.dart';

Future<void> register(
    BuildContext context, Map<String, String> registerFormData) async {
  final usernameAvailable = await checkUsername(registerFormData['username']);
  if (!usernameAvailable) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Username is taken'),
        backgroundColor: Colors.red,
      ));
    }
    return;
  }

  final url = Uri.parse('http://127.0.0.1:8000/api/register/');

  try {
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: json.encode({
        'username': registerFormData['username'],
        'password': registerFormData['password'],
        'password2': registerFormData['password2'],
        'email': registerFormData['email'],
        'lang': 'en',
        'timezone': currentTimeZone
      }),
    );

    if (response.statusCode == 200) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
        showManualCloseDialog(context);
      }
    }
  } catch (e) {
    print('Error: $e');
  }
}

void showManualCloseDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        content: const SizedBox(
          height: 110,
          child: Column(
            children: [
              Icon(Icons.check_circle_outline_outlined,
                  color: Colors.green, size: 50),
              SizedBox(
                height: 20,
              ),
              Text("Email with verification link was sent to your email"),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text("Close"),
          ),
        ],
      );
    },
  );
}

Future<bool> checkUsername(String? username) async {
  final url = Uri.http(
      '127.0.0.1:8000', '/api/check-username/', {'username': username});
  try {
    final response = await http.get(
      url,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
    );
    var data = json.decode(response.body);
    return data['is_available'];
  } catch (e) {
    print('Error: $e');
    return false;
  }
}
