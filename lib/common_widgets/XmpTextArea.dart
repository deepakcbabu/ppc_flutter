// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:suja_flutter/utils/constrants.dart';
import '/common_themes/app_colors.dart';

class XmpTextArea extends StatelessWidget {
  final Icon? suffixicon;
  final Icon? prefixicon;
  final String? hintText;
  final String? labelText;
  final bool? focus;
  final bool? enabled;
  final bool readonly;
  final TextEditingController? controller;
  final Function()? press;
  final double? borderRadius;
  final Function(String)? onChanged;

  const XmpTextArea({
    Key? key,
    this.suffixicon,
    this.prefixicon,
    this.hintText,
    this.labelText,
    this.controller,
    this.press,
    this.onChanged,
    this.borderRadius,
    this.enabled,
    this.readonly = false,
    this.focus,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      style: TextStyle(
        fontSize: 14.0,
        color: xmpDefaultFont,
      ),
      controller: controller,
      maxLines: 4,
      onTap: press,
      onChanged: onChanged,
      autofocus: focus == null ? false : true,
      enabled: enabled == null ? true : false,
      readOnly: readonly,
      decoration: InputDecoration(
        labelText: labelText,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12.0, horizontal: 15),
        fillColor: whiteColor,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius ?? 5),
          borderSide: BorderSide(width: 0.5, color: xmpBorder),
        ),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(width: 0.5, color: xmpBorder)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5.0),
            borderSide: BorderSide(width: 0.5, color: xmpBorder)),
        hintText: hintText,
        hintStyle: const TextStyle(fontSize: 14, color: blackColor),
        suffixIcon: suffixicon,
        suffixStyle: const TextStyle(color: blackColor,),
        prefixIcon: prefixicon,
        isDense: true,
      ),
    );
  }
}
