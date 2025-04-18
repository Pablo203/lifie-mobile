import 'package:flutter/material.dart';
import 'dart:io';

class NoInternetWidget extends StatelessWidget {
  const NoInternetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: AlertDialog(
            title: Text("No Internet"),
            content: Text("Internet connection is required to use this app."),
            actions: [
              TextButton(
                onPressed: () {
                  exit(0); // This closes the app
                },
                child: Text("Close"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
