class MrpOutputResponse {
  List<MrpOutput>? mrpList;

  MrpOutputResponse({this.mrpList});

  MrpOutputResponse.fromJson(Map<String, dynamic> json) {
    final data = json["ApiResponse"]?["ApiResponseData"] ??
        json["ApiResponseData"] ??
        json;
    final rawList = data is Map ? data["mrpList"] : null;

    if (rawList is List) {
      mrpList = [];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          mrpList!.add(MrpOutput.fromJson(item));
        } else if (item is Map) {
          mrpList!.add(MrpOutput.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
  }
}

class MrpOutput {
  int? orderNo;
  int? rootOrderNo;
  int? parentRootOrderNo;
  String? rootProductId;
  String? parent;
  String? child;
  int? level;
  int? bomQty;
  int? reqQty;
  int? qoh;
  int? qohPostPlan;
  int? bomPlanId;
  String? requirementTypeId;
  String? requirementTypeDesc;
  String? facilityId;
  String? facilityName;
  String? departmentId;
  String? departmentName;
  String? productName;

  MrpOutput({
    this.orderNo,
    this.rootOrderNo,
    this.parentRootOrderNo,
    this.rootProductId,
    this.parent,
    this.child,
    this.level,
    this.bomQty,
    this.reqQty,
    this.qoh,
    this.qohPostPlan,
    this.bomPlanId,
    this.requirementTypeId,
    this.requirementTypeDesc,
    this.facilityId,
    this.facilityName,
    this.departmentId,
    this.departmentName,
    this.productName,
  });

  MrpOutput.fromJson(Map<String, dynamic> json) {
    orderNo = _toInt(json["orderNo"]);
    rootOrderNo = _toInt(json["rootOrderNo"]);
    parentRootOrderNo = _toInt(json["parentRootOrderNo"]);
    rootProductId = json["rootProductId"]?.toString();
    parent = json["parent"]?.toString();
    child = json["child"]?.toString();
    level = _toInt(json["level"]);
    bomQty = _toInt(json["bomQty"]);
    reqQty = _toInt(json["reqQty"]);
    qoh = _toInt(json["qoh"]);
    qohPostPlan = _toInt(json["qohPostPlan"]);
    bomPlanId = _toInt(json["bomPlanId"]);
    requirementTypeId = json["reqType"]?.toString();
    requirementTypeDesc = json["requirementTypeDesc"]?.toString();
    facilityId = json["facilityId"]?.toString();
    facilityName = json["facilityName"]?.toString();
    departmentId = json["departmentId"]?.toString();
    departmentName = json["departmentName"]?.toString();
    productName = json["productName"]?.toString();
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  Map<String, dynamic> toMap() {
    return {
      "orderNo": orderNo,
      "rootOrderNo": rootOrderNo,
      "parentRootOrderNo": parentRootOrderNo,
      "rootProductId": rootProductId,
      "parent": parent,
      "child": child,
      "level": level,
      "bomQty": bomQty,
      "reqQty": reqQty,
      "qoh": qoh,
      "qohPostPlan": qohPostPlan,
      "bomPlanId": bomPlanId,
      "requirementTypeId": requirementTypeId,
      "requirementTypeDesc": requirementTypeDesc,
      "facilityId": facilityId,
      "facilityName": facilityName,
      "departmentId": departmentId,
      "departmentName": departmentName,
      "productName": productName,
    };
  }

  Map<String, dynamic> toRequirementMap() {
    return {
      "productId": child ?? "",
      "requirementTypeId": requirementTypeId,
      "facilityId": facilityId,
      "quantity": (reqQty ?? 0).toString(),
      "departmentId": departmentId ?? "",
    };
  }
}
