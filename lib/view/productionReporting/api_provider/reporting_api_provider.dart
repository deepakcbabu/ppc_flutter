// ignore_for_file: unnecessary_null_comparison, avoid_print, library_prefixes, prefer_interpolation_to_compose_strings, unused_local_variable

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:suja_flutter/view/productionReporting/response_model/get_scrap_details.dart';
import 'package:suja_flutter/view/productionReporting/response_model/operator_inspected_model.dart';
import 'package:suja_flutter/view/productionReporting/response_model/reject_reason_model.dart'
    as reason;
import 'package:suja_flutter/view/productionReporting/response_model/rework_reason_model.dart'
    as reason;
import 'package:suja_flutter/view/productionReporting/response_model/tool_list_response.dart'
    as tool;
import 'package:intl/intl.dart';
import 'package:suja_flutter/common_extension.dart/extension.dart';
import 'package:suja_flutter/utils/common_function.dart';
import 'package:suja_flutter/view/loginScreen/screens/login_page.dart';
import 'package:suja_flutter/view/productionReporting/utilis/common_utils.dart';
import 'package:suja_flutter/view/productionReporting/utilis/consumption_reporting_utils.dart';
import '../response_model/edit_consumption_reporting_model.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/common_model/ApiError.dart';
import '/utils/shared_prefs.dart';
import '/view/productionReporting/response_model/bom_table_model.dart'
    as getBom;
import '/view/productionReporting/response_model/create_reporting_model.dart';
import '/view/productionReporting/response_model/edit_consumption_reporting_model.dart'
    as edit;
import '/view/productionReporting/response_model/edit_reporting_model.dart';
import '/view/productionReporting/response_model/inbuilt_model.dart';
import '/view/productionReporting/response_model/machine_dropdown_model.dart';
import '/view/productionReporting/response_model/product_consumption_dropdown_model.dart'
    as consum;
import '/view/productionReporting/response_model/product_dropdown_model.dart';
import '/view/productionReporting/response_model/reason_downtime_dropdown.dart'
    as reason;
import '/view/productionReporting/response_model/view_summary_list_model.dart';
import '/view/productionReporting/router/production_reporting_search.dart';
import 'package:path_provider/path_provider.dart';
import '../../../common_constants/api_keys.dart';
import '../../../common_constants/endpoints.dart';
import '../../../common_constants/txn_ids.dart';
import '../../../common_network/api_service.dart';
import '../response_model/facility_dropdown_model.dart';
import '../response_model/shift_dropdown_model.dart';
import '../response_model/workcenter_dropdown_model.dart';
import "package:universal_html/html.dart" as HTML;

String? productionGroupRunid = "";
String? facilityId = "";

// for handling the bommap on remove added this model
class StdQtyModel {
  final String rawMaterialId;
  final double stdQty;

  StdQtyModel({this.rawMaterialId = "", this.stdQty = 0.0});
}

class ProductionReportingProvider extends ChangeNotifier {
  //show error message variabels
  bool showMsgInMain = false;
  String? msgText;
  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  // show Error Messgae for POP-UP
  bool showMsgInPopUp = false;
  // Search Controllers
  TextEditingController searchFromDateController = TextEditingController();
  TextEditingController searchToDateController = TextEditingController();
  TextEditingController searchapiFromDateController = TextEditingController();
  TextEditingController searchapiToDateController = TextEditingController();
  TextEditingController actualQtyController = TextEditingController();
  TextEditingController reasonSummaryController = TextEditingController();
  TextEditingController downtimeController = TextEditingController();
  TextEditingController internalbatchNoController = TextEditingController();

  //Search Parameters
  String? searchWorkCenterDesc = CommonString.select;
  String? searchWorkCenterId = "";
  String? searchFacilityDesc = CommonString.select;
  String? searchFacilityId = "";
  String? searchShiftDesc = CommonString.select;
  String? searchShiftId = "";
  String totalScrapFactorConsum = "0.0";
  String totalActualQtyConsum = "0.0";
  String overallTotalStdQtyConsum = "0.0";

  // Consumption Reporting Parameters & Controllers
  TextEditingController consumptionquatityController = TextEditingController();
  TextEditingController scrapController = TextEditingController();
  String? consumptionproductNameDesc = CommonString.select;
  String? consumptionproductNameId = "";
  String? consumptionQoh = "";
  String? consumptionAtp = "";
  String? consumptionUom = "";
  String? reGrindedMaterial = "No";
  List<ScrapDetails> scrapDetails = [];
  List<ScrapDetails> cancelScrap = [];

  bool? hideQuantity = false;
  int bomItem = 1;

  // Check Box for Search Screen
  bool? all = false;
  bool? pending = false;
  bool? cancelled = false;
  bool? completed = false;
  bool? hideTable = false;
  bool? submitted = false;

  // Extra Parameter for Create
  String? createFacilityDesc = CommonString.select;
  String? createFacilityId = "";
  String createWorkCenterDesc = CommonString.select;
  String? createWorkCenterId = "";
  String? createShiftDesc = CommonString.select;
  String? createShiftId = "";
  String? createMachineNumberDesc = CommonString.select;
  String? createMachineNumberId = "";
  String? createProductDesc = CommonString.select;
  String? createProductId = "";
  // String? toolId = "";
  String? operatorDesc = CommonString.select;
  String? operatorId = "";
  String? grossWt = "";
  String? netWt = "";
  String? inspectedDesc = CommonString.select;
  String? inspectedId = "";
  String? createrejectedUOM = "";
  String? createaccepetedUOM = "";
  String? createUnitWeight = "";
  String? createShiftStartTimeApi = "";
  String? createShiftEndTimeApi = "";
  String? createShiftStartTimeUI = "";
  String? createShiftEndTimeUI = "";
  String? statusId = "PROD_GROUP_CREATED";
  String? statusIdforConsumption = "PROD_GROUP_CREATED";
  bool deleteIconShow = true;

  // IoT Data Variables
  String? iotFacilityDesc = CommonString.select;
  String? iotFacilityId = "";
  String? iotWorkCenterDesc = CommonString.select;
  String? iotWorkCenterId = "";
  String? iotMachineDesc = CommonString.select;
  String? iotMachineId = "";
  String? iotShiftDesc = CommonString.select;
  String? iotShiftId = "";
  TextEditingController iotDateController = TextEditingController();
  TextEditingController iotDateApiController = TextEditingController();

  // Create Controllers
  String? getTodayDateParameter = "";
  String? yesterdayDateParameter = DateFormat('yyyy-MM-dd')
      .format(DateTime.now().add(const Duration(days: -1)));
  String? tomorrowDateParameter = DateFormat('yyyy-MM-dd')
      .format(DateTime.now().add(const Duration(days: 1)));
  String? getNextDayDateParameter = "";
  TextEditingController createaccepetedController = TextEditingController();
  TextEditingController createPlanController = TextEditingController();
  TextEditingController createdRejectedQtyController = TextEditingController();
  TextEditingController createApiDateController = TextEditingController();
  TextEditingController createDateController = TextEditingController();

  // Local Table Add the Data
  List<CreateProductionReportingLocal> createReportingLocalTable = [];

  List<ConsumptionReportingLocal> consumptionReportingLocal = [];

  // Show Meassage Error
  showMessage(MSG_TYPE type, String msg) async {
    showMsgInMain = true;
    msgText = msg;
    msgType = type;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 5));
    showMsgInMain = false;
    notifyListeners();
  }

  removeMessage() {
    showMsgInMain = false;
    notifyListeners();
  }

  // Show Meassage Error
  showMessagePopUp(MSG_TYPE type, String msg) async {
    showMsgInPopUp = true;
    msgText = msg;
    msgType = type;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 5));
    showMsgInPopUp = false;
    notifyListeners();
  }

  removeMessagePopUp() {
    showMsgInPopUp = false;
    notifyListeners();
  }

  allClearField() {
    searchFromDateController = TextEditingController();
    searchToDateController = TextEditingController();
    searchapiFromDateController = TextEditingController();
    searchapiToDateController = TextEditingController();
    actualQtyController = TextEditingController();
    reasonSummaryController = TextEditingController();
    searchWorkCenterDesc = CommonString.select;
    searchWorkCenterId = "";
    searchFacilityDesc = CommonString.select;
    searchFacilityId = "";
    searchShiftDesc = CommonString.select;
    searchShiftId = "";
    consumptionquatityController = TextEditingController();
    consumptionproductNameDesc = CommonString.select;
    consumptionproductNameId = "";
    consumptionQoh = "";
    consumptionAtp = "";
    consumptionUom = "";
    reGrindedMaterial = "No";
    hideQuantity = false;
    bomItem = 1;
    createFacilityDesc = CommonString.select;
    createFacilityId = "";
    createWorkCenterDesc = CommonString.select;
    createWorkCenterId = "";
    createShiftDesc = CommonString.select;
    createShiftId = "";
    createMachineNumberDesc = CommonString.select;
    createMachineNumberId = "";
    createProductDesc = CommonString.select;
    createProductId = "";
    // toolId = "";
    operatorDesc = CommonString.select;
    operatorId = "";
    inspectedDesc = CommonString.select;
    inspectedId = "";
    internalbatchNoController = TextEditingController();
    createrejectedUOM = "";
    createaccepetedUOM = "";
    createUnitWeight = "";
    createShiftStartTimeApi = "";
    createShiftEndTimeApi = "";
    createShiftStartTimeUI = "";
    createShiftEndTimeUI = "";
    createaccepetedController = TextEditingController();
    createPlanController = TextEditingController();
    createdRejectedQtyController = TextEditingController();
    createApiDateController = TextEditingController();
    createDateController = TextEditingController();
    createReportingLocalTable = [];
    consumptionReportingLocal = [];
    productionGroupRunid = "";
    facilityId = "";
    statusId = "PROD_GROUP_CREATED";
    statusIdforConsumption = "PROD_GROUP_CREATED";
    rawMaterialMap = {};
    bomMap = {};
    selectedTools = [];
    // IoT Clear Fields
    iotFacilityDesc = CommonString.select;
    iotFacilityId = "";
    iotWorkCenterDesc = CommonString.select;
    iotWorkCenterId = "";
    iotMachineDesc = CommonString.select;
    iotMachineId = "";
    iotShiftDesc = CommonString.select;
    iotShiftId = "";
    iotDateController = TextEditingController();
    iotDateApiController = TextEditingController();
  }

  void populateIotData(Map<String, dynamic> iotData) {
    try {
      final iot = iotData['iotProductionData'];
      if (iot is! Map<String, dynamic>) {
        throw Exception('Invalid iotProductionData format');
      }
      final runs = (iot['productionRun'] ?? []);
      if (runs is! List<dynamic>) {
        throw Exception('Invalid productionRun format');
      }
      
      createReportingLocalTable = [];
      for (final item in runs) {
        if (item is! Map<String, dynamic>) continue;
        final Map<String, dynamic> map = item;
        final rejList = (map['rejectionReasonsList'] ?? []);
        if (rejList is! List<dynamic>) continue;
        final tools = (map['toolList'] ?? []);
        if (tools is! List<dynamic>) continue;

        createReportingLocalTable.add(CreateProductionReportingLocal(
          planQuantity: map['acceptedQuantity']?.toString() ?? '',
          internalBatchNo: '',
          inspectedById: '',
          operatorId: map['operator']?.toString() ?? '',
          netWt: '',
          grossWt: '',
          toolList: tools.map((t) => t is Map<String, dynamic> ? ToolListItem(toolId: t['toolId']?.toString() ?? '') : ToolListItem(toolId: '')).toList(),
          reworkQty: TextEditingController(text: '0'),
          rejectedPopup: RejectedPopup(
            machineName: map['machineNo']?.toString() ?? '',
            product: map['productName']?.toString() ?? '',
            totalRejectedQty: map['rejectedQuantity']?.toString() ?? '0',
            rejectedReasonId: '',
            rejectedReasonDesc: '',
            rejectedQty: TextEditingController(),
            rejectedLocationDesc: '',
            rejectedLocationId: '',
            rejectedDataTable: rejList.map((rej) {
              if (rej is! Map<String, dynamic>) return RejectedDataTable(rejectLocationId: '', rejectedReasDesc: '', rejectedReasId: '', qty: '');
              final r = rej;
              return RejectedDataTable(
                rejectLocationId: r['rejectionLocation']?.toString() ?? '',
                rejectedReasDesc: r['rejectionReasonDesc']?.toString() ?? '',
                rejectedReasId: r['rejectionReasonId']?.toString() ?? '',
                qty: r['rejectionQuantity']?.toString() ?? '',
              );
            }).toList(),
          ),
          reworkPopup: ReworkPopup(
            machineName: map['routingId']?.toString() ?? '',
            product: map['productName']?.toString() ?? '',
            totalReworkQty: '0',
            reworkReasonDesc: '',
            reworkReasonId: '',
            reworkQty: TextEditingController(),
            reworkLocationDesc: '',
            reworkLocationId: '',
            reworkDataTable: [],
          ),
          workEffortId: map['routingId']?.toString() ?? '',
          checkBox: true,
          machineNumber: map['machineNo']?.toString() ?? '',
          machineNumberId: map['routingId']?.toString() ?? '',
          productIdName: "${map['productName'] ?? ''} [${map['productId'] ?? ''}]",
          productId: map['productId']?.toString() ?? '',
          startTimeUI: TextEditingController(text: (map['startDate']?.toString() ?? '').length >= 16 ? (map['startDate']?.toString().substring(11, 16)) : ''),
          startTimeApi: TextEditingController(text: map['startDate']?.toString() ?? ''),
          endTimeUI: TextEditingController(text: (map['endDate']?.toString() ?? '').length >= 16 ? (map['endDate']?.toString().substring(11, 16)) : ''),
          endTimeApi: TextEditingController(text: map['endDate']?.toString() ?? ''),
          unitWt: TextEditingController(text: ''),
          acceptedQty: TextEditingController(text: map['acceptedQuantity']?.toString() ?? '0'),
          uom: '',
          rejectedQty: TextEditingController(text: map['rejectedQuantity']?.toString() ?? '0'),
          rejectedUom: '',
          producedWtKg: '',
          rejectedWtKg: TextEditingController(text: '0'),
          downTime: TextEditingController(text: 'hh:mm'),
          downTimeList: DownTimeList(
            downTimeTimeUI: TextEditingController(text: 'hh:mm'),
            downTimeSeqId: '',
            downTimeTimeApi: TextEditingController(text: '0'),
            downTimeReasonDesc: '',
            downTimeReasonId: '',
            downTimeComments: TextEditingController(text: ''),
          ),
        ));
      }

      // Update create screen context values from IoT payload
      createFacilityId = iot['facilityId']?.toString() ?? iotFacilityId;
      createFacilityDesc = iot['facilityName']?.toString() ?? iotFacilityDesc;
      createWorkCenterId = iot['workCenterId']?.toString() ?? iotWorkCenterId;
      createWorkCenterDesc = (iot['workCenterDescription']?.toString() ?? iotWorkCenterDesc)!;
      createShiftId = iot['shiftId']?.toString() ?? iotShiftId;
      createShiftDesc = iot['shiftDesc']?.toString() ?? iotShiftDesc;

      // If we have at least one run, set date fields
      if (runs.isNotEmpty && runs[0] is Map<String, dynamic>) {
        final f = runs[0] as Map<String, dynamic>;
        final dateStr = f['startDate']?.toString() ?? '';
        if (dateStr.length >= 10) {
          getTodayDateParameter = dateStr.substring(0, 10);
          createApiDateController.text = dateStr;
          createDateController.text = "${dateStr.substring(8, 10)}/${dateStr.substring(5, 7)}/${dateStr.substring(0, 4)}";
        }
      }
      
      notifyListeners();
    } catch (e) {
      // Handle parsing errors
      showMessage(MSG_TYPE.ERROR, "Error parsing IoT data: $e");
    }
  }

  clearConsumption() {
    consumptionquatityController = TextEditingController();
    consumptionproductNameDesc = CommonString.select;
    consumptionproductNameId = "";
    consumptionQoh = "";
    consumptionAtp = "";
    consumptionUom = "";
    reGrindedMaterial = "No";
    hideQuantity = false;
    deleteIconShow = true;
    bomItem = 1;
    consumptionReportingLocal = [];
    notifyListeners();
  }

  // checkBox Condtion
  void selectProdRun(getBom.ProductDetails prodRun) {
    cancelButton.add(prodRun);
    notifyListeners();
  }

  // checkBox Condtion
  void selectScrap(ScrapDetails prodRun) {
    cancelScrap.add(prodRun);
    notifyListeners();
  }

  void deselectProdRun(getBom.ProductDetails prodRun) {
    cancelButton.remove(prodRun);
    notifyListeners();
  }

  void deselectScrap(ScrapDetails prodRun) {
    cancelScrap.remove(prodRun);
    notifyListeners();
  }

  void checkAll(bool? value) {
    cancelButton.clear();
    if (value!) {
      cancelButton.addAll(getBomProductDetailsList);
    }
    notifyListeners();
  }

  void checkAllScrap(bool? val) {
    if (val == true) {
      cancelScrap.clear();
      bool anySelected = false;
      for (var scrap in scrapDetails) {
        final acceptedQtyText = scrap.totalQty.toString().trim();
        final acceptedQty = double.tryParse(acceptedQtyText) ?? 0.0;
        // ✅ Check both acceptedQty and locationId
        if (acceptedQty > 0 &&
            scrap.locationList.isNotEmpty &&
            scrap.locationId != null &&
            scrap.locationId!.isNotEmpty) {
          selectScrap(scrap);
          anySelected = true;
        }
      }
      if (!anySelected) {
        showMessagePopUp(
          MSG_TYPE.ERROR,
          "No items can be selected. Make sure Accepted Qty is more than 0 and Location is selected.",
        );
      }
    } else {
      cancelScrap.clear();
      notifyListeners();
    }
  }

  // Resets the provider state to its initial values and notifies listeners.
  void resetProviderState() {
    consumptionproductNameDesc =
        CommonString.select; // Reset to default description
    consumptionproductNameId = ""; // Clear product ID
    consumptionUom = ""; // Clear unit of measurement
    cancelButton.clear(); // Clear the list of cancelled items
    consumptionquatityController.clear(); // Clear the quantity controller
    reGrindedMaterial = "No"; // Set regrinded material status to "No"
    notifyListeners(); // Notify listeners to update UI or perform other actions
  }

  // Adds a new item to the list of consumption reporting locals and notifies listeners.
  void addToConsumptionReportingLocal(ConsumptionReportingLocal item) {
    consumptionReportingLocal.add(item); // Add the new item to the list
    notifyListeners(); // Notify listeners to update UI or perform other actions
  }

  Map<String, List<StdQtyModel>> bomMap = {};
  Map<String, List<StdQtyModel>> rawMaterialMap = {};

  setproductItemQtyList(String stdQty, String productId, String rawMaterialId) {
    print("setproductItemQtyLists");
    // bomMap.containsValue(productItemQtyList)
    double value = CommonUtils.parseToDouble(stdQty);
    StdQtyModel stdQtyWithIndex =
        StdQtyModel(rawMaterialId: rawMaterialId, stdQty: value);
    if (bomMap.containsKey(productId)) {
      print(bomMap[productId]);
      bomMap[productId]?.add(stdQtyWithIndex);
    } else {
      bomMap.addAll({
        productId: [stdQtyWithIndex]
      });
    }
  }

  setRMScrapQtyList(double stdQty, String productId, String? rawMaterialId) {
    StdQtyModel stdQtyWithIndex = StdQtyModel(
        // since for the saved raw materials, the object is different, so handled
        // based on the params.
        rawMaterialId:
            rawMaterialId ?? (consumptionReportingLocal.length).toString(),
        stdQty: stdQty);
    if (rawMaterialMap.containsKey(productId)) {
      rawMaterialMap[productId]?.add(stdQtyWithIndex);
    } else {
      rawMaterialMap.addAll({
        productId: [stdQtyWithIndex]
      });
    }
  }

  removeScrapQty(String productId) {
    bomMap.forEach((key, value) {
      value.removeWhere(
          (element) => element.rawMaterialId == productId.toString());
    });
    rawMaterialMap.remove(productId);
  }

  double addTotalProductQty(String productId) {
    print(productId.toString() + "addTotalProductQty");
    double totalProductQty =
        bomMap[productId]!.fold(0.0, (sum, item) => sum + item.stdQty);
    print(totalProductQty);
    return totalProductQty;
  }

  double addRMScrapQty(String productId) {
    double totalSrcapQty = 0.0;
    if (rawMaterialMap[productId] != null) {
      // Use fold to sum up stdQty values, ensuring null safety
      totalSrcapQty = rawMaterialMap[productId]!.fold(0.0, (sum, item) {
        double qty = item.stdQty; // Handle null stdQty
        return sum + qty;
      });
    } else {
      totalSrcapQty = 0.0;
    }

    return totalSrcapQty;
  }

  setScrapFactor(int index, double value) {
    consumptionReportingLocal[index].scrapFactor = value.toString();
    notifyListeners();
  }

  setScrapQty(int index, int value, double val) {
    consumptionReportingLocal[index].reportingLocal![value].scrapQty =
        val.toString();
  }

  // Facility Dropdown API function for Create and  Search Production Reporting Screen
  FacilityDropDownResponseData? facilityDropDownResponseData;
  List<FacilityList> facilityList = [];
  Future<void> facilityDropdownApi(context, searchField, editField) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.getFacility,
          mandParams: {},
          addParams: {});
      final facilityDropDownResponseData =
          FacilityDropDownResponseData.fromJson(res);
      facilityList = [];
      facilityList.clear();
      if (facilityDropDownResponseData != null) {
        if (facilityList.isEmpty) {
          for (int i = 0;
              i < facilityDropDownResponseData.facilityList!.length;
              i++) {
            facilityList.add(facilityDropDownResponseData.facilityList![i]);
          }
        }
      }
      if (editField == false) {
        if (facilityList.length == 1) {
          if (searchField == false) {
            createFacilityDesc = facilityList[0].facilityName.toString();
            createFacilityId = facilityList[0].facilityId.toString();
            workcenterDropdownApi(
                context, createFacilityId.toString(), false, false);
          } else {
            searchFacilityDesc = facilityList[0].facilityName.toString();
            searchFacilityId = facilityList[0].facilityId.toString();
            workcenterDropdownApi(
                context, searchFacilityId.toString(), true, false);
          }
        }
      } else {
        workcenterDropdownApi(context, createFacilityId.toString(), true, true);
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Facility Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Workcenter Dropdown API function for Search Production Reporting Screen
  WorkcenterDropdownResponseData? workcenterDropdownResponseData;
  List<WorkCenterList> workCenterList = [];
  Future<void> workcenterDropdownApi(
      context, facilityId, searchField, editField) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.getWorkcenter,
          mandParams: {ApiKeys.facilityId: facilityId.toString()},
          addParams: {});
      final workcenterDropdownResponseData =
          WorkcenterDropdownResponseData.fromJson(res);
      workCenterList = [];
      workCenterList.clear();
      if (workcenterDropdownResponseData != null) {
        if (workCenterList.isEmpty) {
          for (int i = 0;
              i < workcenterDropdownResponseData.workCenterList!.length;
              i++) {
            workCenterList
                .add(workcenterDropdownResponseData.workCenterList![i]);
          }
        }
      }
      if (editField == false) {
        if (workCenterList.length == 1) {
          if (searchField == false) {
            createWorkCenterDesc =
                workCenterList[0].workCenterDescription.toString();
            createWorkCenterId = workCenterList[0].workCenterId.toString();
            machineDropdownApi(
                context, createFacilityId.toString(), createWorkCenterId);
            operatorInspectedByApi(context, createWorkCenterId.toString());
          } else {
            searchWorkCenterDesc =
                workCenterList[0].workCenterDescription.toString();
            searchWorkCenterId = workCenterList[0].workCenterId.toString();
          }
        }
      } else {
        // shiftDropdownApi(context, createWorkCenterId.toString(), true);
        machineDropdownApi(
            context, createFacilityId.toString(), createWorkCenterId);
        operatorInspectedByApi(context, createWorkCenterId.toString());
      }
      notifyListeners();
    } on ApiError catch (e) {
      print(" Workcenter Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Timer Setup for ParseTimeValidation
  TimeOfDay? maxDayTime;
  TimeOfDay? minDayTime;
  TimeOfDay parseTimeOfDay(String timeString) {
    try {
      // Check if the string contains a space and split accordingly
      final timePart =
          timeString.contains(' ') ? timeString.split(' ')[1] : timeString;

      // Split the time string and parse hours and minutes
      final parts = timePart.split(':');

      if (parts.length < 2) {
        throw const FormatException('Invalid time format');
      }
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      // Handle any parsing errors
      return const TimeOfDay(hour: 0, minute: 0);
    }
  }

  // Shift Dropdown API function for Create and  Search Production Reporting Screen
  ShiftDropdownResponseData? shiftDropdownResponseData;
  List<ShiftDetails> shiftList = [];
  Future<void> shiftDropdownApi(context, searchField) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.getShift,
          mandParams: {},
          addParams: {});
      final shiftDropdownResponseData = ShiftDropdownResponseData.fromJson(res);
      shiftList = [];
      shiftList.clear();
      if (shiftDropdownResponseData != null) {
        if (shiftList.isEmpty) {
          for (int i = 0;
              i < shiftDropdownResponseData.shiftDetails!.length;
              i++) {
            shiftList.add(shiftDropdownResponseData.shiftDetails![i]);
          }
        }
      }
      if (shiftList.length == 1) {
        if (searchField == false) {
          createShiftDesc = shiftList[0].description.toString();
          createShiftId = shiftList[0].shiftId.toString();
          createShiftStartTimeUI =
              shiftList[0].startTime.toString().substring(0, 5);
          if (createShiftStartTimeUI != null &&
              createShiftStartTimeUI!.isNotEmpty &&
              createShiftId != "10010") {
            createShiftStartTimeApi =
                "$getTodayDateParameter $createShiftStartTimeUI:00";
            createShiftEndTimeUI =
                shiftList[0].endTime.toString().substring(0, 5);
            if (createShiftEndTimeUI != null &&
                createShiftEndTimeUI!.isNotEmpty) {
              createShiftEndTimeApi =
                  "$getTodayDateParameter $createShiftEndTimeUI:00";
            }
          } else {
            // Declare the boolean variable for night shift condition
            bool nightShiftWithin12am = false;
            // Get the current device time
            final DateTime now = DateTime.now();
            final int currentHour = now.hour;
            // Check if the current time is between 7:00 PM and 11:59 PM
            if (currentHour >= 19 && currentHour <= 23) {
              nightShiftWithin12am = true;
            } else {
              nightShiftWithin12am = false;
            }
            // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
            if (nightShiftWithin12am) {
              createShiftStartTimeApi =
                  "$getTodayDateParameter $createShiftStartTimeUI:00";
              print(
                  "Currently within the night shift range (6 PM to 11:59 PM)");
              createShiftEndTimeUI =
                  shiftList[0].endTime.toString().substring(0, 5);
              if (createShiftEndTimeUI != null &&
                  createShiftEndTimeUI!.isNotEmpty) {
                createShiftEndTimeApi =
                    "$tomorrowDateParameter $createShiftEndTimeUI:00";
              }
            } else {
              createShiftStartTimeApi =
                  "$yesterdayDateParameter $createShiftStartTimeUI:00";
              print("This is Day Shift");
              createShiftEndTimeUI =
                  shiftList[0].endTime.toString().substring(0, 5);
              if (createShiftEndTimeUI != null &&
                  createShiftEndTimeUI!.isNotEmpty) {
                createShiftEndTimeApi =
                    "$getTodayDateParameter $createShiftEndTimeUI:00";
              }
            }
          }
          final startApiTimeString = createShiftStartTimeUI.toString();
          final endApiTimeString = createShiftEndTimeUI.toString();
          minDayTime = parseTimeOfDay(startApiTimeString);
          maxDayTime = parseTimeOfDay(endApiTimeString);
        } else {
          searchShiftDesc = shiftList[0].description.toString();
          searchShiftId = shiftList[0].shiftId.toString();
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print(" Shift Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());

      notifyListeners();
    }
  }

  // Machine Nunber Dropdown API for Create Screen
  MachineNumberDropDownResponse? machineNumberDropDownResponse;
  List<MachineNumberDetails> machineNumberList = [];
  Future<void> machineDropdownApi(context, facilityId, workCenterId) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.getMachineNumber,
          mandParams: {
            ApiKeys.facilityId: facilityId.toString(),
            ApiKeys.workCenterId: workCenterId.toString()
          },
          addParams: {});
      final machineNumberDropDownResponse =
          MachineNumberDropDownResponse.fromJson(res);
      machineNumberList = [];
      machineNumberList.clear();
      if (machineNumberDropDownResponse != null) {
        if (machineNumberList.isEmpty) {
          for (int i = 0;
              i < machineNumberDropDownResponse.machineNumberDetails!.length;
              i++) {
            machineNumberList
                .add(machineNumberDropDownResponse.machineNumberDetails![i]);
          }
          if (machineNumberList.length == 1) {
            createMachineNumberDesc =
                machineNumberList[0].description.toString();
            createMachineNumberId =
                machineNumberList[0].workEffortId.toString();
            productDetailDropdownApi(context, createMachineNumberId.toString());
          }
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Machine Number Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Product Dropdown API for Create Screen
  ProductDropDownResponseData? productDropDownResponseData;
  List<ProductDetails> productDetailsList = [];
  Future<void> productDetailDropdownApi(context, workEffortId) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.getProducts,
          mandParams: {ApiKeys.workEffortId: workEffortId.toString()},
          addParams: {});
      final productDropDownResponseData =
          ProductDropDownResponseData.fromJson(res);
      productDetailsList = [];
      productDetailsList.clear();
      if (productDropDownResponseData != null) {
        if (productDetailsList.isEmpty) {
          for (int i = 0;
              i < productDropDownResponseData.productDetails!.length;
              i++) {
            productDetailsList
                .add(productDropDownResponseData.productDetails![i]);
          }
          if (productDetailsList.length == 1) {
            createProductDesc =
                "${productDetailsList[0].productName.toString()} [${productDetailsList[0].productId.toString()}]";
            createProductId = productDetailsList[0].productId.toString();
            createaccepetedUOM = productDetailsList[0].acceptedUom.toString();
            createrejectedUOM = productDetailsList[0].acceptedUom.toString();
            createUnitWeight = productDetailsList[0].unitWeight.toString();
            grossWt = productDetailsList[0].grossWt.toString();
            netWt = productDetailsList[0].netWt.toString();
            toolListApi(context, productDetailsList[0].productId.toString());
          }
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Product Details Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Tool Dropdown API for Create Screen
  List<tool.ToolList> toolList = [];
  List<tool.ToolList> selectedTools = [];

  void setSelectedTools(List<tool.ToolList> tools) {
    selectedTools = tools;
    notifyListeners();
  }

  Future<void> toolListApi(
    context,
    productId,
  ) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.createToolList,
          mandParams: {
            ApiKeys.productId: productId.toString(),
            ApiKeys.facilityId: createFacilityId.toString()
          },
          addParams: {});
      final toolsResponseData = tool.ToolsResponseData.fromJson(res);
      toolList = [];
      toolList.clear();
      selectedTools = [];
      selectedTools.clear();
      if (toolsResponseData != null) {
        if (toolList.isEmpty) {
          for (int i = 0; i < toolsResponseData.toolList!.length; i++) {
            toolList.add(toolsResponseData.toolList![i]);
          }
          if (toolList.length == 1) {
            selectedTools = toolList;
          }
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Tools Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  //Opertor Inspected By API Create Screen
  List<QaList> qaList = [];
  List<WorkerList> workerList = [];

  Future<void> operatorInspectedByApi(context, workCenterId) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.operatorInspectedBy,
          mandParams: {ApiKeys.workCenterId: workCenterId.toString()},
          addParams: {});
      final operatorInspectedResponseData =
          OperatorInspectedResponseData.fromJson(res);
      qaList = [];
      qaList.clear();
      workerList = [];
      workerList.clear();
      if (operatorInspectedResponseData != null) {
        if (qaList.isEmpty) {
          for (int i = 0;
              i < operatorInspectedResponseData.qaList!.length;
              i++) {
            qaList.add(operatorInspectedResponseData.qaList![i]);
          }
          if (qaList.length == 1) {
            inspectedDesc = qaList[0].partyName.toString();
            inspectedId = qaList[0].partyId.toString();
          }
        }
        if (workerList.isEmpty) {
          for (int i = 0;
              i < operatorInspectedResponseData.workerList!.length;
              i++) {
            workerList.add(operatorInspectedResponseData.workerList![i]);
          }
          if (workerList.length == 1) {
            operatorDesc = workerList[0].partyName.toString();
            operatorId = workerList[0].partyId.toString();
          }
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Opertor Inspected by Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Reason Dropdown API for Create Screen
  reason.ReasonDownTimeDropDownResponse? reasonDownTimeDropDownResponse;
  List<reason.DownTimeList> reasondownTimeList = [];
  Future<void> downTimeReasonDropDownAPI(context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.getDownTimeReason,
          mandParams: {},
          addParams: {});
      final reasonDownTimeDropDownResponse =
          reason.ReasonDownTimeDropDownResponse.fromJson(res);
      reasondownTimeList = [];
      reasondownTimeList.clear();
      if (reasonDownTimeDropDownResponse != null) {
        if (reasondownTimeList.isEmpty) {
          for (int i = 0;
              i < reasonDownTimeDropDownResponse.downTimeList!.length;
              i++) {
            reasondownTimeList
                .add(reasonDownTimeDropDownResponse.downTimeList![i]);
          }
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Reason DownTime Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

// Rejected Reason Dropdown API for Create Screen
  // List<reason.DownTimeList> reasondownTimeList = [];

  // RejectionReasonResponseData {
  List<reason.RejectionLocation> rejectionLocation = [];
  List<reason.RejectionReason> rejectionReason = [];
  Future<void> rejectedLocationDropDownAPI(context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.rejectReasonDropDown,
          mandParams: {ApiKeys.facilityId: createFacilityId.toString()},
          addParams: {});
      final rejectResponseData =
          reason.RejectionReasonResponseData.fromJson(res);
      rejectionLocation = [];
      rejectionLocation.clear();
      rejectionReason = [];
      rejectionReason.clear();
      if (rejectResponseData != null) {
        if (rejectionLocation.isEmpty) {
          for (int i = 0;
              i < rejectResponseData.rejectionLocation!.length;
              i++) {
            rejectionLocation.add(rejectResponseData.rejectionLocation![i]);
          }
        }
        if (rejectionReason.isEmpty) {
          for (int i = 0; i < rejectResponseData.rejectionReason!.length; i++) {
            rejectionReason.add(rejectResponseData.rejectionReason![i]);
          }
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Rejected Reason DownTime Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

// ReWork Reason Dropdown API for Create Screen
// ReWorkReasonResponseData {
  List<reason.ReworkLocation> reworkLocation = [];
  List<reason.ReworkReason> reworkReason = [];
  Future<void> reWorkLocationDropDownAPI(context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.reWorkReasonDropDown,
          mandParams: {ApiKeys.facilityId: createFacilityId.toString()},
          addParams: {});
      final reWorkReasonResponseData =
          reason.ReWorkReasonResponseData.fromJson(res);
      reworkLocation = [];
      reworkLocation.clear();
      reworkReason = [];
      reworkReason.clear();
      if (reWorkReasonResponseData != null) {
        if (reworkLocation.isEmpty) {
          for (int i = 0;
              i < reWorkReasonResponseData.reworkLocation!.length;
              i++) {
            reworkLocation.add(reWorkReasonResponseData.reworkLocation![i]);
          }
        }
        if (reworkReason.isEmpty) {
          for (int i = 0;
              i < reWorkReasonResponseData.reworkReason!.length;
              i++) {
            reworkReason.add(reWorkReasonResponseData.reworkReason![i]);
          }
        }
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("ReWork Reason DownTime Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Create Reporting Save API
  CreateReportingReponseData? createReportingReponseData;
  List<ProductionRunIdList> productionRunIdList = [];
  Map<String, dynamic> toJsonSave(
    List<CreateReportingTable> listSaveQuote,
  ) {
    final data = <String, dynamic>{};
    data['productionRunGroupId'] = productionGroupRunid.toString();
    data['shiftId'] = createShiftId.toString();
    data['facilityId'] = createFacilityId.toString();
    data['workCenterId'] = createWorkCenterId.toString();
    data['productionRun'] = listSaveQuote.map((e) => e.toJson()).toList();
    return data;
  }

  // API FOR SAVE
  Future<void> createReportingApi(
      context, create, edit, paramaterCreate, id) async {
    List<CreateReportingTable> listSaveQuote = [];
    listSaveQuote = [];
    for (int i = 0; i < createReportingLocalTable.length; i++) {
      listSaveQuote.add(CreateReportingTable(
        planQuantity: createReportingLocalTable[i].planQuantity.toString(),
        internalBatchNo:
            createReportingLocalTable[i].internalBatchNo.toString(),
        reworkWeight: "0",
        // 🔹 Map rejectedDataTable → rejectionReasonsList
        rejectionReasonsList: createReportingLocalTable[i]
            .rejectedPopup
            .rejectedDataTable
            .map((rej) => RejectionReason(
                  rejectionReasonId: rej.rejectedReasId,
                  rejectionQuantity: rej.qty,
                  rejectionLocation: rej.rejectLocationId,
                ))
            .toList(),
        // 🔹 Map reworkDataTable → reworkReasonsList
        reworkReasonsList: createReportingLocalTable[i]
            .reworkPopup
            .reworkDataTable
            .map((rew) => ReworkReason(
                  reworkReasonId: rew.reWorkReasId,
                  reworkQuantity: rew.qty,
                  reworkLocation: rew.reWorkLocationId,
                ))
            .toList(),
        toolList: createReportingLocalTable[i]
            .toolList
            .map((rew) => ToolList(
                  toolId: rew.toolId,
                ))
            .toList(),
        reworkQuantity: createReportingLocalTable[i].reworkQty.text.toString(),
        operatorId: createReportingLocalTable[i].operatorId.toString(),
        inspectedBy: createReportingLocalTable[i].inspectedById.toString(),
        acceptedQuantity:
            createReportingLocalTable[i].acceptedQty.text.toString(),
        downTimeComments: createReportingLocalTable[i]
            .downTimeList
            .downTimeComments
            .text
            .toString(),
        downTimeMins: createReportingLocalTable[i]
            .downTimeList
            .downTimeTimeApi
            .text
            .toString(),
        downTimeReason: createReportingLocalTable[i]
            .downTimeList
            .downTimeReasonId
            .toString(),
        downTimeSeqId:
            createReportingLocalTable[i].downTimeList.downTimeSeqId.toString(),
        endDate: createReportingLocalTable[i].endTimeApi.text.toString(),
        productId: createReportingLocalTable[i].productId.toString(),
        acceptedWeight: createReportingLocalTable[i].producedWtKg.toString(),
        rejectedQuantity:
            createReportingLocalTable[i].rejectedQty.text.toString(),
        rejectedWeight:
            createReportingLocalTable[i].rejectedWtKg.text.toString(),
        routingId: createReportingLocalTable[i].machineNumberId.toString(),
        startDate: createReportingLocalTable[i].startTimeApi.text.toString(),
        statusId: "",
        unitWeight: createReportingLocalTable[i].unitWt.text.toString(),
        workEffortId: createReportingLocalTable[i].workEffortId.toString(),
      ));
    }
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.createReporting,
          mandParams: toJsonSave(listSaveQuote),
          addParams: {});
      createReportingReponseData = CreateReportingReponseData.fromJson(res);
      productionRunIdList = [];
      productionRunIdList.clear();
      if (createReportingReponseData != null) {
        productionGroupRunid =
            createReportingReponseData!.productionRunGroupId.toString();
        SharedPrefs.setProductionRunId(
            createReportingReponseData!.productionRunGroupId.toString());
        productionGroupRunid =
            createReportingReponseData!.productionRunGroupId.toString();
        SharedPrefs.setFacilityId(createFacilityId.toString());
        facilityId = createFacilityId.toString();
        if (productionRunIdList.isEmpty) {
          for (int i = 0;
              i < createReportingReponseData!.productionRunIdList!.length;
              i++) {
            productionRunIdList
                .add(createReportingReponseData!.productionRunIdList![i]);
          }
        }
      }
      notifyListeners();
      Navigator.pop(context);
      if (create == true) {
        Navigator.pushNamed(
            context, 'suja/productionreporting/create/consumptionreporting');
      }
      if (edit == true) {
        Navigator.pushNamed(
            context, 'suja/productionreporting/edit/consumptionreporting/$id');
      }
      if (paramaterCreate == true) {
        Navigator.pushNamed(
            context, 'suja/productionreporting/create/consumptionreporting');
      }
    } on ApiError catch (e) {
      print("Create Reporting Api Fail");
      Navigator.pop(context);
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // View and Edit Production Reporting
  EditReportingResponseData? editReportingResponseData;
  List<ProductionReportingList> productionReportingList = [];
  Future<void> editReportingApi(context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.editReporting,
          mandParams: {
            ApiKeys.productionRunGroupId: productionGroupRunid.toString()
          },
          addParams: {});
      final editReportingResponseData = EditReportingResponseData.fromJson(res);
      productionReportingList = [];
      productionReportingList.clear();
      if (editReportingResponseData != null) {
        if (productionReportingList.isEmpty) {
          for (int i = 0;
              i < editReportingResponseData.productionReportingList!.length;
              i++) {
            productionReportingList
                .add(editReportingResponseData.productionReportingList![i]);
          }
        }
      }
      if (completeReporting == true && submitReporting == false) {
        if (editReportingResponseData.statusId == "PROD_GROUP_SUBMITTED" ||
            editReportingResponseData.statusId == "PROD_GROUP_CREATED") {
          if (editReportingResponseData.statusId == "PROD_GROUP_SUBMITTED") {
            deleteIconShow = false;
          } else {
            deleteIconShow = true;
          }
          statusId = "PROD_GROUP_CREATED";
        } else {
          statusId = "";
          deleteIconShow = false;
        }
      } else {
        if (editReportingResponseData.statusId == "PROD_GROUP_SUBMITTED" ||
            editReportingResponseData.statusId == "PROD_GROUP_CREATED") {
          if (editReportingResponseData.statusId == "PROD_GROUP_SUBMITTED") {
            deleteIconShow = false;
          } else {
            deleteIconShow = true;
          }
          statusId = "PROD_GROUP_CREATED";
        } else {
          statusId = "";
          deleteIconShow = false;
        }
      }
      createReportingLocalTable = [];
      createReportingLocalTable.clear();
      for (int i = 0; i < productionReportingList.length; i++) {
        if ((statusId!.isNotEmpty &&
                productionReportingList[i].parentStatusId !=
                    "PRUN_CANCELLED") ||
            (statusId!.isEmpty &&
                productionReportingList[i].parentStatusId ==
                    "PRUN_CANCELLED") ||
            (productionReportingList[i].parentStatusId == "PRUN_COMPLETED")) {
          createReportingLocalTable.add(CreateProductionReportingLocal(
              planQuantity: productionReportingList[i].planQuantity.toString(),
              internalBatchNo:
                  productionReportingList[i].internalBatchNo.toString(),
              inspectedById:
                  productionReportingList[i].inspectedById.toString(),
              operatorId: productionReportingList[i].operatorId.toString(),
              netWt: productionReportingList[i].netWt.toString(),
              grossWt: productionReportingList[i].grossWt.toString(),
              // toolList: (productionReportingList[i].toolList ?? [])
              //     .map((tool) => tool.toolId.toString())
              //     .toList(),
              toolList: (productionReportingList[i].toolList ?? [])
                  .map((rew) => ToolListItem(toolId: rew.toolId))
                  .toList(),
              // List.from(productionReportingList[i].toolList ?? []),
              reworkQty: TextEditingController(
                  text: productionReportingList[i].reWorkQty.toString()),
              rejectedPopup: RejectedPopup(
                machineName: productionReportingList[i].machineNo.toString(),
                product: productionReportingList[i].productName.toString(),
                totalRejectedQty:
                    productionReportingList[i].rejectedQty.toString(),
                rejectedReasonId: "",
                rejectedReasonDesc: "",
                rejectedQty: TextEditingController(),
                rejectedLocationDesc: "",
                rejectedLocationId: "",
                rejectedDataTable:
                    productionReportingList[i].rejReasonList!.map((reason) {
                  return RejectedDataTable(
                    rejectLocationId: reason.rejectionLocation.toString(),
                    rejectedReasDesc: reason.rejectionReasonDesc.toString(),
                    rejectedReasId: reason.rejectionReasonId.toString(),
                    qty: reason.rejectionQuantity.toString(),
                  );
                }).toList(),
              ),
              reworkPopup: ReworkPopup(
                machineName: productionReportingList[i].machineNo.toString(),
                product: productionReportingList[i].productName.toString(),
                totalReworkQty: productionReportingList[i].reWorkQty.toString(),
                reworkReasonDesc: "",
                reworkReasonId: "",
                reworkQty: TextEditingController(),
                reworkLocationDesc: "",
                reworkLocationId: "",
                reworkDataTable:
                    productionReportingList[i].reworkReasonList!.map((reason) {
                  return ReworkDataTable(
                    reWorkLocationId: reason.reworkLocation.toString(),
                    reWorkReasDesc: reason.reworkReasonDesc.toString(),
                    reWorkReasId: reason.reworkReasonId.toString(),
                    qty: reason.reworkQuantity.toString(),
                  );
                }).toList(),
              ),
              workEffortId: productionReportingList[i].workEffortId.toString(),
              checkBox: true,
              machineNumber: productionReportingList[i].machineNo.toString(),
              machineNumberId: productionReportingList[i].machineNo.toString(),
              productIdName:
                  "${productionReportingList[i].productName.toString()} [${productionReportingList[i].productId.toString()}]",
              productId: productionReportingList[i].productId.toString(),
              startTimeUI: TextEditingController(
                  text: productionReportingList[i]
                      .startTime
                      .toString()
                      .substring(11, 16)),
              startTimeApi: TextEditingController(
                  text: productionReportingList[i].startTime.toString()),
              endTimeUI: TextEditingController(
                  text: productionReportingList[i]
                      .endTime
                      .toString()
                      .substring(11, 16)),
              endTimeApi: TextEditingController(
                  text: productionReportingList[i].endTime.toString()),
              unitWt: TextEditingController(
                  text: productionReportingList[i].unitWt.toString()),
              acceptedQty: TextEditingController(
                  text: productionReportingList[i].acceptedQty.toString()),
              uom: productionReportingList[i].uomDesc.toString(),
              rejectedQty: TextEditingController(
                  text: productionReportingList[i].rejectedQty.toString()),
              rejectedUom: productionReportingList[i].uomDesc.toString(),
              producedWtKg: productionReportingList[i].producedWtKg.toString(),
              rejectedWtKg: TextEditingController(
                  text: productionReportingList[i].rejectedWtKg.toString()),
              downTime: TextEditingController(
                  text: convertMinutesToHours(productionReportingList[i].downList![0].downTimeMins.toString())),
              downTimeList: DownTimeList(downTimeTimeUI: TextEditingController(text: convertMinutesToHours(productionReportingList[i].downList![0].downTimeMins.toString())), downTimeSeqId: productionReportingList[i].downList![0].downTimeSeqId.toString(), downTimeTimeApi: TextEditingController(text: productionReportingList[i].downList![0].downTimeMins.toString()), downTimeReasonDesc: productionReportingList[i].downList![0].downTimeDesc.toString(), downTimeReasonId: productionReportingList[i].downList![0].downtimeReasonId.toString(), downTimeComments: TextEditingController(text: productionReportingList[i].downList![0].downTimeComments.toString()))));
        }
      }
      statusIdforConsumption = editReportingResponseData.statusId.toString();
      createDateController.text =
          "${editReportingResponseData.createDate.toString().substring(8, 10)}/${editReportingResponseData.createDate.toString().substring(5, 7)}/${editReportingResponseData.createDate.toString().substring(0, 4)}";
      createApiDateController.text =
          editReportingResponseData.createDate.toString();
      getTodayDateParameter =
          editReportingResponseData.createDate.toString().substring(0, 10);
      createFacilityDesc = editReportingResponseData.facilityDesc.toString();
      createFacilityId = editReportingResponseData.facilityId.toString();
      createWorkCenterDesc =
          editReportingResponseData.workCenterDesc.toString();
      createWorkCenterId = editReportingResponseData.workCenterId.toString();
      createShiftDesc = editReportingResponseData.shiftDesc.toString();
      createShiftId = editReportingResponseData.shiftId.toString();
      createShiftStartTimeUI =
          editReportingResponseData.shiftStartTime.toString().substring(0, 5);
      if (createShiftStartTimeUI != null &&
          createShiftStartTimeUI!.isNotEmpty) {
        createShiftStartTimeApi =
            "${editReportingResponseData.createDate.toString().substring(0, 10)} ${createShiftStartTimeUI.toString()}:00";
      }
      createShiftEndTimeUI =
          editReportingResponseData.shiftEndTime.toString().substring(0, 5);

      if (createShiftEndTimeUI != null && createShiftEndTimeUI!.isNotEmpty) {
        createShiftEndTimeApi =
            "${editReportingResponseData.createDate.toString().substring(0, 10)} ${createShiftEndTimeUI.toString()}:00";
      }
      final startApiTimeString = createShiftStartTimeUI.toString();
      final endApiTimeString = createShiftEndTimeUI.toString();
      minDayTime = parseTimeOfDay(startApiTimeString);
      maxDayTime = parseTimeOfDay(endApiTimeString);
      createMachineNumberDesc = CommonString.select;
      createMachineNumberId = "";
      createProductDesc = CommonString.select;
      createProductId = "";
      createaccepetedController = TextEditingController();
      createPlanController = TextEditingController();
      createdRejectedQtyController = TextEditingController();
      await facilityDropdownApi(context, false, true);
      notifyListeners();
    } on ApiError catch (e) {
      print("Edit Reporting Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  String convertMinutesToHours(String? minutesStr) {
    if (minutesStr == null ||
        minutesStr.isEmpty ||
        int.tryParse(minutesStr) == 0) {
      return 'hh:mm';
    }
    int minutes = int.parse(minutesStr);
    int hours = minutes ~/ 60;
    int mins = minutes % 60;
    return '${hours.toString().padLeft(2, '0')}:${mins.toString().padLeft(2, '0')}';
  }

  // ProductId DropDown  in Consumption Screen
  consum.ProductConsumptionDropdownResponsedata?
      productConsumptionDropdownResponsedata;
  List<consum.ProductDetails> consumptionProductlist = [];
  Future<void> consumptionProductDropDownAPI(context) async {
    showProgress(context);
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.getConsumptionProduct,
          // added Facility for the get Bom Details
          mandParams: {ApiKeys.facilityId: createFacilityId.toString()},
          addParams: {});
      final productConsumptionDropdownResponsedata =
          consum.ProductConsumptionDropdownResponsedata.fromJson(res);
      consumptionProductlist = [];
      consumptionProductlist.clear();
      if (productConsumptionDropdownResponsedata != null) {
        if (consumptionProductlist.isEmpty) {
          for (int i = 0;
              i < productConsumptionDropdownResponsedata.productDetails!.length;
              i++) {
            consumptionProductlist
                .add(productConsumptionDropdownResponsedata.productDetails![i]);
          }
        }
      }
      if (consumptionProductlist.length == 1) {
        consumptionproductNameDesc =
            "${consumptionProductlist[0].productName.toString()} [${consumptionProductlist[0].productId.toString()}]";
        consumptionproductNameId =
            consumptionProductlist[0].productId.toString();
        consumptionQoh = consumptionProductlist[0].qoh.toString();
        consumptionAtp = consumptionProductlist[0].atp.toString();
        consumptionUom = consumptionProductlist[0].uomDesc.toString();
        reGrindedMaterial =
            consumptionProductlist[0].reGrindedMaterial.toString();
        fetchAndProcessBomDetails(consumptionproductNameId.toString());
      }
      closeProgress(context);
      notifyListeners();
    } on ApiError catch (e) {
      print("Product Consumption Dropdown Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Get Bom Details API in Comsumption Screen
  getBom.GetBomDetailsResponseData? getBomDetailsResponseData;
  List<getBom.ProductDetails> getBomProductDetailsList = [];
  List<getBom.ProductDetails> cancelButton = [];
  List<getBom.ProductDetails> lumpsProducts = [];
  Future<void> fetchAndProcessBomDetails(String productId) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getBomAddtionalItem,
        mandParams: {
          ApiKeys.productionRunGroupId: productionGroupRunid.toString(),
          ApiKeys.productId: productId.toString(),
        },
        addParams: {},
      );
      final getBomDetailsResponseData =
          getBom.GetBomDetailsResponseData.fromJson(res);
      getBomProductDetailsList
          .clear(); // Clear the list before adding new items
      if (getBomDetailsResponseData != null &&
          getBomDetailsResponseData.productDetails != null) {
        getBomProductDetailsList
            .addAll(getBomDetailsResponseData.productDetails!);
      }
      notifyListeners(); // Notify listeners to update the UI
    } on ApiError catch (e) {
      print("Get BOM Details Consumption Api Fail: ${e.details}");
      showMessagePopUp(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  Future<void> fetchAndProcessBomDetailsNew(String productId) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getBomItem,
        mandParams: {
          ApiKeys.productionRunGroupId: productionGroupRunid.toString(),
          ApiKeys.productId: "",
          ApiKeys.facilityId: facilityId.toString()
        },
        addParams: {},
      );

      final response = getBom.GetBomDetailsResponseData.fromJson(res);

      consumptionReportingLocal.clear();

      for (final rm in response.rmProducts ?? []) {
        final List<ProductDetailsLocal> reportingLocaltable = [];
        // Process ONLY this RM's productDetails (avoid duplicates)
        final details = rm.productDetails ?? [];
        for (final d in details) {
          setproductItemQtyList(d.stdQty!, d.productId!, d.productIdTo ?? "");
          reportingLocaltable.add(
            ProductDetailsLocal(
              newStdQty: "0",
              fgQuantity: d.quantityToProduce.toString(),
              productIdInvType: "",
              rejectedQty: "",
              scrapQty: "0.0",
              workEffortParentId: d.workEffortParentId.toString(),
              workEffortChildId: d.workEffortChildId.toString(),
              productId: d.productId.toString(),
              machineNumber: d.machineNumber.toString(),
              routingId: d.routingId.toString(),
              productName: d.productName.toString(),
              productIdTo: d.productIdTo.toString(),
              bomQty: d.bomQty.toString(),
              quantityToProduce: d.quantityToProduce.toString(),
              stdQty: d.stdQty.toString(),
              actualQtyAllowed: d.actualQtyAllowed != null &&
                      d.actualQtyAllowed!.text.isNotEmpty
                  ? d.actualQtyAllowed
                  : TextEditingController(text: d.stdQty),
              uom: d.uom.toString(),
              checkBox: d.checkBox,
            ),
          );
        }

        // Push into main list
        consumptionReportingLocal.add(
          ConsumptionReportingLocal(
            lumbs: TextEditingController(text: "0.0"),
            reGrindedMaterial: false,
            newStdQty: "0",
            addedNew: true,
            reportingLocal: reportingLocaltable,
            itemName: CommonString.bomItem,
            productIdName: rm.rmProductName.toString(),
            productId: rm.rmProductId.toString(),
            uom: rm.uomDesc.toString(),
            type: CommonString.bomItem,
            stdQty: rm.stdQty.toString(),
            scrapFactor: "0",
            actualQty: TextEditingController(text: rm.stdQty.toString()),
            qoh: rm.qoh.toString(),
            atp: rm.atp.toString(),
          ),
        );
      }

      // Reset
      consumptionproductNameDesc = CommonString.select;
      consumptionproductNameId = "";
      consumptionUom = "";
      consumptionquatityController = TextEditingController();
      notifyListeners();
    } on ApiError catch (e) {
      print("Get BOM Details Consumption Api Fail: ${e.details}");
      showMessagePopUp(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  // Submit API for Consumption
  Map<String, dynamic> toSubmitJson(
    List<SubmitBomItemLocal> listSaveQuote,
    List<ScrapDetailsLocal> listSaveScrap,
  ) {
    final data = <String, dynamic>{};
    data['productionRunGroupId'] = productionGroupRunid.toString();
    data['facilityId'] = createFacilityId.toString();
    data['totalScrap'] = totalScrapFactorConsum.toString();
    data['consumptionProductList'] =
        listSaveQuote.map((e) => e.toJson()).toList();
    data['scrapProductList'] = listSaveScrap.map((e) => e.toJson()).toList();
    return data;
  }

  Future<void> submitBomItemApi(context) async {
    List<SubmitBomItemLocal> listSaveQuote = [];
    List<FGProductList> fgProductLists = [];
    List<ScrapDetailsLocal> listScrapDetailsLocal = [];
    listSaveQuote = [];
    listScrapDetailsLocal = [];
    for (int i = 0; i < consumptionReportingLocal.length; i++) {
      fgProductLists = [];
      double total = 0.0;
      double scrapFactor = 0.0;
      double actualQty = 0.0;
      String type = "";
      scrapFactor =
          double.tryParse(consumptionReportingLocal[i].scrapFactor ?? '0') ?? 0;
      total = scrapFactor + actualQty;
      total.toStringAsFixed(4);
      type =
          consumptionReportingLocal[i].type.toString() == CommonString.bomItem
              ? "BOM_ITEM"
              : "ADDITIONAL_ITEM";

      for (int j = 0;
          j < consumptionReportingLocal[i].reportingLocal!.length;
          j++) {
        print(consumptionReportingLocal[i].reportingLocal![j].scrapQty!);
        fgProductLists.add(FGProductList(
            fgGrindedStdQty: consumptionReportingLocal[i]
                .reportingLocal![j]
                .newStdQty
                .toString(),
            fgProductId: consumptionReportingLocal[i]
                .reportingLocal![j]
                .productId
                .toString(),
            workEffortChildId: consumptionReportingLocal[i]
                .reportingLocal![j]
                .workEffortChildId
                .toString(),
            workEffortParentId: consumptionReportingLocal[i]
                .reportingLocal![j]
                .workEffortParentId
                .toString(),
            fgScrapFactor:
                // consumptionReportingLocal[i]
                //             .reportingLocal![j]
                //             .singleFgScrapValue !=
                //         null
                //     .reportingLocal![j]
                //     .productId
                //     .toString())
                // consumptionReportingLocal[i].reportingLocal![j].scrapQty !=
                //     "null"
                // ?
                consumptionReportingLocal[i]
                    .reportingLocal![j]
                    .scrapQty!
                    .trimToFourDigit()
            // : "0.0"
            ));
      }
      listSaveQuote.add(SubmitBomItemLocal(
          rmProductId: consumptionReportingLocal[i].productId.toString(),
          type: type.toString(),
          quantity: consumptionReportingLocal[i].actualQty.text.toString(),
          scrapFactor:
              consumptionReportingLocal[i].scrapFactor!.trimToFourDigit(),
          standardQty: consumptionReportingLocal[i].stdQty.toString(),
          lumbs: consumptionReportingLocal[i].lumbs.text.toString(),
          fgProductList: fgProductLists));
    }
    for (int i = 0; i < cancelScrap.length; i++) {
      listScrapDetailsLocal.add(ScrapDetailsLocal(
          locationSeqId: cancelScrap[i].locationId.toString(),
          productId: cancelScrap[i].scrapProductId.toString(),
          quantity: cancelScrap[i].totalScrapQty.toString(),
          workEffortId: cancelScrap[i].workEffortId.toString()));
    }
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.submitBomItem,
          mandParams: toSubmitJson(listSaveQuote, listScrapDetailsLocal),
          addParams: {});
      Navigator.pop(context);
      getSummaryApi(context);
      notifyListeners();
    } on ApiError catch (e) {
      Navigator.pop(context);
      print("Submit Bom Item Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Get Summary Details API
  ViewSummaryListResponseData? viewSummaryListResponseData;
  SummaryList? summaryList;
  getSummaryApi(context) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.viewSummary,
        mandParams: {
          ApiKeys.productionRunGroupId: productionGroupRunid.toString(),
        },
        addParams: {},
      );
      final viewSummaryListResponseData =
          ViewSummaryListResponseData.fromJson(res);
      if (viewSummaryListResponseData != null &&
          viewSummaryListResponseData.summaryList != null) {
        summaryList = viewSummaryListResponseData.summaryList;
        reasonSummaryController.text =
            summaryList!.remarks != null ? summaryList!.remarks.toString() : "";
        summaryPopUp(context, summaryList);
      }
      notifyListeners(); // Notify listeners to update the UI
    } on ApiError catch (e) {
      print("Get Summary Consumption Api Fail: ${e.details}");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  // final Submit API
  finalCompleteApi(context) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.finalComplete,
        mandParams: {
          ApiKeys.productionRunGroupId: productionGroupRunid.toString(),
          ApiKeys.remarks: reasonSummaryController.text.toString()
        },
        addParams: {},
      );

      Navigator.pushNamed(context, "/suja/productionreporting/search");
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (BuildContext context) =>
                  const ProductionReportingRoot()));
      allClearField();
      showMessage(MSG_TYPE.SUCCESS, "Submitted Suceesfully");
      notifyListeners(); // Notify listeners to update the UI
    } on ApiError catch (e) {
      print("Final Complete Consumption Api Fail: ${e.details}");
      showMessagePopUp(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  //Cancel API Consumption
  cancelApi(context) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.cancelConsumption,
        mandParams: {
          ApiKeys.productionRunGroupId: productionGroupRunid.toString()
        },
        addParams: {},
      );

      Navigator.pushNamed(context, "/suja/productionreporting/search");
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (BuildContext context) =>
                  const ProductionReportingRoot()));
      allClearField();
      showMessage(MSG_TYPE.SUCCESS, "Cancelled Suceesfully");
      notifyListeners(); // Notify listeners to update the UI
    } on ApiError catch (e) {
      Navigator.pop(context);
      print("Final Complete Consumption Api Fail: ${e.details}");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
    }
  }

//Remove API for Consumption

  Map<String, dynamic> toRemoveJson(
    String productId,
    List<FGRemoveList> listSaveQuote,
  ) {
    final data = <String, dynamic>{};
    data['rmProductId'] = productId;
    data['fgProductList'] = listSaveQuote.map((e) => e.toJson()).toList();
    return data;
  }

// Remove FG ProductId in Consumption Table
  removeConsumptionAPI(context, productId, index) async {
    List<FGRemoveList> fgRemoveList = [];
    for (int i = 0; i < consumptionReportingLocal.length; i++) {
      if (consumptionReportingLocal[i].productId == productId) {
        for (int j = 0;
            j < consumptionReportingLocal[i].reportingLocal!.length;
            j++) {
          fgRemoveList.add(FGRemoveList(
            fgProductId: consumptionReportingLocal[i]
                .reportingLocal![j]
                .productId
                .toString(),
            workEffortChildId: consumptionReportingLocal[i]
                .reportingLocal![j]
                .workEffortChildId
                .toString(),
            workEffortParentId: consumptionReportingLocal[i]
                .reportingLocal![j]
                .workEffortParentId
                .toString(),
          ));
        }
      }
    }
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.removeConsumerAPI,
          mandParams: toRemoveJson(productId, fgRemoveList),
          addParams: {});
      if (consumptionReportingLocal[index].reGrindedMaterial == true) {
        for (int j = 0; j < consumptionReportingLocal.length; j++) {
          for (int s = 0;
              s < consumptionReportingLocal[j].reportingLocal!.length;
              s++) {
            consumptionReportingLocal[j].reportingLocal![s].newStdQty = "0";
          }
        }
      }
      consumptionReportingLocal.removeAt(index);
      Navigator.pop(context);
      notifyListeners();
    } on ApiError catch (e) {
      Navigator.pop(context);
      print("Remove Consumption  Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  // Submit API for Consumption
  Map<String, dynamic> toCompleteJson(
    List<CompleteBomItemLocal> listSaveQuote,
    List<ScrapDetailsLocal> listSaveScrap,
  ) {
    final data = <String, dynamic>{};
    data['docType'] = "P";
    data['fromAction'] = "PR_S_L";
    data['productionRunGroupId'] = productionGroupRunid.toString();
    data['facilityId'] = createFacilityId.toString();
    data['consumptionProductList'] =
        listSaveQuote.map((e) => e.toJson()).toList();
    data['scrapDetails'] = listSaveScrap.map((e) => e.toJson()).toList();
    return data;
  }

  // Complete API for Consumption Reporting Changes
  completeAPI(context) async {
    showProgress(context);
    List<CompleteBomItemLocal> listCompleteQuote = [];
    List<FGCompleteProductList> fgCompleteProductLists = [];
    List<ScrapDetailsLocal> listScrapDetailsLocal = [];
    listCompleteQuote = [];
    listScrapDetailsLocal = [];
    for (int i = 0; i < consumptionReportingLocal.length; i++) {
      fgCompleteProductLists = [];
      for (int j = 0;
          j < consumptionReportingLocal[i].reportingLocal!.length;
          j++) {
        fgCompleteProductLists.add(FGCompleteProductList(
          fgGrindedStdQty:
              consumptionReportingLocal[i].reportingLocal![j].stdQty.toString(),
          productIdInvType: consumptionReportingLocal[i]
              .reportingLocal![j]
              .productIdInvType
              .toString(),
          fgScrapFactor:
              consumptionReportingLocal[i].reportingLocal![j].scrapQty != "null"
                  ? consumptionReportingLocal[i]
                      .reportingLocal![j]
                      .scrapQty
                      .toString()
                  : "0.0",
          fgRejectedQty: consumptionReportingLocal[i]
              .reportingLocal![j]
              .rejectedQty
              .toString(),
          fgQuantity: consumptionReportingLocal[i]
              .reportingLocal![j]
              .fgQuantity
              .toString(),
          fgProductId: consumptionReportingLocal[i]
              .reportingLocal![j]
              .productId
              .toString(),
          workEffortChildId: consumptionReportingLocal[i]
              .reportingLocal![j]
              .workEffortChildId
              .toString(),
          workEffortParentId: consumptionReportingLocal[i]
              .reportingLocal![j]
              .workEffortParentId
              .toString(),
        ));
      }
      listCompleteQuote.add(CompleteBomItemLocal(
          lumps: consumptionReportingLocal[i].lumbs.text.toString(),
          rmProductId: consumptionReportingLocal[i].productId.toString(),
          type: consumptionReportingLocal[i].type.toString() ==
                  CommonString.bomItem
              ? "BOM_ITEM"
              : "ADDITIONAL_ITEM",
          quantity: consumptionReportingLocal[i].actualQty.text.toString(),
          scrapFactor: consumptionReportingLocal[i].scrapFactor.toString(),
          standardQty: consumptionReportingLocal[i].stdQty.toString(),
          fgProductList: fgCompleteProductLists));
    }
    for (int i = 0; i < cancelScrap.length; i++) {
      listScrapDetailsLocal.add(ScrapDetailsLocal(
          locationSeqId: cancelScrap[i].locationId.toString(),
          productId: cancelScrap[i].scrapProductId.toString(),
          quantity: cancelScrap[i].totalScrapQty.toString(),
          workEffortId: cancelScrap[i].workEffortId.toString()));
    }
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.completeConsumption,
          mandParams: toCompleteJson(listCompleteQuote, listScrapDetailsLocal),
          addParams: {});
      closeProgress(context);
      Navigator.pop(context);
      getSummaryApi(context);
      notifyListeners();
    } on ApiError catch (e) {
      closeProgress(context);
      Navigator.pop(context);
      print("Complete Consumption Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

// View Consumption Reporting
  edit.EditConsumptionReportingResponseData?
      editConsumptionReportingResponseData;
  List<edit.ConsumptionProductList> productDetails = [];
  List<ProductDetailsLocal> reportingLocals = [];
  List<edit.ScrapProductList> scrapDetailsGet = [];

  getProductIonConsumptionAPI(context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.viewConsumptionReporting,
          mandParams: {
            ApiKeys.productionRunGroupId: productionGroupRunid.toString()
          },
          addParams: {});
      final editConsumptionReportingResponseData =
          edit.EditConsumptionReportingResponseData.fromJson(res);
      productDetails = [];
      productDetails.clear();
      scrapDetailsGet = [];
      scrapDetailsGet.clear();
      if (editConsumptionReportingResponseData != null) {
        productionGroupRunid = editConsumptionReportingResponseData
            .productionRunGroupId
            .toString();
        bool? reGrinded = editConsumptionReportingResponseData.isReGrinded;
        productDetails.clear(); // Clear the list to avoid duplicates
        consumptionReportingLocal.clear(); // Clear the list to avoid duplicates
        bomMap.clear();
        rawMaterialMap.clear();
        for (int i = 0;
            i <
                editConsumptionReportingResponseData
                    .consumptionProductList!.length;
            i++) {
          ConsumptionProductList product =
              editConsumptionReportingResponseData.consumptionProductList![i];
          productDetails.add(product);
          if (product.reGrindedMaterial == false) {
            for (int j = 0; j < product.fgProductList!.length; j++) {
              FgProductList item = product.fgProductList![j];
              if (product.uomDesc == "Gram") {
                setproductItemQtyList(item.stdQty.toString(),
                    item.productId.toString(), product.rmProductId.toString());
              }
            }
          }
        }
        // Process each product detail
        for (var product in productDetails) {
          List<ProductDetailsLocal> reportingLocals =
              []; // Initialize a new list for each product
          // Process each FG product within the product detail
          for (var fgProduct in product.fgProductList!) {
            String? fgQty;
            // if its is Regrinded Value is there please send the value to the actuallyQty and stdQTy field
            if (reGrinded == true) {
              fgQty = fgProduct.fgReGrindedStandardQuantity.toString();
            } else {
              fgQty = fgProduct.stdQty.toString();
            }
            reportingLocals.add(ProductDetailsLocal(
              newStdQty: fgProduct.newStdQty != null
                  ? fgProduct.newStdQty.toString()
                  : "0",
              fgQuantity: fgProduct.fgQuantity.toString(),
              productIdInvType: fgProduct.inventoryItemTypeId.toString(),
              rejectedQty: fgProduct.fgRejectedQty.toString(),
              workEffortParentId: fgProduct.workEffortParentId.toString(),
              workEffortChildId: fgProduct.workEffortChildId.toString(),
              productId: fgProduct.productId.toString(),
              machineNumber: fgProduct.machineNumber.toString(),
              routingId: fgProduct.routingId.toString(),
              productName: fgProduct.productName.toString(),
              productIdTo: fgProduct.productIdTo.toString(),
              bomQty: fgProduct.bomQty.toString(),
              quantityToProduce: fgProduct.quantityToProduce.toString(),
              stdQty: fgQty.toString(),
              actualQtyAllowed: TextEditingController(
                  text: fgProduct.fgAcutalQuantity.toString()),
              uom: fgProduct.uom.toString(),
              checkBox: true,
              scrapQty: fgProduct.fgScrapFactor.toString(),
            ));
            // _setBomAndRawMaterialMap();
            // for(var rawMAterial in fgProduct.r ){
            // setproductItemQtyList(
            //     fgProduct.stdQty.toString(),
            //     fgProduct.productId.toString(),
            //     fgProduct.productIdTo.toString());
            // setRMScrapQtyList(stdQty, productId)
            // }
          }
          String valueName =
              (double.tryParse(product.stdQty.toString()) ?? 0.0) != 0.0
                  ? CommonString.bomItem
                  : CommonString.additionalItem;
          String? newStdQty;
          bool? hasActualQtyChanged;
          if (reGrinded == true) {
            newStdQty = product.reGrindedStandardQuantity.toString();
          } else {
            newStdQty = "0.0";
          }
          if (reGrinded == true) {
            if (product.quantity ==
                product.reGrindedStandardQuantity.toString()) {
              hasActualQtyChanged = false;
            } else {
              hasActualQtyChanged = true;
            }
          } else {
            if (product.quantity == product.stdQty.toString()) {
              hasActualQtyChanged = false;
            } else {
              hasActualQtyChanged = true;
            }
          }
          print(product.quantity);
          print("Lumps");
          // Add to consumptionReportingLocal
          consumptionReportingLocal.add(ConsumptionReportingLocal(
            lumbs: TextEditingController(text: product.lumps.toString()),
            // Morning Check this bro
            reGrindedMaterial: product.reGrindedMaterial!,
            newStdQty: newStdQty.toString(),
            addedNew: false,
            itemName:
                valueName, // Assuming `valueName` is for BOM or additional item
            productIdName:
                "${product.rmProductName.toString()} [${product.rmProductId.toString()}]",
            productId: product.rmProductId.toString(),
            uom: product.uomDesc.toString(),
            type: valueName,
            stdQty: product.reGrindedStandardQuantity == "0"
                ? product.stdQty.toString()
                : product.reGrindedStandardQuantity.toString(),
            scrapFactor: product.scrapFactor.toString(),
            actualQty: TextEditingController(text: product.quantity.toString()),
            qoh: product.qoh.toString(),
            atp: product.qoh.toString(),
            hasManualInput: hasActualQtyChanged,
            reportingLocal: reportingLocals,
          ));
        }
        if (editConsumptionReportingResponseData.scrapProductList != null &&
            editConsumptionReportingResponseData.scrapProductList!.isNotEmpty) {
          for (var scrapProduct
              in editConsumptionReportingResponseData.scrapProductList!) {
            final grossWt = double.tryParse(scrapProduct.grossWt ?? "0") ?? 0.0;
            final netWt = double.tryParse(scrapProduct.netWt ?? "0") ?? 0.0;
            final acceptedQty =
                double.tryParse(scrapProduct.totalQty?.toString() ?? "0") ??
                    0.0;
            // ✅ Formula: (GrossWt – NetWt) × AcceptedQty
            final totalScrapQty = (grossWt - netWt) * acceptedQty;
            cancelScrap.add(
              ScrapDetails(
                  locationList: scrapProduct.locationList
                      .map((v) => LocationList.fromJson(v.toJson()))
                      .toList(),
                  workEffortId: scrapProduct.workEffortId ?? "",
                  machineId: scrapProduct.machineId ?? "",
                  machineName: scrapProduct.machineName ?? "",
                  productId: scrapProduct.productId ?? "",
                  scrapProductId: scrapProduct.scrapProductId ?? "",
                  scrapProductName: scrapProduct.scrapProductName ?? "",
                  uomDesc: scrapProduct.uomDesc ?? "",
                  uomId: scrapProduct.uomId ?? "",
                  netWt: scrapProduct.netWt ?? "",
                  grossWt: scrapProduct.grossWt ?? "",
                  unitCost: scrapProduct.unitCost ?? "",
                  acceptedQty: scrapProduct.acceptedQty?.toString(),
                  reworkQty: scrapProduct.reworkQty?.toString(),
                  totalQty: scrapProduct.totalQty?.toString(),
                  totalScrapQty: totalScrapQty.toStringAsFixed(2),
                  locationDesc: scrapProduct.locationDesc?.toString(),
                  locationId: scrapProduct.locationSeqId?.toString(),
                  checkBox: true),
            );
          }
        } else {
          cancelScrap.clear();
        }

        print("Lump2");
        // Add the list
        SharedPrefs.setProductionRunId(editConsumptionReportingResponseData
            .productionRunGroupId
            .toString());
        productionGroupRunid = editConsumptionReportingResponseData
            .productionRunGroupId
            .toString();
        SharedPrefs.setFacilityId(createFacilityId.toString());
        facilityId = createFacilityId.toString();
      }
      notifyListeners();
    } on ApiError catch (e) {
      print("Edit Reporting Api Fail");
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  //Cancel API Consumption
  downLoadApi(context) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.downLoadProductionRunPdf,
        mandParams: {
          ApiKeys.productionRunGroupId: productionGroupRunid.toString(),
          "docTypeId": "PROD_RUN_GROUP",
          "documentName": "Production Run Group"
        },
        addParams: {},
      );

      String enCodeData = res['encodedData'];
      downloadContent(enCodeData);
      Navigator.pushNamed(context, "/suja/productionreporting/search");
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (BuildContext context) =>
                  const ProductionReportingRoot()));
      allClearField();
      showMessage(MSG_TYPE.SUCCESS, " Submitted Suceesfully");
      notifyListeners(); // Notify listeners to update the UI
    } on ApiError catch (e) {
      Navigator.pop(context);
      print("Final Complete Consumption Api Fail: ${e.details}");
      showMessagePopUp(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  downloadContent(String fileData) async {
    if (kIsWeb) {
      final _ = HTML.AnchorElement(
          href: "data:application/pdf;charset=utf-16le;base64,$fileData")
        ..setAttribute("download", "daily_production")
        ..click();
    } else {
      var docPath = await getApplicationDocumentsDirectory();
      final decodedBytes = base64Decode(fileData);
      var file = File(docPath.path + '/' + 'daily_production');
      file.writeAsBytesSync(decodedBytes);
      // Uint8List bytes = base64.decode(fileData);
      // File file = File(fileName);
      // await file.writeAsBytes(bytes);
      return file.path;
    }
  }
}
