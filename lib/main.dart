// ignore_for_file: library_private_types_in_public_api

import 'package:flutter/material.dart';
import 'package:suja_flutter/utils/constrants.dart';
import '/view/transferScreen/api_provider/transfer_api_provider.dart';
import '/common_router/router.dart';
import '/common_router/routes.dart';
import '/utils/shared_prefs.dart';
import '/view/loginScreen/api_provider/login_api_provider.dart';
import '/view/productionReporting/api_provider/reporting_api_provider.dart';
import 'view/dashBoardMenu/api_provider/sideMenu_api_provider.dart';
import 'view/machineMapping/api_provider/machine_mapping_api_provider.dart';
import 'view/mrpOutput/api_provider/mrp_output_provider.dart';
import 'view/plan/api_provider/plan_provider.dart';
import 'view/schedule/api_provider/schedule_api_provider.dart';
import 'view/soPlanning/api_provider/so_planning_provider.dart';
import 'view/holidays/api_provider/holidays_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_strategy/url_strategy.dart';

void main() async {
  setPathUrlStrategy();
  await SharedPrefs.init();
  await SharedPrefs.jwTokenAccount();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SideMenuScreenApiProvider()),
        ChangeNotifierProvider(create: (_) => LoginScreenProvider()),
        ChangeNotifierProvider(create: (_) => ProductionReportingProvider()),
        ChangeNotifierProvider(create: (_) => TransferScreenProvider()),
        ChangeNotifierProvider(create: (_) => MachineMappingProvider()),
        ChangeNotifierProvider(create: (_) => MrpOutputProvider()),
        ChangeNotifierProvider(create: (_) => PlanProvider()),
        ChangeNotifierProvider(create: (_) => ScheduleProvider()),
        ChangeNotifierProvider(create: (_) => SoPlanningProvider()),
        ChangeNotifierProvider(create: (_) => HolidaysProvider()),
      ],
      child: const App(),
    ),
  );
}

class App extends StatefulWidget {
  const App({Key? key}) : super(key: key);

  @override
  _AppState createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    super.initState();
    AppRouter appRouter = AppRouter(
      routes: AppRoutes.routes,
      notFoundHandler: AppRoutes.routeNotFoundHandler,
    );
    appRouter.setupRoutes();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'suja',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          primaryColor: whiteColor,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          scaffoldBackgroundColor: whiteColor,
          appBarTheme: const AppBarTheme(
            backgroundColor: whiteColor,
            iconTheme: IconThemeData(color: blackColor),
          )),
      onGenerateRoute: AppRouter.router.generator,
      initialRoute: 'suja/login',
    );
  }
}
