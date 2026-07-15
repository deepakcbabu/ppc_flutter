// ignore_for_file: avoid_print

import 'package:flutter/material.dart';
import '/common_network/api_service.dart';
import '../../../common_config/enum.dart';
import '../../../common_model/ApiError.dart';
import '../response_model/machine_mapping_response.dart';
import '../response_model/machine_mapping_init_response.dart';
import '../../../common_constants/endpoints.dart';
import '../../../common_constants/txn_ids.dart';

class MachineMappingProvider extends ChangeNotifier {

  List<MachineMapping> mappingList = [];
  List<OperationItem> operationList = [];
  List<MachineItem> machineList = [];
  List<PartCodeItem> partCodeList = [];

  bool isLoading = false;

  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  String? msgText;

  // ===================== MESSAGE =====================

  void _setMessage(MSG_TYPE type, String message) {
    msgType = type;
    msgText = message;
    notifyListeners();
  }

  String _extractMessage(Map res) {
    try {
      return res["successMessage"] ??
          res["responseMessage"] ??
          "Success";
    } catch (e) {
      print("MESSAGE PARSE ERROR: $e");
      return "Unexpected response format";
    }
  }

  bool _isSuccess(Map res) {
    try {
      return res["responseMessage"] == "success";
    } catch (e) {
      return false;
    }
  }

  // ===================== INIT =====================

  Future<void> getMachineMappingInit() async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getMachineMappingInit,
        mandParams: {},
        addParams: {},
      );

      if (res != null) {
        final response = MachineMappingInitResponse.fromJson(res);
        operationList = response.operationList ?? [];
        machineList = response.machineList ?? [];
        partCodeList = response.partCodeList ?? [];
      }

    } on ApiError catch (e) {
      _setMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (e) {
      _setMessage(MSG_TYPE.ERROR, "Failed to load dropdown data");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===================== LIST =====================

  Future<void> getMachineMappingList(String partCode) async {
    isLoading = true;
    mappingList = [];
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getMachineMappingList,
        mandParams: { "partCode": partCode },
        addParams: {},
      );

      if (res != null) {
        final response = MachineMappingResponse.fromJson(res);
        mappingList = response.machineMappingList ?? [];
      }

    } on ApiError catch (e) {
      _setMessage(MSG_TYPE.ERROR, e.details.toString());
    } catch (e) {
      _setMessage(MSG_TYPE.ERROR, "Failed to fetch list");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===================== CREATE =====================

  Future<String?> addMachineMapping({
    required String partCode,
    required int seqNo,
    String? operation,
    String? opType,
    String? tool,
    String? machine,
    int? setupTime,
    int? cycleTime,
    int? outputUnits,
    int? machineEfficiency,
    int? preference,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.createMachineMapping,
        mandParams: {
          "partCode": partCode,
          "seqNo": seqNo,
          if (operation != null) "operation": operation,
          if (opType != null) "opType": opType,
          if (tool != null) "tool": tool,
          if (machine != null) "machine": machine,
          if (setupTime != null) "setupTime": setupTime,
          if (cycleTime != null) "cycleTime": cycleTime,
          if (outputUnits != null) "outputUnits": outputUnits,
          if (machineEfficiency != null) "machineEfficiency": machineEfficiency,
          if (preference != null) "preference": preference,
        },
        addParams: {},
      );

      if (res != null) {
        final message = _extractMessage(res);

        if (_isSuccess(res)) {
          await getMachineMappingList("");
          return message;
        } else {
          return message;
        }
      }

      return "No response from server";

    } on ApiError catch (e) {
      return e.details.toString();
    } catch (e) {
      print("CREATE ERROR: $e");
      return "Unexpected error occurred";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===================== UPDATE =====================

  Future<String?> updateMachineMapping({
    required String partCode,
    required int seqNo,
    String? operation,
    String? opType,
    String? tool,
    String? machine,
    int? setupTime,
    int? cycleTime,
    int? outputUnits,
    int? machineEfficiency,
    int? preference,
  }) async {

    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.updateMachineMapping,
        mandParams: {
          "partCode": partCode,
          "seqNo": seqNo,
          if (operation != null) "operation": operation,
          if (opType != null) "opType": opType,
          if (tool != null) "tool": tool,
          if (machine != null) "machine": machine,
          if (setupTime != null) "setupTime": setupTime,
          if (cycleTime != null) "cycleTime": cycleTime,
          if (outputUnits != null) "outputUnits": outputUnits,
          if (machineEfficiency != null) "machineEfficiency": machineEfficiency,
          if (preference != null) "preference": preference,
        },
        addParams: {},
      );

      if (res != null) {
        final message = _extractMessage(res);

        if (_isSuccess(res)) {
          await getMachineMappingList("");
          return message;
        } else {
          return message;
        }
      }

      return "No response from server";

    } catch (e) {
      return "Unexpected error occurred";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===================== DELETE =====================

  Future<String?> deleteMachineMapping({
    required String partCode,
    required int seqNo,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.deleteMachineMapping,
        mandParams: {
          "partCode": partCode,
          "seqNo": seqNo,
        },
        addParams: {},
      );

      if (res != null) {
        final message = _extractMessage(res);

        if (_isSuccess(res)) {
          await getMachineMappingList("");
        }

        return message;
      }

      return "No response from server";

    } on ApiError catch (e) {
      return e.details.toString();
    } catch (e) {
      return "Delete failed";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
