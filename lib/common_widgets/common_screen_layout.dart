import 'package:flutter/material.dart';
import '/common_constants/commonstring.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/app_colors.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/dashBoardMenu/api_provider/sideMenu_api_provider.dart';
import '/view/dashBoardMenu/screens/sideMenu_page.dart';
import '/view/loginScreen/screens/login_page.dart';
import 'package:provider/provider.dart';

/// A common screen layout used across all main screens.
///
/// Handles:
/// - Responsive layout (desktop side menu vs mobile drawer)
/// - Top bar with help icon and account avatar (desktop)
/// - Logout popup menu
///
/// Usage:
/// ```dart
/// CommonScreenLayout(
///   selectedIndex: sideMenuProvider.machineMappingIndex,
///   appBarTitle: "Machine Mapping",   // optional, for mobile app bar
///   child: YourContentWidget(),
/// )
/// ```
class CommonScreenLayout extends StatelessWidget {
  /// The content widget to display in the main area.
  final Widget child;

  /// The selected index for the side menu highlighting.
  final int selectedIndex;

  /// Optional title for the mobile AppBar.
  /// If null, the xmplar logo image is shown instead.
  final String? appBarTitle;

  const CommonScreenLayout({
    super.key,
    required this.child,
    required this.selectedIndex,
    this.appBarTitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = XmpResponsive.isDesktop(context);

    return Scaffold(
      backgroundColor: homepagecolor,
      appBar: !isDesktop ? _buildMobileAppBar() : null,
      drawer: !isDesktop
          ? SideMenuScreen(selectedIndex: selectedIndex)
          : null,
      body: isDesktop
          ? Row(
              children: [
                SizedBox(
                  width: 230,
                  child: SideMenuScreen(selectedIndex: selectedIndex),
                ),
                Expanded(
                  flex: 5,
                  child: Column(
                    children: [
                      _buildDesktopTopBar(context),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            )
          : child,
    );
  }

  /// Builds the mobile AppBar.
  /// Shows [appBarTitle] if provided, otherwise shows the logo image.
  PreferredSizeWidget _buildMobileAppBar() {
    if (appBarTitle != null) {
      return AppBar(
        elevation: 0.0,
        backgroundColor: xmpPrimeColor,
        title: Text(appBarTitle!, style: CommonStyle.BlackText16w600()),
        centerTitle: true,
      );
    }
    return AppBar(
      elevation: 0.0,
      title: SizedBox(
        height: 28,
        child: Image.asset(
          "images/suja_shoei_logo.png",
          fit: BoxFit.contain,
        ),
      ),
      centerTitle: true,
    );
  }

  /// Builds the desktop top bar with help icon and account avatar.
  Widget _buildDesktopTopBar(BuildContext context) {
    return Container(
      height: 56,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Icon(Icons.help_outline, color: Colors.black),
            const SizedBox(width: 16.0),
            GestureDetector(
              onTap: () => _showPopupMenu(context),
              child: const CircleAvatar(
                radius: 16.0,
                backgroundColor: Colors.black,
                child: Icon(Icons.account_circle, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows the logout popup menu.
  void _showPopupMenu(BuildContext context) async {
    await showMenu(
      context: context,
      position: const RelativeRect.fromLTRB(1000, 10, 0, 0),
      items: [
        PopupMenuItem<String>(
          value: CommonString.logout,
          onTap: () {
            Navigator.pushNamed(context, 'suja/login');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (BuildContext context) => const LoginPageScreen(),
              ),
            );
          },
          child: Text(
            CommonString.logout,
            style: CommonStyle.BlackText16w500(),
          ),
        ),
      ],
      elevation: 8.0,
    );
  }
}
