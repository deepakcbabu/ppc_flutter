// ignore_for_file: file_names

import 'package:flutter/material.dart';
import '/utils/constrants.dart';

class XmpRadioButton extends StatefulWidget {
  const XmpRadioButton({
    super.key,
    this.value,
    this.groupValue,
    required this.onChanged,
    this.color,
  });
  final int? value;
  final int? groupValue;
  final Function(dynamic)? onChanged;
  final Color? color;

  @override
  State<XmpRadioButton> createState() => _XmpRadioButtonState();
}

class _XmpRadioButtonState extends State<XmpRadioButton> {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Radio(
            value: widget.value,
            groupValue: 1,
            onChanged: widget.onChanged,
            activeColor: blueColor),
      ],
    );
  }
}
