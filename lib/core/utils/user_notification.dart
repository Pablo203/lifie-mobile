import 'package:flutter/material.dart';

void showPopupDialog(BuildContext context, IconData icon, String boxText) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        content: SizedBox(
          height: 110,
          child: Column(
            children: [
              Icon(icon, color: Colors.green, size: 50),
              const SizedBox(
                height: 20,
              ),
              Text(boxText),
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

void showSnackbar(BuildContext context, String message, String type) {
  var color = Colors.blue;
  if (type == 'warning') {
    color = Colors.amber;
  } else if (type == 'error') {
    color = Colors.red;
  } else if (type == 'success') {
    color = Colors.green;
  }
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message),
    backgroundColor: color,
  ));
}
