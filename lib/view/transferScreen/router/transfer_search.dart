// ignore_for_file: library_private_types_in_public_api, sort_child_properties_last

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/common_widgets/common_screen_layout.dart';
import '/view/transferScreen/api_provider/transfer_api_provider.dart';
import '/view/transferScreen/screens/transfer_search.dart';
import '../../dashBoardMenu/api_provider/sideMenu_api_provider.dart';

class TransferRoot extends StatelessWidget {
  const TransferRoot({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sideMenuProvider = context.read<SideMenuScreenApiProvider>();
    return ChangeNotifierProvider(
      create: (context) => TransferScreenProvider(),
      child: CommonScreenLayout(
        selectedIndex: sideMenuProvider.transferIndex,
        child: const TransferSearch(),
      ),
    );
  }
}
