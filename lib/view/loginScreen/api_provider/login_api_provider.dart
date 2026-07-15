import '/view/loginScreen/screens/login_page.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/common_constants/constants.dart';
import '/common_model/ApiError.dart';
import '/common_network/api_service.dart';
import '/view/loginScreen/response_model/login_model.dart';
import 'package:flutter/material.dart';
import '/utils/shared_prefs.dart';

class LoginScreenProvider extends ChangeNotifier {
// show error message
  bool visibilityInOut = false;
  bool showMsgInMain = false;
  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  String? msgText;
  int? val = 0;
  int productionIndex = 0;
  int transferIndex = 0;
  int machineMappingIndex = 0;
  int soPlanningIndex = 0;
  int partScheduleIndex = 0;
  int mrpOutputIndex = 0;
  int planIndex = 0;
  int holidaysIndex = 0;

  List<Map<String, dynamic>> navItemData1 = [];

  // Controllers
  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();

  // Api Response
  LoginResponse? currentUser;

  // Extra Parameters
  String? usernames;

  // Show Message and Bool Message
  removeMessage() {
    showMsgInMain = false;
    notifyListeners();
  }

  showMessage(MSG_TYPE type, String msg) async {
    showMsgInMain = true;
    msgText = msg;
    msgType = type;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 5));
    showMsgInMain = false;
    notifyListeners();
  }

  // vaildation
  bool loginValidate(context) {
    if (username.text.isEmpty) {
      showMessage(context, CommonString.usernameRequired.toString());
      notifyListeners();
      return false;
    } else if (password.text.isEmpty) {
      showMessage(context, CommonString.passwordRequired.toString());
      notifyListeners();
      return false;
    } else {
      return true;
    }
  }

  // --------------------------------------------API METHOD-------------------------------------------------

  login(context) async {
    try {
      final loginResponse = await ApiService()
          .get(apiEndpoint: Endpoints.login, tx: TxnID.login, mandParams: {
        ApiKeys.username: username.text.toString(),
        ApiKeys.password: password.text.toString(),
      }, addParams: {});
      final response = LoginResponse.fromJson(loginResponse);
      if (response.userId.isNotEmpty) {
        currentUser = response;
        usernames = response.username;
        SharedPrefs.setIsLoggedIn(true);
        SharedPrefs.setLoginUsername(usernames!);
        SharedPrefs.setPassword(password.text.toString());
        SharedPrefs.setToken(response.token);
        DateTime tokenExpiryDate = DateTime.now();
        String tokenExpiryString = response.expiry.toString();
        if (tokenExpiryString.isNotEmpty) {
          tokenExpiryDate = DateTime.parse(tokenExpiryString);
        }
        SharedPrefs.setTokenExpiryTime(tokenExpiryDate.millisecondsSinceEpoch);
        await SharedPrefs.setIsLoggedIn(true);
      }
      getUserPermission(context);
      notifyListeners();
    } on ApiError catch (e) {
      showMessage(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  getUserPermission(context) async {
    navItemData1 = [];
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.userpermission,
        mandParams: {
          ApiKeys.username: username.text.toString(),
          ApiKeys.password: password.text.toString(),
        },
        addParams: {},
      );

      navItemData1.clear();

      var data = res["componentHasPermission"];

      var permissionProductionReporting = data["PRODUCTION_REPORTING"];
      if (permissionProductionReporting == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.receipt_long_outlined,
          'title': 'Production Reporting',
          'url': 'suja/productionreporting/search'
        });
        SharedPrefs.productionReporting(true);
      } else {
        SharedPrefs.productionReporting(false);
      }

      var permissionTransfer = data["TRANSFER"];
      if (permissionTransfer == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.transfer_within_a_station_rounded,
          'title': 'Transfer',
          'url': 'suja/transfer/search'
        });
        SharedPrefs.transfer(true);
      } else {
        SharedPrefs.transfer(false);
      }

      var permissionMachineMapping = data["MACHINE_MAPPING"];
      if (permissionMachineMapping == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.settings,
          'title': 'Machine Mapping',
          'url': 'suja/machinemapping/search'
        });
        SharedPrefs.machineMapping(true);
      } else {
        SharedPrefs.machineMapping(false);
      }

      var permissionSoPlanning = data["PART_SO_PLANNING"];
      if (permissionSoPlanning == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.assignment_outlined,
          'title': 'SO Planning',
          'url': 'suja/soplanning/search'
        });
        SharedPrefs.soPlanning(true);
      } else {
        SharedPrefs.soPlanning(false);
      }

      var permissionPartSchedule = data["PART_SCHEDULE"];
      if (permissionPartSchedule == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.calendar_today_outlined,
          'title': 'Part Schedule',
          'url': 'suja/schedule/search'
        });
        SharedPrefs.partSchedule(true);
      } else {
        SharedPrefs.partSchedule(false);
      }

      var permissionMrpOutput = data["MRP_OUTPUT"];
      if (permissionMrpOutput == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.table_chart_outlined,
          'title': 'MRP Output',
          'url': 'suja/mrpoutput/search'
        });
        SharedPrefs.mrpOutput(true);
      } else {
        SharedPrefs.mrpOutput(false);
      }

      var permissionPlan = data["PART_PLAN"];
      if (permissionPlan == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.event_note_outlined,
          'title': 'Plan',
          'url': 'suja/plan/search'
        });
        SharedPrefs.plan(true);
      } else {
        SharedPrefs.plan(false);
      }

      var permissionHolidays = data["PART_HOLIDAY"];
      if (permissionHolidays == "yes") {
        navItemData1.add({
          'leadingIcon': Icons.event_available_outlined,
          'title': 'Holidays',
          'url': 'suja/holidays/search'
        });
        SharedPrefs.holidays(true);
      } else {
        SharedPrefs.holidays(false);
      }

      for (int i = 0; i < navItemData1.length; i++) {
        String title = navItemData1[i]['title'];

        if (title == "Production Reporting") {
          productionIndex = i;
        } else if (title == "Transfer") {
          transferIndex = i;
        } else if (title == "Machine Mapping") {
          machineMappingIndex = i;
        } else if (title == "SO Planning") {
          soPlanningIndex = i;
        } else if (title == "Part Schedule") {
          partScheduleIndex = i;
        } else if (title == "MRP Output") {
          mrpOutputIndex = i;
        } else if (title == "Plan") {
          planIndex = i;
        } else if (title == "Holidays") {
          holidaysIndex = i;
        }
      }

      menuPermissionListApi(context);
      notifyListeners();
    } on ApiError catch (e) {
      showMessage(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  menuPermissionListApi(context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.menuPermissionList,
          mandParams: {},
          addParams: {});
      username = TextEditingController();
      password = TextEditingController();
      var data = res["menuPermissionList"];
      String menuPRCREATE = data["PR_CREATE"] ?? "";
      String menuPRSUBMIT = data["PR_SUBMIT"] ?? "";
      String menuPRCOMPLETE = data["PR_COMPLETE"] ?? "";
      String menuPRCANCEL = data["PR_CANCEL"] ?? "";
      if (menuPRCREATE.toLowerCase() == "yes") {
        SharedPrefs.menuPRCREATE(true);
        createReporting = true;
      } else {
        SharedPrefs.menuPRCREATE(false);
        createReporting = false;
      }
      if (menuPRSUBMIT.toLowerCase() == "yes") {
        SharedPrefs.menuPRSUBMIT(true);
        submitReporting = true;
      } else {
        SharedPrefs.menuPRSUBMIT(false);
        submitReporting = false;
      }
      if (menuPRCOMPLETE.toLowerCase() == "yes") {
        SharedPrefs.menuPRCOMPLETE(true);
        completeReporting = true;
      } else {
        SharedPrefs.menuPRCOMPLETE(false);
        completeReporting = false;
      }
      if (menuPRCANCEL.toLowerCase() == "yes") {
        SharedPrefs.menuPRCANCEL(true);
        cancelReporting = true;
      } else {
        SharedPrefs.menuPRCANCEL(false);
        cancelReporting = false;
      }
      Navigator.of(context).pushNamed(navItemData1[0]["url"]);
      notifyListeners();
    } on ApiError catch (e) {
      showMessage(MSG_TYPE.ERROR, e.details.toString());
    }
  }
}
