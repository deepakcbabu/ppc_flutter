// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import '/common_network/api_service.dart';
import '../../../common_config/enum.dart';
import '../../../common_constants/endpoints.dart';
import '../../../common_constants/txn_ids.dart';
import '../../../common_model/ApiError.dart';
import '../../machineMapping/response_model/machine_mapping_init_response.dart';
import '../response_model/schedule_list_response.dart';

class ScheduleProvider extends ChangeNotifier {
  List<PartSchedule> scheduleList = [];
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

  Future<void> getScheduleList(String partCode) async {
    isLoading = true;
    scheduleList = [];
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.GET_PART_SCHEDULE_LIST,
        mandParams: {"partCode": partCode},
        addParams: {},
      );

      if (res.isNotEmpty) {
        final response = ScheduleListResponse.fromJson(res);
        scheduleList = response.scheduleList ?? [];
      }
    } on ApiError catch (e) {
      _setMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (e) {
      _setMessage(MSG_TYPE.ERROR, "Failed to fetch schedule list");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getPartScheduleList(String partCode) async {
    await getScheduleList(partCode);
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

  Future<String?> createSchedule({
    required String partCode,
    required int quantity,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.CREATE_PART_SCHEDULE,
        mandParams: {
          "partCode": partCode,
          "quantity": quantity,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final isSuccess = _isSuccess(res);
      msgType = isSuccess ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (isSuccess) {
        await getScheduleList("");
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

  Future<String?> updateSchedule({
    required String partCode,
    required int quantity,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.UPDATE_PART_SCHEDULE,
        mandParams: {
          "partCode": partCode,
          "quantity": quantity,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final isSuccess = _isSuccess(res);
      msgType = isSuccess ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (isSuccess) {
        await getScheduleList("");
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

  Future<String?> deleteSchedule({
    required String partCode,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.DELETE_PART_SCHEDULE,
        mandParams: {
          "partCode": partCode,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final isSuccess = _isSuccess(res);
      msgType = isSuccess ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (isSuccess) {
        await getScheduleList("");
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

  Future<String?> runMrp() async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.runMrp,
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
