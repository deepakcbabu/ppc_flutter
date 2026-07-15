import 'package:flutter/material.dart';
import '../common_themes/app_colors.dart';
import '../common_themes/textstyles.dart';

class XmpButton extends StatelessWidget {
  const XmpButton({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    this.tooltip = "",
  });

  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Tooltip(
        message: tooltip,
        child: ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Icon(icon, size: 20),
                ),
              Text(text, style: regular),
            ],
          ),
        ),
      ),
    );
  }
}

class XmpOutlineButton extends StatelessWidget {
  const XmpOutlineButton(
      {super.key, required this.text, required this.onTap, this.icon});

  final String text;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: xmpBorder,
          fixedSize: const Size.fromHeight(34),
        ),
        child: Row(
          children: [
            if (icon != null)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Icon(icon),
              ),
            Text(text, style: regular.copyWith(color: xmpDefaultFont)),
          ],
        ),
      ),
    );
  }
}
