// ignore_for_file: file_names

import 'package:flutter/services.dart';

// Timer Validation
class TimeTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;

    // Only allow digits and up to 4 characters without colons
    if (text.length > 4) return oldValue;

    StringBuffer newText = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      if (i == 2) newText.write(':');
      newText.write(text[i]);
    }

    // Adjust the selection to always be at the end
    return TextEditingValue(
      text: newText.toString(),
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}

String convertTimeToMinutes(String time) {
  // Split the time string into hours and minutes
  List<String> parts = time.split(':');
  if (parts.length != 2) {
    throw const FormatException("Invalid time format");
  }
  // Parse hours and minutes
  int hours = int.parse(parts[0]);
  int minutes = int.parse(parts[1]);
  // Convert the time to total minutes
  return (hours * 60 + minutes).toString();
}
