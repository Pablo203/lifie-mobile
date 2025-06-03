import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

void showPopupDialog(
    BuildContext context, IconData icon, String boxText, Color? color) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 50),
            const SizedBox(
              height: 20,
            ),
            Text(boxText),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(context.tr('__COMPONENTS__.USER_PROFILE.CLOSE')),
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
