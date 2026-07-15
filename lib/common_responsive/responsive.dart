// ignore_for_file: no_leading_underscores_for_local_identifiers, curly_braces_in_flow_control_structures

import 'package:flutter/material.dart';

const int desktopScreenSize = 1024;
const int tabletScreenSize = 768;
const int mobileScreenSize = 360;

class XmpResponsive extends StatelessWidget {
  final Widget desktop;
  final Widget? tablet;
  final Widget? mobile;

  const XmpResponsive({
    Key? key,
    required this.desktop,
    this.tablet,
    this.mobile,
  }) : super(key: key);

  // This size work fine on my design, maybe you need some customization depends on your design
  // This isMobile, isTablet, isDesktop helep us later
  // This lines of code are constraits to be shandled in layout builder

  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < tabletScreenSize;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletScreenSize &&
      MediaQuery.of(context).size.width < 1024;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= desktopScreenSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constrains) {
        double _width = constrains.maxWidth;
        if (_width >= desktopScreenSize) return desktop;
        if (_width >= tabletScreenSize && _width < desktopScreenSize)
          return tablet ?? desktop;
        else
          return mobile ?? desktop;
      },
    );
  }
}
