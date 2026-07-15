class SoOrderProductListResponse {
  List<OrderProductModel>? orderProductList;

  SoOrderProductListResponse({this.orderProductList});

  SoOrderProductListResponse.fromJson(Map<String, dynamic> json) {
    final data = _extractData(json);
    final rawList = data["orderProductList"] ??
        data["productList"] ??
        data["soOrderProductList"] ??
        data["salesOrderProductList"];

    if (rawList is List) {
      orderProductList = [];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          orderProductList!.add(OrderProductModel.fromJson(item));
        } else if (item is Map) {
          orderProductList!
              .add(OrderProductModel.fromJson(Map<String, dynamic>.from(item)));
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

class OrderProductModel {
  int quantity;
  String partDescription;
  String partCode;

  OrderProductModel({
    required this.quantity,
    required this.partDescription,
    required this.partCode,
  });

  OrderProductModel.fromJson(Map<String, dynamic> json)
      : quantity = _toInt(json["quantity"]),
        partDescription = json["partDescription"]?.toString() ?? "",
        partCode = json["partCode"]?.toString() ?? "";

  static int _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? "") ?? 0;
  }
}

class ProductScheduleModel {
  String partCode;
  String partDescription;
  int schQty;
  double rejectionPercent;
  String planDate;
  int priority;
  bool isSelected;

  ProductScheduleModel({
    required this.partCode,
    required this.partDescription,
    required this.schQty,
    this.rejectionPercent = 0,
    required this.planDate,
    this.priority = 0,
    this.isSelected = false,
  });

  double get planQty {
    final value = schQty + (schQty * rejectionPercent / 100);
    return value < 0 ? 0 : value;
  }

  int get payloadQuantity => planQty.round();

  String get planQtyDisplay {
    final value = planQty;
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2);
  }
}
