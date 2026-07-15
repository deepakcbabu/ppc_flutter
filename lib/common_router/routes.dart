import 'package:fluro/fluro.dart';
import '/common_model/PageNotFound.dart';
import '/view/loginScreen/screens/login_page.dart';
import '/view/productionReporting/router/production_reporting_search.dart';
import '/view/productionReporting/screens/iot/get_data_from_iot.dart';
import '/view/productionReporting/screens/consumption/consumption_reporting.dart';
import '/view/productionReporting/screens/create_view/create_reporting.dart';
import '/view/transferScreen/router/transfer_search.dart';
import '/view/machineMapping/router/machine_mapping_root.dart';
import '/view/soPlanning/screens/so_planning_search.dart';
import '/view/mrpOutput/screens/mrp_output_screen.dart';
import '/view/plan/screens/plan_screen.dart';
import '/view/schedule/screens/schedule_screen.dart';
import '/view/holidays/screen/holidays_page.dart';

class AppRoutes {
  static final routeNotFoundHandler = Handler(
    handlerFunc: (context, params) => const PageNotFound(),
  );

  // Login Router
  static final loginMain = AppRoute(
    '/suja/login',
    Handler(handlerFunc: (context, parameters) {
      return const LoginPageScreen();
    }),
    transitionType: TransitionType.inFromTop,
  );

// Search Reporting  Router
  static final productionReportingSearch = AppRoute(
    '/suja/productionreporting/search',
    Handler(handlerFunc: (context, parameters) {
      return const ProductionReportingRoot();
    }),
    transitionType: TransitionType.inFromTop,
  );

// Create Production Reporting Router
  static final productionReportingCreate = AppRoute(
    '/suja/productionreporting/create',
    Handler(handlerFunc: (context, parameters) {
      return const CreateAndViewProductionReporting();
    }),
    transitionType: TransitionType.inFromTop,
  );
  static final productionReportingEdit = AppRoute(
    '/suja/productionreporting/edit/:id',
    Handler(handlerFunc: (context, parameters) {
      String id = parameters["id"]![0];
      return CreateAndViewProductionReporting(id: id);
    }),
    transitionType: TransitionType.inFromTop,
  );
  //  Create Production Reporting Router
  static final productionConsumptionReporting = AppRoute(
    '/suja/productionreporting/create/consumptionreporting',
    Handler(handlerFunc: (context, parameters) {
      return const ConsumptionReportingScreen();
    }),
    transitionType: TransitionType.inFromTop,
  );
  static final productionConsumptionReportingEdit = AppRoute(
    '/suja/productionreporting/edit/consumptionreporting/:id',
    Handler(handlerFunc: (context, parameters) {
      String id = parameters["id"]![0];
      return ConsumptionReportingScreen(id: id);
    }),
    transitionType: TransitionType.inFromTop,
  );

// Search  Transfer Router
  static final transferSearch = AppRoute(
    '/suja/transfer/search',
    Handler(handlerFunc: (context, parameters) {
      return const TransferRoot();
    }),
    transitionType: TransitionType.inFromTop,
  );

  //Get data from IOT
  static final getDataFromIot = AppRoute(
    '/suja/productionreporting/getdatafromiot',
    Handler(handlerFunc: (context, parameters) {
      return const GetDataFromIot();
    }),
    transitionType: TransitionType.inFromTop,
  );

  // Machine Mapping Search Router
  static final machineMappingSearch = AppRoute(
    '/suja/machinemapping/search',
    Handler(handlerFunc: (context, parameters) {
      return const MachineMappingRoot();
    }),
    transitionType: TransitionType.inFromTop,
  );

  // SO Planning Search Router
  static final soPlanningSearch = AppRoute(
    '/suja/soplanning/search',
    Handler(handlerFunc: (context, parameters) {
      return const SoPlanningSearch();
    }),
    transitionType: TransitionType.inFromTop,
  );

  // Part Schedule Search Router
  static final partScheduleSearch = AppRoute(
    '/suja/schedule/search',
    Handler(handlerFunc: (context, parameters) {
      return const ScheduleScreen();
    }),
    transitionType: TransitionType.inFromTop,
  );

  // MRP Output Router
  static final mrpOutputSearch = AppRoute(
    '/suja/mrpoutput/search',
    Handler(handlerFunc: (context, parameters) {
      return const MrpOutputScreen();
    }),
    transitionType: TransitionType.inFromTop,
  );

  // Plan Router
  static final partPlanSearch = AppRoute(
    '/suja/plan/search',
    Handler(handlerFunc: (context, parameters) {
      return const PlanScreen();
    }),
    transitionType: TransitionType.inFromTop,
  );

  // Holidays Router
  static final holidaysSearch = AppRoute(
    '/suja/holidays/search',
    Handler(handlerFunc: (context, parameters) {
      return const HolidaysPage();
    }),
    transitionType: TransitionType.inFromTop,
  );

  static final List<AppRoute> routes = [
    loginMain,
    productionReportingSearch,
    productionReportingCreate,
    productionReportingEdit,
    productionConsumptionReporting,
    productionConsumptionReportingEdit,
    transferSearch,
    getDataFromIot,
    machineMappingSearch,
    soPlanningSearch,
    partScheduleSearch,
    mrpOutputSearch,
    partPlanSearch,
    holidaysSearch,
  ];
}
