// ignore_for_file: unnecessary_null_comparison

extension StringExtension on String {
  String trimToFourDigit() {
    if (this == null || this == '') {
      return "";
    } else {
      return double.parse(this).toStringAsFixed(4).toString();
    }
  }
}
