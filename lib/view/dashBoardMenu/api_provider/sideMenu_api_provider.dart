// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SideMenuScreenApiProvider extends ChangeNotifier {
  List<Map<String, dynamic>> navItemData = [];
  int productionIndex = 0;
  int transferIndex = 0;
  int machineMappingIndex = 0;
  int soPlanningIndex = 0;
  int partScheduleIndex = 0;
  int mrpOutputIndex = 0;
  int planIndex = 0;
  int holidaysIndex = 0;
  getSideMenuPermissions() async {
    navItemData.clear();
    navItemData = [];
    notifyListeners();
    SharedPreferences pref = await SharedPreferences.getInstance();
    bool productionReportingPermission =
        pref.getBool("Production Reporting") ?? false;
    if (productionReportingPermission == true) {
      navItemData.add({
        'leadingIcon': Icons.receipt_long_outlined,
        'title': 'Production Reporting',
        'url': 'suja/productionreporting/search',
      });
    }
    bool transferPermission = pref.getBool("Transfer") ?? false;
    if (transferPermission == true) {
      navItemData.add(
        {
          'leadingIcon': Icons.transfer_within_a_station_rounded,
          'title': 'Transfer',
          'url': 'suja/transfer/search'
        },
      );
    }

    bool machineMappingPermission = pref.getBool("Machine Mapping") ?? false;

    if (machineMappingPermission == true) {
      navItemData.add({
        'leadingIcon': Icons.settings,
        'title': 'Machine Mapping',
        'url': 'suja/machinemapping/search',
      });
    }

    bool soPlanningPermission = pref.getBool("SO Planning") ?? false;

    if (soPlanningPermission == true) {
      navItemData.add({
        'leadingIcon': Icons.assignment_outlined,
        'title': 'SO Planning',
        'url': 'suja/soplanning/search',
      });
    }

    bool partSchedulePermission = pref.getBool("Part Schedule") ?? false;

    if (partSchedulePermission == true) {
      navItemData.add({
        'leadingIcon': Icons.calendar_today_outlined,
        'title': 'Part Schedule',
        'url': 'suja/schedule/search',
      });
    }

    bool mrpOutputPermission = pref.getBool("MRP Output") ?? false;

    if (mrpOutputPermission == true) {
      navItemData.add({
        'leadingIcon': Icons.table_chart_outlined,
        'title': 'MRP Output',
        'url': 'suja/mrpoutput/search',
      });
    }

    bool planPermission = pref.getBool("Plan") ?? false;

    if (planPermission == true) {
      navItemData.add({
        'leadingIcon': Icons.event_note_outlined,
        'title': 'Plan',
        'url': 'suja/plan/search',
      });
    }

    bool holidaysPermission = pref.getBool("Holidays") ?? false;

    if (holidaysPermission == true) {
      navItemData.add({
        'leadingIcon': Icons.event_available_outlined,
        'title': 'Holidays',
        'url': 'suja/holidays/search',
      });
    }

    for (int i = 0; i < navItemData.length; i++) {
      if (navItemData[i]["title"] == "Production Reporting") {
        productionIndex = i;
      }
      if (navItemData[i]["title"] == "Transfer") {
        transferIndex = i;
      }
      if (navItemData[i]["title"] == "Machine Mapping") {
        machineMappingIndex = i;
      }
      if (navItemData[i]["title"] == "SO Planning") {
        soPlanningIndex = i;
      }
      if (navItemData[i]["title"] == "Part Schedule") {
        partScheduleIndex = i;
      }
      if (navItemData[i]["title"] == "MRP Output") {
        mrpOutputIndex = i;
      }
      if (navItemData[i]["title"] == "Plan") {
        planIndex = i;
      }
      if (navItemData[i]["title"] == "Holidays") {
        holidaysIndex = i;
      }
    }
    notifyListeners();
  }
}
