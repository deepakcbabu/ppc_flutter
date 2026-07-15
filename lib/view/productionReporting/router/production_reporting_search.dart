// ignore_for_file: library_private_types_in_public_api, sort_child_properties_last

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/common_widgets/common_screen_layout.dart';
import '/view/productionReporting/api_provider/reporting_api_provider.dart';
import '/view/productionReporting/screens/search/search_reporting.dart';
import '../../dashBoardMenu/api_provider/sideMenu_api_provider.dart';

class ProductionReportingRoot extends StatelessWidget {
  const ProductionReportingRoot({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sideMenuProvider = context.read<SideMenuScreenApiProvider>();
    return ChangeNotifierProvider(
      create: (context) => ProductionReportingProvider(),
      child: CommonScreenLayout(
        selectedIndex: sideMenuProvider.productionIndex,
        child: const ProductionReportingSearch(),
      ),
    );
  }
}
