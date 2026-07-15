// ignore_for_file: file_names, library_private_types_in_public_api

import 'dart:async';
import 'package:flutter/material.dart';
import '/view/dashBoardMenu/api_provider/sideMenu_api_provider.dart';
import '/common_constants/commonstring.dart';
import '/common_responsive/responsive.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/utils/custom_divider.dart';
import '/utils/shared_prefs.dart';
import '/view/loginScreen/screens/login_page.dart';
import 'package:provider/provider.dart';

class SideMenuScreen extends StatefulWidget {
  final int selectedIndex;
  const SideMenuScreen({
    Key? key,
    required this.selectedIndex,
  }) : super(key: key);

  @override
  _SideMenuScreenState createState() => _SideMenuScreenState();
}

class _SideMenuScreenState extends State<SideMenuScreen> {
  @override
  void initState() {
    super.initState();
    Timer.run(() {
      context.read<SideMenuScreenApiProvider>().getSideMenuPermissions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Drawer(
        elevation: 0.0,
        child: Stack(alignment: Alignment.bottomLeft, children: [
          Consumer<SideMenuScreenApiProvider>(builder: (context, pr, _) {
            return ListView(children: [
              Column(
                children: [
                  sideMenuHeader(context),
                  ...sideMenuItems(
                    context: context,
                    itemData: pr.navItemData,
                  ),
                ],
              ),
            ]);
          }),
          if (XmpResponsive.isMobile(context))
            Material(
                elevation: 3.0,
                child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8)),
                      color: whiteColor,
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.pushNamed(context, 'suja/login');
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (BuildContext context) =>
                                    const LoginPageScreen()));
                      },
                      title: Text(CommonString.logout,
                          style: CommonStyle.RedText14w400()),
                    )))
        ]),
      ),
    );
  }

  sideMenuHeader(BuildContext context) {
    String userName = SharedPrefs.username;
    if (XmpResponsive.isDesktop(context)) {
      return Container(
        height: 56,
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Center(
          child: SizedBox(
            height: 28,
            child: Image.asset(
              'images/suja_shoei_logo.png',
              fit: BoxFit.fill,
            ),
          ),
        ),
      );
    }
    return SizedBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  child: Container(color: blackColor),
                ),
                const SizedBox(width: 16),
                Text(userName.toString(), style: CommonStyle.BlackText14w500()),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close_rounded,
                  ),
                )
              ],
            ),
          ),
          CustomDivider.ThinDivider()
        ],
      ),
    );
  }

  sideMenuItems({context, itemData}) {
    List<Widget> menuItems = [];
    for (int i = 0; i < itemData.length; i++) {
      menuItems.add(
        ListTile(
          horizontalTitleGap: 10,
          tileColor: widget.selectedIndex == i ? mainColor : whiteColor,
          minLeadingWidth: 10,
          leading: Icon(
            itemData[i]['leadingIcon'],
            size: 20,
            color: widget.selectedIndex == i ? whiteColor : blackColor,
          ),
          title: Text(itemData[i]['title'],
              style: widget.selectedIndex == i
                  ? CommonStyle.WhiteText14w500()
                  : CommonStyle.BlackText14w500()),
          trailing: Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: widget.selectedIndex == i ? whiteColor : blackColor,
          ),
          onTap: () {
            if (XmpResponsive.isMobile(context)) {
              Navigator.pop(context);
            }
            Navigator.pushNamed(context, itemData[i]['url']);
          },
        ),
      );
    }
    return menuItems;
  }
}
