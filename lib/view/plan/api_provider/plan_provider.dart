import 'package:flutter/material.dart';
import '/common_network/api_service.dart';
import '../../../common_config/enum.dart';
import '../../../common_constants/endpoints.dart';
import '../../../common_constants/txn_ids.dart';
import '../../../common_model/ApiError.dart';
import '../../machineMapping/response_model/machine_mapping_init_response.dart';
import '../response_model/plan_response_model.dart';
import 'package:intl/intl.dart';

class PlanProvider extends ChangeNotifier {
  List<PlanList> planList = [];
  List<PartCodeItem> partCodeList = [];

  bool isLoading = false;
  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  String? msgText;

  void _setMessage(MSG_TYPE type, String message) {
    msgType = type;
    msgText = message;
    notifyListeners();
  }

  String _extractMessage(Map res) {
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

    for (final message in [
      directSuccess,
      nestedSuccess,
      directMessage,
      nestedMessage,
      contextStatus == "success" ? "Success" : null,
    ]) {
      if (message != null && message.trim().isNotEmpty) {
        return message.trim();
      }
    }

    return "Unexpected error occurred";
  }

  bool _isSuccess(Map res) {
    final dynamic apiResponse = res["ApiResponse"];
    final dynamic apiContext =
        apiResponse is Map ? apiResponse["ApiResponseContext"] : null;
    final String? contextStatus =
        apiContext is Map ? apiContext["status"]?.toString() : null;
    final String message = _extractMessage(res).toLowerCase();

    return contextStatus == "success" ||
        res["responseMessage"] == "success" ||
        message.contains("success");
  }

  String getPartDescription(String? partCode) {
    if (partCode == null || partCode.isEmpty) return "";
    for (final p in partCodeList) {
      if (p.productId == partCode) {
        return p.internalName ?? "";
      }
    }
    return "";
  }

  Future<void> getPlanList() async {
    isLoading = true;
    planList = [];
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getPartPlanList,
        mandParams: {
          "partCode": "",
          "planDate": "",
        },
        addParams: {},
      );

      final response = PlanResponse.fromJson(res);
      planList = response.planList ?? [];
    } on ApiError catch (e) {
      _setMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (e) {
      _setMessage(MSG_TYPE.ERROR, "Failed to load plan list");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getPartCodeInit() async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getMachineMappingInit,
        mandParams: {},
        addParams: {},
      );

      if (res.isNotEmpty) {
        final response = MachineMappingInitResponse.fromJson(res);
        partCodeList = response.partCodeList ?? [];
      }
    } on ApiError catch (e) {
      _setMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (e) {
      _setMessage(MSG_TYPE.ERROR, "Failed to load part code list");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> createPlan({
    required String partCode,
    required String planDate,
    int? schQty,
    int? rejQty,
    int? planQty,
    int? priority,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.createPartPlan,
        mandParams: {
          "partCode": partCode,
          "planDate": planDate,
          if (schQty != null) "schQty": schQty,
          if (rejQty != null) "rejQty": rejQty,
          if (planQty != null) "planQty": planQty,
          if (priority != null) "priority": priority,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final success = _isSuccess(res);
      msgType = success ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (success) {
        await getPlanList();
      }
      return message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Unexpected error occurred";
      return "Unexpected error occurred";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> updatePlan({
    required String partCode,
    required String planDate,
    int? schQty,
    int? rejQty,
    int? planQty,
    int? priority,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.updatePartPlan,
        mandParams: {
          "partCode": partCode,
          "planDate": planDate,
          if (schQty != null) "schQty": schQty,
          if (rejQty != null) "rejQty": rejQty,
          if (planQty != null) "planQty": planQty,
          if (priority != null) "priority": priority,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final success = _isSuccess(res);
      msgType = success ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (success) {
        await getPlanList();
      }
      return message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Unexpected error occurred";
      return "Unexpected error occurred";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> deletePlan({
    required String partCode,
    required String planDate,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.deletePartPlan,
        mandParams: {
          "partCode": partCode,
          "planDate": planDate,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final success = _isSuccess(res);
      msgType = success ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (success) {
        await getPlanList();
      }
      return message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Delete failed";
      return "Delete failed";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> getMrpDataForPlan({String? planDate}) async {
    isLoading = true;
    notifyListeners();

    try {
      // If no date passed, use today's date
      final now = DateTime.now();

      final formattedDate =
        (planDate == null || planDate.isEmpty)
            ? DateFormat("yyyy-MM-dd HH:mm:ss").format(now)
            : planDate;
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.createPartPlanMrp,
        mandParams: {
          "planDate": formattedDate,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final success = _isSuccess(res);
      msgType = success ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (success) {
      await getPlanList();
      }
      return  message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Failed to get MRP data";
      return "Failed to get MRP data";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> runCrp() async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.runCrpPlan,
        mandParams: {},
        addParams: {},
      );

      final message = _extractMessage(res);
      final isSuccess = _isSuccess(res);
      msgType = isSuccess ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      return message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Unexpected error occurred";
      return "Unexpected error occurred";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
