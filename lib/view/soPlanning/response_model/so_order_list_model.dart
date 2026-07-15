import 'package:intl/intl.dart';

class SoOrderListResponse {
  List<SoOrderListItem>? orderList;

  SoOrderListResponse({this.orderList});

  SoOrderListResponse.fromJson(Map<String, dynamic> json) {
    final data = _extractData(json);
    final rawList = data["orderList"] ??
        data["soOrderList"] ??
        data["salesOrderList"] ??
        data["partScheduleOrderList"];

    if (rawList is List) {
      orderList = [];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          orderList!.add(SoOrderListItem.fromJson(item));
        } else if (item is Map) {
          orderList!
              .add(SoOrderListItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
  }

  Map<String, dynamic> _extractData(Map<String, dynamic> json) {
    final dynamic apiResponse = json["ApiResponse"];
    final dynamic apiData =
        apiResponse is Map ? apiResponse["ApiResponseData"] : null;
    if (apiData is Map<String, dynamic>) {
      return apiData;
    }
    if (apiData is Map) {
      return Map<String, dynamic>.from(apiData);
    }
    return json;
  }
}

class SoOrderListItem {
  String? orderId;
  String? orderDate;
  String? customerName;
  String? facilityName;
  String? customerPoNo;
  String? customerPoDate;
  String? priority;
  String? shipBeforeDate;
  String?transactionType;

  SoOrderListItem({
    this.orderId,
    this.orderDate,
    this.customerName,
    this.facilityName,
    this.customerPoNo,
    this.customerPoDate,
    this.priority,
    this.shipBeforeDate,
    this.transactionType,
  });

  SoOrderListItem.fromJson(Map<String, dynamic> json) {
    orderId = json["orderId"]?.toString();
    orderDate = json["orderDate"]?.toString();
    customerName = json["customerName"]?.toString();
    facilityName = json["facilityName"]?.toString();
    customerPoNo = json["customerPoNo"]?.toString();
    customerPoDate = json["customerPoDate"]?.toString();
    priority = json["priority"]?.toString() ?? "0";
    shipBeforeDate = json["shipBeforeDate"]?.toString();
    transactionType = json["transactionType"]?.toString(); 
  }

  String get orderDateUi => _toUiDate(orderDate);
  String get customerPoDateUi => _toUiDate(customerPoDate);
  String get shipBeforeDateUi => _toUiDate(shipBeforeDate);

  String _toUiDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "";
    }
    final cleaned = value.trim();
    try {
      final date = DateTime.parse(cleaned);
      return DateFormat("dd/MM/yyyy").format(date);
    } catch (_) {
      try {
        final truncated =
            cleaned.length >= 10 ? cleaned.substring(0, 10) : cleaned;
        final date = DateFormat("yyyy-MM-dd").parseStrict(truncated);
        return DateFormat("dd/MM/yyyy").format(date);
      } catch (_) {
        return cleaned;
      }
    }
  }
}
