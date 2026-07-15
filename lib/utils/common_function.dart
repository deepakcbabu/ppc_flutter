// ignore_for_file: deprecated_member_use, use_build_context_synchronously, avoid_print

import 'dart:async';
// // // Comment if u run for Mobile
// import 'dart:io';
// import "dart:html" as html;
import 'package:intl/intl.dart';

import '/common_themes/XmpButton.dart';
import '/common_constants/commonstring.dart';
import '/utils/constrants.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import '/utils/common_text_style.dart';
import 'package:lottie/lottie.dart';
import '../common_themes/app_colors.dart';

String getCurrentDate(DateTime dateTime) {
  return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
}

PopupProps<String> getPopupProps() {
  return PopupProps.menu(
      searchFieldProps: TextFieldProps(
          autofocus: true,
          padding: const EdgeInsets.all(5),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              gapPadding: 2,
              borderSide: BorderSide(color: xmpBorder, width: 0.5),
            ),
          )),
      showSearchBox: true,
      fit: FlexFit.loose);
}

Widget getDropDownBuilder(context, selectedItem) {
  return Text(
    selectedItem ?? CommonString.select,
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w400,
    ),
    overflow: TextOverflow.ellipsis,
  );
}

DropDownDecoratorProps getDropDownDecoratorProps(
    {EdgeInsetsGeometry padding =
        const EdgeInsets.symmetric(vertical: 14.0, horizontal: 10),
    bool alignLabelWithHint = false}) {
  return DropDownDecoratorProps(
    dropdownSearchDecoration: InputDecoration(
      hintText: CommonString.select,
      isDense: true,
      filled: false,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
      contentPadding: padding,
      border: InputBorder.none,
      alignLabelWithHint: alignLabelWithHint,
      suffixIcon: const Icon(
        Icons.arrow_downward,
        size: 7,
      ),
    ),
  );
}

Text getText(String text,
    [TextStyle? style, TextAlign textAlign = TextAlign.center]) {
  return Text(
    text,
    textAlign: textAlign,
    style: style,
  );
}

Widget nodataFounddata() {
  return Center(
    child: Text(
      CommonString.nodataFound,
      style: CommonStyle.greyText16w500(),
    ),
  );
}

Widget noInternet(onPress) {
  return Column(
    children: [
      Lottie.asset("assets/images/noInternet.json",
          fit: BoxFit.cover, height: 180),
      const SizedBox(height: 10.0),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          XmpButton(
              onPressed: onPress,
              textarea: "Retry",
              color: mainColor,
              fontColor: whiteColor),
        ],
      )
    ],
  );
}

Widget mapsnoInternet(onPress) {
  return Column(
    children: [
      Lottie.asset("assets/images/mapnoInternet.json",
          fit: BoxFit.cover, height: 180),
      const SizedBox(height: 10.0),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          XmpButton(
              onPressed: onPress,
              textarea: "Retry",
              color: mainColor,
              fontColor: whiteColor),
        ],
      )
    ],
  );
}

Widget errorOccurred() {
  return Center(
      child: Lottie.asset(
    "assets/images/errorOccurred.json",
  ));
}

void showProgress(BuildContext context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    useSafeArea: true,
    builder: (context) => WillPopScope(
      onWillPop: () async => false,
      child: Center(
        child: Container(
          color: Colors.transparent,
          width: 70,
          height: 70,
          child: const Center(
            child: SizedBox(
              height: 40,
              width: 40,
              child: CircularProgressIndicator(color: mainColor),
            ),
          ),
        ),
      ),
    ),
  );
}

void closeProgress(BuildContext context) {
  Navigator.of(context, rootNavigator: true).pop();
}

TextStyle headerTextSyle() {
  return const TextStyle(fontSize: 13, fontWeight: FontWeight.w700);
  // TextStyle(
  //     fontSize: 13.0, color: xmpDefaultFont, fontWeight: FontWeight.w700);
}

TextStyle headstyleMobile() {
  return const TextStyle(fontSize: 10, fontWeight: FontWeight.w800);
  // TextStyle(
  //     fontSize: 13.0, color: xmpDefaultFont, fontWeight: FontWeight.w700);
}

// Future<DateTime> getDate(BuildContext context, [DateTime? dateTime]) async {
//   DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime.now(),
//       lastDate: DateTime(2050));

//   if (pickedDate != null) {
//     return pickedDate;
//   } else {
//     return dateTime!;
//   }
// }

Future<DateTime> getFutureDate(BuildContext context,
    [DateTime? dateTime]) async {
  DateTime? pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime.now(),
    lastDate: DateTime(2050),
    builder: (BuildContext context, Widget? child) {
      return Theme(
        data: ThemeData.light().copyWith(
          primaryColor: mainColor, // Header background color

          // accentColor: mainColor, // Selected date color
          colorScheme: const ColorScheme.light(
            primary: mainColor, // Header background color
            onPrimary: whiteColor, // Header text color
            onSurface: blackColor, // Body text color
          ),
          buttonTheme: const ButtonThemeData(
            textTheme: ButtonTextTheme.primary, // Button text color
          ),
        ),
        child: child!,
      );
    },
  );

  if (pickedDate != null) {
    return pickedDate;
  } else {
    return dateTime ?? DateTime.now();
  }
}

Future<DateTime> getPastDate(BuildContext context, [DateTime? dateTime]) async {
  DateTime? pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime.now(),
    builder: (BuildContext context, Widget? child) {
      return Theme(
        data: ThemeData.light().copyWith(
          primaryColor: mainColor, // Header background color
          // accentColor: mainColor, // Selected date color
          colorScheme: const ColorScheme.light(
            primary: mainColor, // Header background color
            onPrimary: whiteColor, // Header text color
            onSurface: blackColor, // Body text color
          ),
          buttonTheme: const ButtonThemeData(
            textTheme: ButtonTextTheme.primary, // Button text color
          ),
        ),
        child: child!,
      );
    },
  );

  if (pickedDate != null) {
    return pickedDate;
  } else {
    return dateTime ?? DateTime.now();
  }
}

DateTime parseTime(String timeString) {
  try {
    final hours = int.parse(timeString.substring(0, 2));
    final minutes = int.parse(timeString.substring(3, 5));
    return DateTime(0, 1, 1, hours, minutes);
  } catch (e) {
    return DateTime.now();
  }
}

Future<TimeOfDay?> getStartTimeforDayShift(
  BuildContext context, {
  TimeOfDay? minTime,
  TimeOfDay? maxTime,
  required bool isNightShift,
}) async {
  TimeOfDay? selectedTime;
  DateTime? adjustedDateTime;
  while (true) {
    selectedTime = await showTimePicker(
      context: context,
      initialTime: minTime ?? TimeOfDay.now(),
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );
    if (selectedTime == null) {
      // User canceled the time picker
      return null;
    }
    DateTime now = DateTime.now();
    DateTime selectedDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    DateTime? minDateTime = minTime != null
        ? DateTime(now.year, now.month, now.day, minTime.hour, minTime.minute)
        : null;
    DateTime? maxDateTime = maxTime != null
        ? DateTime(now.year, now.month, now.day, maxTime.hour, maxTime.minute)
        : null;
    if (isNightShift) {
      // Adjust the selected time if it is before the minimum time
      if (minDateTime != null && selectedDateTime.isBefore(minDateTime)) {
        selectedDateTime = selectedDateTime.add(const Duration(days: 1));
        print('Selected time before minDateTime: $selectedDateTime');
      }
      // Adjust the maximum time to the next day for night shifts
      if (maxDateTime != null) {
        maxDateTime = maxDateTime.add(const Duration(days: 1));
        print('Selected time before minDateTime: $maxDateTime');
      }
      // Check if the selected time is after the adjusted maximum time
      if (maxDateTime != null && selectedDateTime.isAfter(maxDateTime)) {
        selectedDateTime = selectedDateTime.add(const Duration(days: 1));
        print('Selected time before minDateTime: $selectedDateTime');
      }
    }
    // Check if the selected time is valid
    bool isBeforeMinTime =
        minDateTime != null && selectedDateTime.isBefore(minDateTime);
    bool isAfterMaxTime =
        maxDateTime != null && selectedDateTime.isAfter(maxDateTime);
    if (isBeforeMinTime || isAfterMaxTime) {
      // Show an error message if the selected time is out of bounds
      await showDialog(
        context: context,
        builder: (context) {
          final maxFormatted =
              maxTime != null ? _formatTimeOfDay(maxTime) : 'None';
          final minFormatted =
              minTime != null ? _formatTimeOfDay(minTime) : 'None';
          return AlertDialog(
            title: Text(CommonString.invaildTime,
                style: CommonStyle.BlackText14w500()),
            content: Text(
              '${CommonString.warningTimeMessage} ${CommonString.selectTimeBtw} $minFormatted - $maxFormatted\n',
              style: CommonStyle.greyText14w400(),
            ),
            actions: <Widget>[
              TextButton(
                child: Text(
                  CommonString.ok,
                  style: CommonStyle.BlackText14w500(),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    } else {
      // Return the adjusted selected time if valid
      adjustedDateTime = selectedDateTime;
      break;
    }
  }
  // Return the adjusted selected time as TimeOfDay
  return TimeOfDay.fromDateTime(adjustedDateTime);
}

String _formatTimeOfDay(TimeOfDay? timeOfDay) {
  if (timeOfDay == null) return 'None';
  final now = DateTime.now();
  final dateTime =
      DateTime(now.year, now.month, now.day, timeOfDay.hour, timeOfDay.minute);
  final formatter = DateFormat('HH:mm');
  return formatter.format(dateTime);
}

Future<TimeOfDay?> getEndTimeforDayShift(
  BuildContext context, {
  required DateTime startDateTime, // Start date and time
  TimeOfDay? minTime,
  TimeOfDay? maxTime,
  required bool isNightShift,
}) async {
  TimeOfDay? selectedTime;

  while (true) {
    selectedTime = await showTimePicker(
      context: context,
      initialTime: maxTime ??
          TimeOfDay.fromDateTime(startDateTime), // Initialize with start time
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        );
      },
    );

    if (selectedTime == null) {
      // User canceled the time picker
      return null;
    }

    DateTime now = DateTime.now();
    DateTime selectedDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    DateTime? minDateTime = minTime != null
        ? DateTime(now.year, now.month, now.day, minTime.hour, minTime.minute)
        : null;
    DateTime? maxDateTime = maxTime != null
        ? DateTime(now.year, now.month, now.day, maxTime.hour, maxTime.minute)
        : null;

    if (isNightShift) {
      if (minDateTime != null && selectedDateTime.isBefore(minDateTime)) {
        selectedDateTime = selectedDateTime.add(const Duration(days: 1));
      }
      if (maxDateTime != null) {
        maxDateTime = maxDateTime.add(const Duration(days: 1));
      }
    }

    bool isBeforeStartTime = selectedDateTime.isBefore(startDateTime);
    bool isBeforeMinTime =
        minDateTime != null && selectedDateTime.isBefore(minDateTime);
    bool isAfterMaxTime =
        maxDateTime != null && selectedDateTime.isAfter(maxDateTime);

    if (isBeforeStartTime || isBeforeMinTime || isAfterMaxTime) {
      // Show an error message if the selected time is out of bounds
      await showDialog(
        context: context,
        builder: (context) {
          final maxFormatted =
              maxTime != null ? _formatTimeOfDay(maxTime) : 'None';
          final startFormatted = _formatDateTime(startDateTime);
          return AlertDialog(
            title: Text(CommonString.invaildTime,
                style: CommonStyle.BlackText14w500()),
            content: Text(
                '${CommonString.warningTimeMessage} ${CommonString.selectTimeBtw} $startFormatted - $maxFormatted\n',
                style: CommonStyle.greyText14w400()),
            actions: <Widget>[
              TextButton(
                child: const Text(CommonString.ok),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    } else {
      break;
    }
  }

  return selectedTime;
}

String _formatDateTime(DateTime dateTime) {
  // Format the DateTime to a readable string
  return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
}

TimeOfDay? parseTimeDownTime(String time) {
  final parts = time.split(':');
  if (parts.length == 2) {
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour != null && minute != null) {
      return TimeOfDay(hour: hour, minute: minute);
    }
  }
  return null;
}
