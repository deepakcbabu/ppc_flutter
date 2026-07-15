// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';

class PageNotFound extends StatefulWidget {
  const PageNotFound({Key? key}) : super(key: key);

  @override
  State<PageNotFound> createState() => _PageNotFoundState();
}

class _PageNotFoundState extends State<PageNotFound> {
  // //
  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     Navigator.pushNamed(context, 'suja/login');
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(CommonString.pageNotFound),
      ),
    );
  }
}
