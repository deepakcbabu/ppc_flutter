// ignore_for_file: library_private_types_in_public_api, sort_child_properties_last

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/common_constants/commonstring.dart';
import '/common_widgets/common_screen_layout.dart';
import '/view/machineMapping/api_provider/machine_mapping_api_provider.dart';
import '/view/machineMapping/screens/mac_map_search/machine_mapping_screen.dart';
import '../../dashBoardMenu/api_provider/sideMenu_api_provider.dart';

class MachineMappingRoot extends StatelessWidget {
  const MachineMappingRoot({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sideMenuProvider = context.read<SideMenuScreenApiProvider>();
    return ChangeNotifierProvider(
      create: (context) => MachineMappingProvider(),
      child: CommonScreenLayout(
        selectedIndex: sideMenuProvider.machineMappingIndex,
        appBarTitle: CommonString.machineMapping,
        child: const MachineMappingScreen(),
      ),
    );
  }
}
