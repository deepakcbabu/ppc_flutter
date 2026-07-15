import 'package:flutter/material.dart';
import '/common_network/api_service.dart';
import '../../../common_config/enum.dart';
import '../../../common_constants/endpoints.dart';
import '../../../common_constants/txn_ids.dart';
import '../../../common_model/ApiError.dart';
import '../response_model/holidays_response.dart';

class HolidaysProvider extends ChangeNotifier {
  List<HolidayItem> holidaysList = [];

  bool isLoading = false;
  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  String? msgText;

  void _setMessage(MSG_TYPE type, String message) {
    msgType = type;
    msgText = message;
    notifyListeners();
  }

  String _extractMessage(Map res) {
    try {
      final apiRes = res["ApiResponse"] ?? res;
      final context = apiRes["ApiResponseContext"] ?? {};
      final data = apiRes["ApiResponseData"] ?? apiRes;

      if (context["status"] == "success") {
        return data["successMessage"] ?? data["responseMessage"] ?? "Success";
      } else {
        return data["errorMessage"] ??
            data["responseMessage"] ??
            "Something went wrong";
      }
    } catch (_) {
      return "Unexpected response format";
    }
  }

  bool _isSuccess(Map res) {
    try {
      final apiRes = res["ApiResponse"] ?? res;
      final context = apiRes["ApiResponseContext"] ?? {};
      final data = apiRes["ApiResponseData"] ?? apiRes;
      final status = context["status"]?.toString().toLowerCase();
      final responseMessage = data["responseMessage"]?.toString().toLowerCase();
      final successMessage = data["successMessage"]?.toString();

      return status == "success" ||
          responseMessage == "success" ||
          responseMessage == "created" ||
          (successMessage != null && successMessage.trim().isNotEmpty);
    } catch (_) {
      return false;
    }
  }

  Future<void> getHolidaysList() async {
    isLoading = true;
    holidaysList = [];
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.GET_HOLIDAYS_LIST,
        mandParams: {
          "holidayId": "",
          "holidayDate": "",
        },
        addParams: {},
      );

      final response = HolidaysResponse.fromJson(res);
      holidaysList = response.holidaysList ?? [];
    } on ApiError catch (e) {
      _setMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (_) {
      _setMessage(MSG_TYPE.ERROR, "Failed to load holidays list");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> createHoliday({
    required String reason,
    required String holidayDate,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.CREATE_HOLIDAYS,
        mandParams: {
          "reason": reason,
          "holidayDate": holidayDate,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final success = _isSuccess(res);
      msgType = success ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (success) {
        await getHolidaysList();
      }
      return message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (_) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Unexpected error occurred";
      return "Unexpected error occurred";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> updateHoliday({
    required String holidayId,
    required String reason,
    required String holidayDate,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.UPDATE_HOLIDAYS,
        mandParams: {
          "holidayId": holidayId,
          "reason": reason,
          "holidayDate": holidayDate,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final success = _isSuccess(res);
      msgType = success ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (success) {
        await getHolidaysList();
      }
      return message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (_) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Unexpected error occurred";
      return "Unexpected error occurred";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> deleteHoliday({
    required String holidayId,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.DELETE_HOLIDAYS,
        mandParams: {
          "holidayId": holidayId,
        },
        addParams: {},
      );

      final message = _extractMessage(res);
      final success = _isSuccess(res);
      msgType = success ? MSG_TYPE.SUCCESS : MSG_TYPE.ERROR;
      msgText = message;
      if (success) {
        await getHolidaysList();
      }
      return message;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      return e.details.toString();
    } catch (_) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Delete failed";
      return "Delete failed";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
