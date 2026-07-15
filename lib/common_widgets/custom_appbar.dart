import 'package:flutter/material.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';

class CustomAppBar {
  static appBarwithIcon(
      String title, context, bool? icondata, VoidCallback? onpresseddata) {
    return AppBar(
        elevation: 1,
        titleSpacing: 0,
        shadowColor: thinDividerColor,
        leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              size: 16.0,
              color: blackColor,
            ),
            onPressed: onpresseddata),
        title: Row(
          children: [
            Text(
              "  $title",
              style: CommonStyle.BlackText16w600(),
            ),
          ],
        ));
  }
}
