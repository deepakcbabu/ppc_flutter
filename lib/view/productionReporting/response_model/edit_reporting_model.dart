// ignore_for_file: prefer_collection_literals

class EditReportingResponseData {
  String? facilityId;
  String? facilityDesc;
  String? workCenterId;
  String? workCenterDesc;
  String? createDate;
  String? shiftId;
  String? shiftDesc;
  String? shiftStartTime;
  String? shiftEndTime;
  String? statusId;
  String? statusDesc;
  List<ProductionReportingList>? productionReportingList;

  EditReportingResponseData(
      {this.facilityId,
      this.facilityDesc,
      this.workCenterId,
      this.workCenterDesc,
      this.createDate,
      this.shiftId,
      this.shiftDesc,
      this.statusId,
      this.statusDesc,
      this.shiftStartTime,
      this.shiftEndTime,
      this.productionReportingList});

  EditReportingResponseData.fromJson(Map<String, dynamic> json) {
    facilityId = json['facilityId'];
    facilityDesc = json['facilityDesc'];
    workCenterId = json['workCenterId'];
    workCenterDesc = json['workCenterDesc'];
    createDate = json['createDate'];
    shiftId = json['shiftId'];
    shiftDesc = json['shiftDesc'];
    statusId = json['statusId'];
    statusDesc = json['statusDesc'];
    shiftStartTime = json['shiftStartTime'];
    shiftEndTime = json['shiftEndTime'];
    if (json['productionReportingList'] != null) {
      productionReportingList = <ProductionReportingList>[];
      json['productionReportingList'].forEach((v) {
        productionReportingList!.add(ProductionReportingList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['facilityId'] = facilityId;
    data['facilityDesc'] = facilityDesc;
    data['workCenterId'] = workCenterId;
    data['workCenterDesc'] = workCenterDesc;
    data['createDate'] = createDate;
    data['shiftId'] = shiftId;
    data['shiftDesc'] = shiftDesc;
    data['statusId'] = statusId;
    data['statusDesc'] = statusDesc;
    data['shiftStartTime'] = shiftStartTime;
    data['shiftEndTime'] = shiftEndTime;
    if (productionReportingList != null) {
      data['productionReportingList'] =
          productionReportingList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductionReportingList {
  String? inspectedById;
  String? operatorId;
  String? netWt;
  String? grossWt;
  List<ToolList>? toolList;
  String? parentStatusId;
  String? serialNumber;
  String? workEffortId;
  String? internalBatchNo;
  String? machineNo;
  String? machineNoId;
  String? productId;
  String? productName;
  String? startTime;
  String? endTime;
  String? unitWt;
  String? uom;
  String? uomDesc;
  String? acceptedQty;
  String? rejectedQty;
  String? rejectedUom;
  String? producedWtKg;
  String? planQuantity;
  String? rejectedWtKg;
  String? downTime;
  String? reWorkQty;
  List<DownList>? downList;
  List<ReworkReasonList>? reworkReasonList;
  List<RejReasonList>? rejReasonList;

  ProductionReportingList(
      {this.inspectedById,
      this.operatorId,
      this.netWt,
      this.grossWt,
      this.toolList,
      this.serialNumber,
      this.parentStatusId,
      this.workEffortId,
      this.internalBatchNo,
      this.machineNo,
      this.machineNoId,
      this.productId,
      this.productName,
      this.startTime,
      this.endTime,
      this.unitWt,
      this.uom,
      this.uomDesc,
      this.acceptedQty,
      this.rejectedQty,
      this.rejectedUom,
      this.producedWtKg,
      this.planQuantity,
      this.rejectedWtKg,
      this.downTime,
      this.reWorkQty,
      this.reworkReasonList,
      this.rejReasonList,
      this.downList});

  ProductionReportingList.fromJson(Map<String, dynamic> json) {
    inspectedById = json['inspectedById'];
    operatorId = json['operatorId'];
    netWt = json['netWt'];
    grossWt = json['grossWt'];

    serialNumber = json['serialNumber'];
    parentStatusId = json['parentStatusId'];
    workEffortId = json['workEffortId'];
    internalBatchNo = json['internalBatchNo'];
    machineNo = json['machineNo'];
    machineNoId = json['machineNoId'];
    productId = json['productId'];
    productName = json['productName'];
    startTime = json['startTime'];
    endTime = json['endTime'];
    unitWt = json['unitWt'];
    uom = json['uom'];
    uomDesc = json['uomDesc'];
    acceptedQty = json['acceptedQty'];
    rejectedQty = json['rejectedQty'];
    rejectedUom = json['rejectedUom'];
    producedWtKg = json['producedWtKg'];
    planQuantity = json['planQuantity'];
    rejectedWtKg = json['rejectedWtKg'];
    reWorkQty = json['reWorkQty'];
    downTime = json['downTime'];
    if (json['toolList'] != null) {
      toolList = <ToolList>[];
      json['toolList'].forEach((v) {
        toolList!.add(ToolList.fromJson(v));
      });
    }
    if (json['downList'] != null) {
      downList = <DownList>[];
      json['downList'].forEach((v) {
        downList!.add(DownList.fromJson(v));
      });
    }
    if (json['reworkReasonList'] != null) {
      reworkReasonList = <ReworkReasonList>[];
      json['reworkReasonList'].forEach((v) {
        reworkReasonList!.add(ReworkReasonList.fromJson(v));
      });
    }
    if (json['rejReasonList'] != null) {
      rejReasonList = <RejReasonList>[];
      json['rejReasonList'].forEach((v) {
        rejReasonList!.add(RejReasonList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['inspectedById'] = inspectedById;
    data['operatorId'] = operatorId;
    data['netWt'] = netWt;
    data['grossWt'] = grossWt;
    data['serialNumber'] = serialNumber;
    data['parentStatusId'] = parentStatusId;
    data['workEffortId'] = workEffortId;
    data['internalBatchNo'] = internalBatchNo;
    data['machineNo'] = machineNo;
    data['machineNoId'] = machineNoId;
    data['productId'] = productId;
    data['productName'] = productName;
    data['startTime'] = startTime;
    data['endTime'] = endTime;
    data['unitWt'] = unitWt;
    data['uom'] = uom;
    data['uomDesc'] = uomDesc;
    data['acceptedQty'] = acceptedQty;
    data['rejectedQty'] = rejectedQty;
    data['rejectedUom'] = rejectedUom;
    data['producedWtKg'] = producedWtKg;
    data['planQuantity'] = planQuantity;
    data['rejectedWtKg'] = rejectedWtKg;
    data['reWorkQty'] = reWorkQty;
    data['downTime'] = downTime;
    if (toolList != null) {
      data['toolList'] = toolList!.map((v) => v.toJson()).toList();
    }
    if (downList != null) {
      data['downList'] = downList!.map((v) => v.toJson()).toList();
    }
    if (reworkReasonList != null) {
      data['reworkReasonList'] =
          reworkReasonList!.map((v) => v.toJson()).toList();
    }
    if (rejReasonList != null) {
      data['rejReasonList'] = rejReasonList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DownList {
  String? downTimeDesc;
  String? downtimeReasonId;
  String? downTimeComments;
  String? downTimeMins;
  String? downTimeTimings;
  String? downTimeSeqId;
  DownList(
      {this.downTimeDesc,
      this.downtimeReasonId,
      this.downTimeComments,
      this.downTimeMins,
      this.downTimeTimings,
      this.downTimeSeqId});

  DownList.fromJson(Map<String, dynamic> json) {
    downTimeDesc = json['downTimeDesc'];
    downtimeReasonId = json['downtimeReasonId'];
    downTimeComments = json['downTimeComments'];
    downTimeMins = json['downTimeMins'];
    downTimeTimings = json['downTimeTimings'];
    downTimeSeqId = json['downTimeSeqId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['downTimeDesc'] = downTimeDesc;
    data['downtimeReasonId'] = downtimeReasonId;
    data['downTimeComments'] = downTimeComments;
    data['downTimeMins'] = downTimeMins;
    data['downTimeTimings'] = downTimeTimings;
    data['downTimeSeqId'] = downTimeSeqId;
    return data;
  }
}

class ReworkReasonList {
  String? reworkLocation;
  String? reworkReasonDesc;
  String? reworkReasonId;
  String? reworkQuantity;

  ReworkReasonList(
      {this.reworkLocation,
      this.reworkReasonDesc,
      this.reworkReasonId,
      this.reworkQuantity});

  ReworkReasonList.fromJson(Map<String, dynamic> json) {
    reworkLocation = json['reworkLocation'];
    reworkReasonDesc = json['reworkReasonDesc'];
    reworkReasonId = json['reworkReasonId'];
    reworkQuantity = json['reworkQuantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['reworkLocation'] = reworkLocation;
    data['reworkReasonDesc'] = reworkReasonDesc;
    data['reworkReasonId'] = reworkReasonId;
    data['reworkQuantity'] = reworkQuantity;
    return data;
  }
}

class RejReasonList {
  String? rejectionQuantity;
  String? rejectionLocation;
  String? rejectionReasonId;
  String? rejectionReasonDesc;

  RejReasonList(
      {this.rejectionQuantity,
      this.rejectionLocation,
      this.rejectionReasonId,
      this.rejectionReasonDesc});

  RejReasonList.fromJson(Map<String, dynamic> json) {
    rejectionQuantity = json['rejectionQuantity'];
    rejectionLocation = json['rejectionLocation'];
    rejectionReasonId = json['rejectionReasonId'];
    rejectionReasonDesc = json['rejectionReasonDesc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['rejectionQuantity'] = rejectionQuantity;
    data['rejectionLocation'] = rejectionLocation;
    data['rejectionReasonId'] = rejectionReasonId;
    data['rejectionReasonDesc'] = rejectionReasonDesc;
    return data;
  }
}

class ToolList {
  String? toolId;
  ToolList({this.toolId});

  ToolList.fromJson(Map<String, dynamic> json) {
    toolId = json['toolId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['toolId'] = toolId;
    return data;
  }
}
