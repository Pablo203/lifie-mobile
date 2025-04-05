import 'package:flutter/material.dart';

class ColorUtils {
  static Color getColorFromString(String colorString) {
    if (colorString.startsWith('#')) {
      return Color(int.parse(colorString.substring(1), radix: 16) + 0xFF000000);
    } else if (colorString.startsWith('rgb')) {
      final matches =
          RegExp(r'rgb\((\d+),\s*(\d+),\s*(\d+)\)').firstMatch(colorString);
      if (matches != null) {
        final r = int.parse(matches.group(1)!);
        final g = int.parse(matches.group(2)!);
        final b = int.parse(matches.group(3)!);
        return Color.fromRGBO(r, g, b, 1);
      }
    }
    return Colors.black;
  }

  static String rgbToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2)}';
  }

  static String colorToRgbString(Color color) {
    return 'rgb(${color.red}, ${color.green}, ${color.blue})';
  }

  String hexToRgb(String hex) {
    hex = hex.replaceAll('#', '');
    final r = int.parse(hex.substring(0, 2), radix: 16);
    final g = int.parse(hex.substring(2, 4), radix: 16);
    final b = int.parse(hex.substring(4, 6), radix: 16);
    return 'rgb($r, $g, $b)';
  }

  Color hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      return Color(int.parse('0xFF$hex'));
    } else if (hex.length == 8) {
      return Color(int.parse('0x$hex'));
    }
    return Colors.black;
  }
}
