import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

FormFieldValidator<String> validateUsername(BuildContext context) {
  return (value) {
    if (value == null || value.isEmpty) {
      return context.tr('__VALIDATORS__.USERNAME.REQUIRED');
    }
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_@+.\-]{1,150}$');
    if (!usernameRegex.hasMatch(value)) {
      return context.tr('__VALIDATORS__.USERNAME.NOT_IN_FORMAT');
    }
    return null;
  };
}

FormFieldValidator<String> validateEmail(BuildContext context) {
  return (value) {
    if (value == null || value.isEmpty) {
      return context.tr('__VALIDATORS__.EMAIL.REQUIRED');
    }
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value)) {
      return context.tr('__VALIDATORS__.EMAIL.NOT_IN_FORMAT');
    }
    return null;
  };
}

FormFieldValidator<String> validatePassword(BuildContext context) {
  return (value) {
    if (value == null || value.isEmpty) {
      return context.tr('__VALIDATORS__.PASSWORD.REQUIRED');
    }
    if (value.length < 8) {
      return context.tr('__VALIDATORS__.PASSWORD.TOO_SHORT');
    }
    if (value.length > 128) {
      return context.tr('__VALIDATORS__.PASSWORD.TOO_LONG');
    }
    final passwordRegex =
        RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*\W)[A-Za-z\d\W]{8,128}$');
    if (!passwordRegex.hasMatch(value)) {
      return context.tr('__VALIDATORS__.PASSWORD.WRONG_FORMAT');
    }
    return null;
  };
}

FormFieldValidator<String> validateOtp(BuildContext context) {
  return (value) {
    if (value == null || value.isEmpty) {
      return context.tr('__VALIDATORS__.OTP.REQUIRED');
    }
    final otpRegex = RegExp(r'\d{6}');
    if (!otpRegex.hasMatch(value)) {
      return context.tr('__VALIDATORS__.OTP.NOT_IN_FORMAT');
    }
    return null;
  };
}

String? validateDecimal(String? value) {
  if (value == null || value.isEmpty) return 'Field cannot be empty';
  final decimal = double.tryParse(value);
  if (decimal == null) return 'Enter a valid decimal number';
  return null;
}

String? validateInteger(String? value) {
  if (value == null || value.isEmpty) return 'Field cannot be empty';
  final integer = int.tryParse(value);
  if (integer == null) return 'Enter a valid integer';
  return null;
}
