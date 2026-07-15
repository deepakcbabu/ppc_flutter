// ignore: file_names
// ignore_for_file: file_names, duplicate_ignore

import 'package:flutter/material.dart';

Future<DateTime> getDate(BuildContext context, [DateTime? dateTime]) async {
  DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2050));

  if (pickedDate != null) {
    return pickedDate;
  } else {
    return dateTime!;
  }
}
