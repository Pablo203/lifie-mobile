import 'package:flutter/material.dart';

Future<bool> showConfirmationDialog(
    {required BuildContext context,
    required String title,
    required String message,
    String cancelButton = 'Cancel',
    String confirmButton = 'Confirm'}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: ElevatedButton.styleFrom(padding: EdgeInsets.all(10)),
            child: Text(cancelButton),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.all(10)),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmButton),
          ),
        ],
      );
    },
  );

  return result ?? false;
}
