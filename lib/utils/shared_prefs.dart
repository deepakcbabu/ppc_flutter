import '/view/productionReporting/api_provider/reporting_api_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefs {
  static late SharedPreferences prefs;
  static SharedPreferences? _jwTokenPreferences;

  static setToken(String value) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setString("token", value);
  }

  static setTokenExpiryTime(int value) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    pref.setInt("tokenExpiryTime", value);
  }

  static jwTokenAccount() async {
    _jwTokenPreferences = await SharedPreferences.getInstance();
    String? data = _jwTokenPreferences?.getString("PRODUCTION_RUN_ID");
    if (data != null) productionGroupRunid = data;
  }

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  static Future<bool> setIsLoggedIn(bool isLoggedIn) async =>
      await prefs.setBool("IS_LOGGED_IN", isLoggedIn);

  static setLoginUsername(String username) =>
      prefs.setString("USERNAME", username);
  static setPassword(String password) => prefs.setString("Password", password);

  static setProductionRunId(String value) async {
    productionGroupRunid = value;
    return _jwTokenPreferences!.setString("PRODUCTION_RUN_ID", value);
  }

  static setFacilityId(String value) async {
    facilityId = value;
    return _jwTokenPreferences!.setString("FACILITY_ID", value);
  }

  static productionReporting(bool reporting) =>
      prefs.setBool("Production Reporting", reporting);
  static transfer(bool transfer) => prefs.setBool("Transfer", transfer);
  static machineMapping(bool machineMapping) =>
      prefs.setBool("Machine Mapping", machineMapping);
  static soPlanning(bool soPlanning) =>
      prefs.setBool("SO Planning", soPlanning);
  static partSchedule(bool partSchedule) =>
      prefs.setBool("Part Schedule", partSchedule);
  static mrpOutput(bool mrpOutput) => prefs.setBool("MRP Output", mrpOutput);
  static plan(bool plan) => prefs.setBool("Plan", plan);
  static holidays(bool holidays) => prefs.setBool("Holidays", holidays);
  static menuPRCREATE(bool createreporting) =>
      prefs.setBool("PR_CREATE", createreporting);
  static menuPRSUBMIT(bool submitreporting) =>
      prefs.setBool("PR_SUBMIT", submitreporting);
  static menuPRCOMPLETE(bool completereporting) =>
      prefs.setBool("PR_COMPLETE", completereporting);
  static menuPRCANCEL(bool cancelreporting) =>
      prefs.setBool("PR_CANCEL", cancelreporting);

  static bool isLoggedIn() {
    return prefs.getBool("IS_LOGGED_IN") ?? false;
  }

  static Future<String> getToken() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString("token") ?? "";
  }

  static Future<int> getTokenExpiryTime() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getInt("tokenExpiryTime") ??
        DateTime.now().millisecondsSinceEpoch;
  }

  static Future<String?> get getProductionRunId async {
    return _jwTokenPreferences!.getString("PRODUCTION_RUN_ID");
  }

  static Future<String?> get getFacility async {
    return _jwTokenPreferences!.getString("FACILITY_ID");
  }

  static String get expiry => prefs.getString("LOGIN_EXPIRY") ?? "";
  static String get username => prefs.getString("USERNAME") ?? "";
  static String get password => prefs.getString("Password") ?? "";
  static bool get getProductionReporting =>
      prefs.getBool("Production Reporting") ?? false;
  static bool get getTransfer => prefs.getBool("Transfer") ?? false;
  static bool get getmenuPRCREATE => prefs.getBool("PR_CREATE") ?? false;
  static bool get getmenuPRSUBMIT => prefs.getBool("PR_SUBMIT") ?? false;
  static bool get getmenuPRCOMPLETE => prefs.getBool("PR_COMPLETE") ?? false;
  static bool get getmenuPRCANCEL => prefs.getBool("PR_CANCEL") ?? false;
}
