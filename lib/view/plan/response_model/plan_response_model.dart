class PlanResponse {
  List<PlanList>? planList;

  PlanResponse({this.planList});

  PlanResponse.fromJson(Map<String, dynamic> json) {
    final data =
        json["ApiResponse"]?["ApiResponseData"] ?? json["ApiResponseData"] ?? json;
    final rawList = data is Map ? data["planList"] : null;

    if (rawList is List) {
      planList = [];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          planList!.add(PlanList.fromJson(item));
        } else if (item is Map) {
          planList!.add(PlanList.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
  }
}

class PlanList {
  String? partCode;
  String? partDescription;
  String? planDate;
  int? schQty;
  int? rejQty;
  int? planQty;
  int? priority;

  PlanList({
    this.partCode,
    this.partDescription,
    this.planDate,
    this.schQty,
    this.rejQty,
    this.planQty,
    this.priority,
  });

  PlanList.fromJson(Map<String, dynamic> json) {
    partCode = json["partCode"]?.toString();
    partDescription = json["partDescription"]?.toString();
    planDate = json["planDate"]?.toString();
    schQty = _toInt(json["schQty"]);
    rejQty = _toInt(json["rejQty"]);
    planQty = _toInt(json["planQty"]);
    priority = _toInt(json["priority"]);
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}
