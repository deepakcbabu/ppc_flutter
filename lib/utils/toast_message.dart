import 'package:flutter/material.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';

//To - Do
showToast(BuildContext context, msg) {
  final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      padding: const EdgeInsets.all(10.0),
      backgroundColor: Colors.red.shade50,
      content: Row(
        children: [
          const Icon(Icons.warning_amber_outlined, color: Colors.red, size: 20),
          const SizedBox(width: 5.0),
          SizedBox(
            width: MediaQuery.of(context).size.width / 1.3,
            child: Text(
              msg,
              style: CommonStyle.RedText16w500(),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: BorderSide(
          color: Colors.red.shade700, // Dark color for the outline
          width: 1.0, // Width of the border
        ),
      ));
  // ignore: avoid_single_cascade_in_expression_statements
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

showToastSucess(BuildContext context, msg) {
  final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      padding: const EdgeInsets.all(10.0),
      backgroundColor: Colors.green.shade50,
      content: Row(
        children: [
          const Icon(Icons.task_alt_outlined, color: Colors.green, size: 20),
          const SizedBox(width: 5.0),
          SizedBox(
            width: MediaQuery.of(context).size.width / 1.3,
            child: Text(
              msg,
              style: CommonStyle.greenText16w500(),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
        side: BorderSide(
          color: Colors.green.shade700, // Dark color for the outline
          width: 1.0, // Width of the border
        ),
      ));
  // ignore: avoid_single_cascade_in_expression_statements
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

showsnackBarRedBgText(BuildContext context, msg) {
  final snackBar = SnackBar(
      behavior: SnackBarBehavior.floating,
      padding: const EdgeInsets.all(10.0),
      backgroundColor: redColor,
      content: Text(
        msg,
        style: CommonStyle.WhiteText14w400(),
        textAlign: TextAlign.center,
      ));
  // ignore: avoid_single_cascade_in_expression_statements
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
