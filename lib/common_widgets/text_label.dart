import 'package:flutter/material.dart';
import '/common_themes/app_colors.dart';
import '/common_themes/textstyles.dart';

class TextLabel extends StatelessWidget {
  const TextLabel({Key? key, required this.label, this.required = true})
      : super(key: key);

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.right,
      text: TextSpan(
        text: label,
        style: regular.copyWith(color: xmpDefaultFont),
        children: [
          if (required)
            TextSpan(
              text: "*",
              style: TextStyle(color: xmpfailureMessage),
            ),
        ],
      ),
    );
  }
}
