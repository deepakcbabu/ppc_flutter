import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/common_config/enum.dart';
import '/common_constants/api_keys.dart';
import '/common_constants/endpoints.dart';
import '/common_constants/txn_ids.dart';
import '/common_model/ApiError.dart';
import '/common_network/api_service.dart';
import '/view/soPlanning/response_model/so_order_list_model.dart';
import '/view/soPlanning/response_model/so_order_product_list_model.dart';
import '/view/productionReporting/response_model/facility_dropdown_model.dart';
import '/view/soPlanning/response_model/organization_dropdown_model.dart';
import '/common_constants/commonstring.dart';

class SoPlanningProvider extends ChangeNotifier {
  static const String salesOrderTxn = "SALES_ORDER";
  static const String salesForecastTxn = "SALES_FORECAST";
  static const String shipmentPlanTxn = "SHIPMENT_PLAN";

  final TextEditingController orderIdController = TextEditingController();
  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController priorityController = TextEditingController();
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();
  final TextEditingController fromDateApiController = TextEditingController();
  final TextEditingController toDateApiController = TextEditingController();

  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  bool showMsgInMain = false;

  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  String? msgText;

  int viewIndex = 0;
  final int rowsPerPage = 20;

  List<SoOrderListItem> orderList = [];
  final Set<String> selectedOrderIds = {};
  List<OrganizationList> organizationList = [];
  String? searchOrganizationDesc = CommonString.select;
  String? searchOrganizationId = "";
  List<FacilityList> facilityList = [];
  String? searchFacilityDesc = CommonString.select;
  String? searchFacilityId = "";

  bool transactionAllSelected = true;
  bool salesOrderSelected = true;
  bool salesForecastSelected = true;
  bool shipmentPlanSelected = true;

  List<String> get consideredTransactions {
    final List<String> selected = [];
    if (salesOrderSelected) {
      selected.add(salesOrderTxn);
    }
    if (salesForecastSelected) {
      selected.add(salesForecastTxn);
    }
    if (shipmentPlanSelected) {
      selected.add(shipmentPlanTxn);
    }
    return selected;
  }

  void toggleAllTransactions(bool selected) {
    transactionAllSelected = selected;
    salesOrderSelected = selected;
    salesForecastSelected = selected;
    shipmentPlanSelected = selected;
    notifyListeners();
  }

  void toggleTransaction(String transactionId, bool selected) {
    if (transactionId == salesOrderTxn) {
      salesOrderSelected = selected;
    } else if (transactionId == salesForecastTxn) {
      salesForecastSelected = selected;
    } else if (transactionId == shipmentPlanTxn) {
      shipmentPlanSelected = selected;
    }

    transactionAllSelected =
        salesOrderSelected && salesForecastSelected && shipmentPlanSelected;
    notifyListeners();
  }

  Future<void> organizationDropdownApi(context, searchField, editField) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getOrganization,
        mandParams: {},
        addParams: {},
      );
      final response = OrganizationDropDownResponseData.fromJson(_toMap(res));
      organizationList = [];
      organizationList.clear();
      if (response.organizationList != null) {
        for (int i = 0; i < response.organizationList!.length; i++) {
          organizationList.add(response.organizationList![i]);
        }
      }
      if (editField == false && organizationList.length == 1) {
        searchOrganizationDesc =
            organizationList[0].organizationName.toString();
        searchOrganizationId = organizationList[0].organizationId.toString();
      }
      notifyListeners();
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  Future<void> facilityDropdownApi(context, searchField, editField) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getFacility,
        mandParams: {},
        addParams: {},
      );
      final facilityDropDownResponseData =
          FacilityDropDownResponseData.fromJson(_toMap(res));
      facilityList = [];
      facilityList.clear();
      if (facilityDropDownResponseData.facilityList != null) {
        for (int i = 0;
            i < facilityDropDownResponseData.facilityList!.length;
            i++) {
          facilityList.add(facilityDropDownResponseData.facilityList![i]);
        }
      }
      if (editField == false && facilityList.length == 1) {
        searchFacilityDesc = facilityList[0].facilityName.toString();
        searchFacilityId = facilityList[0].facilityId.toString();
      }
      notifyListeners();
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  Future<void> showMessage(MSG_TYPE type, String message) async {
    showMsgInMain = true;
    msgType = type;
    msgText = message;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 5));
    if (!showMsgInMain) return;
    showMsgInMain = false;
    notifyListeners();
  }

  void removeMessage() {
    showMsgInMain = false;
    notifyListeners();
  }

  void setFromDate(DateTime date) {
    fromDateController.text = DateFormat("dd/MM/yyyy").format(date);
    fromDateApiController.text = DateFormat("yyyy-MM-dd").format(date);
    notifyListeners();
  }

  void setToDate(DateTime date) {
    toDateController.text = DateFormat("dd/MM/yyyy").format(date);
    toDateApiController.text = DateFormat("yyyy-MM-dd").format(date);
    notifyListeners();
  }

  void clearFromDate() {
    fromDateController.clear();
    fromDateApiController.clear();
    notifyListeners();
  }

  void clearToDate() {
    toDateController.clear();
    toDateApiController.clear();
    notifyListeners();
  }

  void clearSelection() {
    selectedOrderIds.clear();
    notifyListeners();
  }

  void toggleOrderSelection(String orderId, bool selected) {
    if (selected) {
      selectedOrderIds.add(orderId);
    } else {
      selectedOrderIds.remove(orderId);
    }
    notifyListeners();
  }

  void updateSearchFacility(String? facilityDesc) {
    if (facilityDesc != null && facilityDesc != CommonString.select) {
      for (int i = 0; i < facilityList.length; i++) {
        if (facilityDesc == facilityList[i].facilityName) {
          searchFacilityDesc = facilityList[i].facilityName;
          searchFacilityId = facilityList[i].facilityId;
          notifyListeners();
          return;
        }
      }
    }
    searchFacilityDesc = CommonString.select;
    searchFacilityId = "";
    notifyListeners();
  }

  void updateSearchOrganization(String? organizationDesc) {
    if (organizationDesc != null && organizationDesc != CommonString.select) {
      for (int i = 0; i < organizationList.length; i++) {
        if (organizationDesc == organizationList[i].organizationName) {
          searchOrganizationDesc = organizationList[i].organizationName;
          searchOrganizationId = organizationList[i].organizationId;
          notifyListeners();
          return;
        }
      }
    }
    searchOrganizationDesc = CommonString.select;
    searchOrganizationId = "";
    notifyListeners();
  }

  Map<String, dynamic> _searchParams() {
    return {
      "organizationPartyId" : searchOrganizationId ?? "",
      "orderId": orderIdController.text.trim(),
      "customerName": customerNameController.text.trim(),
      "fromDate": fromDateApiController.text.trim(),
      "thruDate": toDateApiController.text.trim(),
      "priority": priorityController.text.trim(),
      "facilityId": searchFacilityId ?? "",
      "cosideredTransactions": consideredTransactions,
      "viewIndex": viewIndex.toString(),
    };
  }

  Future<void> searchOrders() async {
    isLoading = true;
    isLoadingMore = false;
    hasMore = true;
    viewIndex = 0;
    orderList = [];
    selectedOrderIds.clear();
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.GET_ORDER_LIST_PART_SCHEDULE,
        mandParams: _searchParams(),
        addParams: {},
      );

      final response = SoOrderListResponse.fromJson(_toMap(res));
      final rows = response.orderList ?? [];
      orderList = rows;
      hasMore = rows.length == rowsPerPage;
      if (hasMore) {
        viewIndex += 1;
      }
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (_) {
      await showMessage(MSG_TYPE.ERROR, "Failed to fetch order list");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreOrders() async {
    if (isLoading || isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.GET_ORDER_LIST_PART_SCHEDULE,
        mandParams: _searchParams(),
        addParams: {},
      );

      final response = SoOrderListResponse.fromJson(_toMap(res));
      final rows = response.orderList ?? [];
      if (rows.isEmpty) {
        hasMore = false;
      } else {
        orderList.addAll(rows);
        hasMore = rows.length == rowsPerPage;
        if (hasMore) {
          viewIndex += 1;
        }
      }
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (_) {
      await showMessage(MSG_TYPE.ERROR, "Failed to load more orders");
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<List<OrderProductModel>> getOrderProducts(List<String> ids) async {
    if (ids.isEmpty) return [];
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.GET_ORDER_PRODUCT_LIST_PART_SCHEDULE,
        mandParams: {
          "orderIdList": ids,
        },
        addParams: {},
      );

      final response = SoOrderProductListResponse.fromJson(_toMap(res));
      return response.orderProductList ?? [];
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
      return [];
    } catch (_) {
      await showMessage(MSG_TYPE.ERROR, "Failed to fetch order products");
      return [];
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createPartSchedule(
      List<ProductScheduleModel> selectedProducts) async {
    final schedulePayload = selectedProducts
        .where((e) => e.isSelected)
        .map((e) => {
              "quantity": e.payloadQuantity,
              "partCode": e.partCode,
            })
        .toList();

    if (schedulePayload.isEmpty) {
      await showMessage(MSG_TYPE.ERROR, "Please select at least one product");
      return;
    }

    isLoading = true;
    notifyListeners();
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.CREATE_PART_SCHEDULE,
        mandParams: {
          "scheduleList": schedulePayload,
        },
        addParams: {},
      );

      final map = _toMap(res);
      final message = _extractMessage(map);
      if (_isSuccess(map)) {
        await showMessage(MSG_TYPE.SUCCESS, message);
      } else {
        await showMessage(MSG_TYPE.ERROR, message);
      }
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (_) {
      await showMessage(MSG_TYPE.ERROR, "Failed to create part schedule");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _toMap(dynamic res) {
    if (res is Map<String, dynamic>) return res;
    if (res is Map) return Map<String, dynamic>.from(res);
    return {};
  }

  String _extractMessage(Map<String, dynamic> res) {
    final dynamic apiResponse = res["ApiResponse"];
    final dynamic apiData =
        apiResponse is Map ? apiResponse["ApiResponseData"] : null;
    final dynamic apiContext =
        apiResponse is Map ? apiResponse["ApiResponseContext"] : null;

    final String? directSuccess = res["successMessage"]?.toString();
    final String? directMessage = res["responseMessage"]?.toString();
    final String? nestedSuccess =
        apiData is Map ? apiData["successMessage"]?.toString() : null;
    final String? nestedMessage =
        apiData is Map ? apiData["responseMessage"]?.toString() : null;
    final String? contextStatus =
        apiContext is Map ? apiContext["status"]?.toString() : null;

    for (final msg in [
      directSuccess,
      nestedSuccess,
      directMessage,
      nestedMessage,
      contextStatus == "success" ? "Success" : null,
    ]) {
      if (msg != null && msg.trim().isNotEmpty) {
        return msg.trim();
      }
    }
    return "Unexpected error occurred";
  }

  bool _isSuccess(Map<String, dynamic> res) {
    final dynamic apiResponse = res["ApiResponse"];
    final dynamic apiContext =
        apiResponse is Map ? apiResponse["ApiResponseContext"] : null;
    final String? contextStatus =
        apiContext is Map ? apiContext["status"]?.toString() : null;
    final responseMessage = res["responseMessage"]?.toString().toLowerCase();
    return contextStatus == "success" ||
        responseMessage == "success" ||
        _extractMessage(res).toLowerCase().contains("success");
  }

  @override
  void dispose() {
    orderIdController.dispose();
    customerNameController.dispose();
    priorityController.dispose();
    fromDateController.dispose();
    toDateController.dispose();
    fromDateApiController.dispose();
    toDateApiController.dispose();
    super.dispose();
  }
}
