// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/common_themes/xmp_textfield.dart';
import '/utils/constrants.dart';
import '/view/loginScreen/api_provider/login_api_provider.dart';
import 'package:provider/provider.dart';

bool? createReporting = false;
bool? submitReporting = false;
bool? completeReporting = false;
bool? cancelReporting = false;

class LoginPageScreen extends StatefulWidget {
  const LoginPageScreen({Key? key}) : super(key: key);

  @override
  _LoginPageScreenState createState() => _LoginPageScreenState();
}

class _LoginPageScreenState extends State<LoginPageScreen>
    with TickerProviderStateMixin {
  bool _obscureText = true;
  String? password = "";
  String? mToken = '';
  // Toggles the password show status
  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final loginProvider = context.read<LoginScreenProvider>();
    return SafeArea(
      child: Scaffold(
          backgroundColor: xmpPrimeColor,
          body: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: AutofillGroup(
                      child: Consumer<LoginScreenProvider>(
                          builder: (context, provider, _) {
                        return Material(
                          color: Colors.transparent,
                          elevation: 10.0,
                          child: Container(
                            decoration: BoxDecoration(
                                color: xmpPrimeColor,
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(8.0))),
                            width: XmpResponsive.isDesktop(context) ||
                                    XmpResponsive.isTablet(context)
                                ? size.width * 0.25
                                : size.width,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  SizedBox(
                                    width: XmpResponsive.isMobile(context)
                                        ? size.width * 0.45
                                        : 150,
                                    child: Center(
                                      child: Image.asset(
                                        "images/suja_shoei_logo.png",
                                        alignment: Alignment.center,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 40),
                                  Text(
                                    CommonString.signIn,
                                    style: TextStyle(
                                      fontSize: 18.0,
                                      color: xmpDefaultFont,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  if (provider.showMsgInMain)
                                    Container(
                                      width: XmpResponsive.isDesktop(context) ||
                                              XmpResponsive.isTablet(context)
                                          ? size.width * 0.25
                                          : size.width,
                                      decoration: BoxDecoration(
                                        color: xmpFailureArea,
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(5.0),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 1.0,
                                          horizontal: 16.0,
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 220,
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 5,
                                                  bottom: 5,
                                                ),
                                                child: Text(
                                                  provider.msgText ?? "",
                                                  style: TextStyle(
                                                    color: provider.msgType ==
                                                            MSG_TYPE.ERROR
                                                        ? xmpfailureMessage
                                                        : xmpSuccessMessage,
                                                    fontSize: 12,
                                                  ),
                                                  maxLines: 5,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            IconButton(
                                              icon: Icon(
                                                Icons.close,
                                                color: provider.msgType ==
                                                        MSG_TYPE.ERROR
                                                    ? xmpfailureMessage
                                                    : xmpSuccessMessage,
                                                size: 15.0,
                                              ),
                                              onPressed: () {
                                                loginProvider.removeMessage();
                                              },
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 20),
                                  XmpTextField(
                                    labelText: CommonString.userName,
                                    controller: loginProvider.username,
                                  ),
                                  const SizedBox(height: 20.0),
                                  XmpTextField(
                                    labelText: CommonString.password,
                                    controller: loginProvider.password,
                                    obscureText: _obscureText,
                                    suffixicon: GestureDetector(
                                      onTap: _toggle,
                                      child: Icon(
                                        _obscureText
                                            ? Icons.visibility
                                            : Icons.visibility_off,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 40.0),
                                  XmpButton(
                                    onPressed: () async {
                                      bool validation =
                                          loginProvider.loginValidate(context);
                                      if (validation) {
                                        loginProvider.login(context);
                                      }
                                    },
                                    textarea: CommonString.signIn,
                                    fontWeight: FontWeight.w600,
                                    color: mainColor,
                                    fontColor: xmpPrimeColor,
                                  ),
                                  const SizedBox(height: 30.0),
                                  Text(
                                    CommonString.poweredBy,
                                    style: TextStyle(color: xmpBorder),
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              );
            },
          )),
    );
  }
}
