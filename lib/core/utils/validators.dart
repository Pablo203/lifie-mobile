String? validateUsername(String? value) {
  if (value == null || value.isEmpty) {
    return 'Username is required';
  }
  final usernameRegex = RegExp(r'^[a-zA-Z0-9_@+.\-]{1,150}$');
  if (!usernameRegex.hasMatch(value)) {
    return 'Username not in allowed format';
  }
  return null;
}

String? validateEmail(String? value) {
  if (value == null || value.isEmpty) {
    return 'Email is required';
  }
  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  if (!emailRegex.hasMatch(value)) {
    return 'Email not in allowed format';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Password is required';
  }
  if (value.length < 8) {
    return 'Password is too short';
  }
  if (value.length > 128) {
    return 'Password is too long';
  }
  final passwordRegex =
      RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*\W)[A-Za-z\d\W]{8,128}$');
  if (!passwordRegex.hasMatch(value)) {
    return 'Password in wrong format';
  }
  return null;
}

String? validateOtp(String? value) {
  if (value == null || value.isEmpty) {
    return 'OTP is required';
  }

  final otpRegex = RegExp(r'\d{6}');
  if (!otpRegex.hasMatch(value)) {
    return 'OTP in wrong format';
  }

  return null;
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
