// ignore_for_file: prefer_collection_literals

import 'package:flutter/material.dart';
import 'package:suja_flutter/view/productionReporting/response_model/edit_reporting_model.dart';
import '/common_constants/commonstring.dart';

class CreateProductionReportingLocal {
  bool? checkBox = false;
  String? operatorId;
  String? grossWt;
  String? netWt;
  String? inspectedById;
  List<ToolListItem> toolList;
  String? machineNumber;
  String? machineNumberId;
  String? productIdName;
  String? productId;
  String? planQuantity;
  late TextEditingController startTimeUI;
  late TextEditingController startTimeApi;
  late TextEditingController endTimeUI;
  late TextEditingController endTimeApi;
  late TextEditingController unitWt;
  late TextEditingController acceptedQty;
  String? uom;
  late TextEditingController rejectedQty;
  String? rejectedUom;
  String? producedWtKg;
  String? workEffortId;
  late TextEditingController rejectedWtKg;
  late TextEditingController downTime;
  late DownTimeList downTimeList;
  late RejectedPopup rejectedPopup;
  late TextEditingController reworkQty;
  late ReworkPopup reworkPopup;
  String? internalBatchNo;

  CreateProductionReportingLocal(
      {required this.checkBox,
      required this.operatorId,
      required this.inspectedById,
      required this.grossWt,
      required this.planQuantity,
      required this.netWt,
      required this.toolList,
      required this.machineNumber,
      required this.machineNumberId,
      required this.productIdName,
      required this.productId,
      required this.startTimeUI,
      required this.startTimeApi,
      required this.endTimeUI,
      required this.endTimeApi,
      required this.unitWt,
      required this.acceptedQty,
      required this.uom,
      required this.rejectedQty,
      required this.rejectedUom,
      required this.producedWtKg,
      required this.rejectedWtKg,
      required this.downTime,
      required this.downTimeList,
      required this.workEffortId,
      required this.rejectedPopup,
      required this.reworkQty,
      required this.reworkPopup,
      required this.internalBatchNo});
}

class ToolListItem {
  String? toolId;

  ToolListItem({this.toolId});
}

class DownTimeList {
  late TextEditingController downTimeTimeUI;
  late TextEditingController downTimeTimeApi;
  String? downTimeReasonDesc = CommonString.select;
  String? downTimeReasonId;
  late TextEditingController downTimeComments;
  String? downTimeSeqId;
  DownTimeList(
      {required this.downTimeTimeUI,
      required this.downTimeTimeApi,
      required this.downTimeReasonDesc,
      required this.downTimeReasonId,
      required this.downTimeComments,
      required this.downTimeSeqId});
}

class RejectedPopup {
  String? machineName;
  String? product;
  String? totalRejectedQty;
  String? rejectedReasonDesc = CommonString.select;
  String? rejectedReasonId;
  late TextEditingController rejectedQty;
  String? rejectedLocationDesc = CommonString.select;
  String? rejectedLocationId;
  List<RejectedDataTable> rejectedDataTable;

  RejectedPopup(
      {required this.machineName,
      required this.product,
      required this.totalRejectedQty,
      required this.rejectedReasonDesc,
      required this.rejectedReasonId,
      required this.rejectedQty,
      required this.rejectedLocationDesc,
      required this.rejectedLocationId,
      required this.rejectedDataTable});
}

class RejectedDataTable {
  String? rejectedReasDesc;
  String? rejectedReasId;
  String? rejectLocationId;
  String? qty;
  RejectedDataTable({
    required this.rejectedReasDesc,
    required this.rejectedReasId,
    required this.rejectLocationId,
    required this.qty,
  });
}

class ReworkPopup {
  String? machineName;
  String? product;
  String? totalReworkQty;
  String? reworkReasonDesc = CommonString.select;
  String? reworkReasonId;
  late TextEditingController reworkQty;
  String? reworkLocationDesc = CommonString.select;
  String? reworkLocationId;
  List<ReworkDataTable> reworkDataTable;

  ReworkPopup(
      {required this.machineName,
      required this.product,
      required this.totalReworkQty,
      required this.reworkReasonDesc,
      required this.reworkReasonId,
      required this.reworkQty,
      required this.reworkLocationDesc,
      required this.reworkLocationId,
      required this.reworkDataTable});
}

class ReworkDataTable {
  String? reWorkReasDesc;
  String? reWorkReasId;
  String? reWorkLocationId;
  String? qty;
  ReworkDataTable({
    required this.reWorkReasDesc,
    required this.reWorkReasId,
    required this.reWorkLocationId,
    required this.qty,
  });
}

class ConsumptionReportingLocal {
  bool reGrindedMaterial;
  String? itemName; // Bom or Addtional Item
  String? productIdName;
  String? productId;
  String? uom;
  String? type;
  String? stdQty;
  String? newStdQty;
  String? scrapFactor;
  String? singleFGProduct;
  late TextEditingController lumbs;
  late TextEditingController actualQty;
  String? qoh;
  String? atp;
  bool? addedNew;
  bool hasManualInput;
  List<ProductDetailsLocal>? reportingLocal = [];

  ConsumptionReportingLocal(
      {required this.reGrindedMaterial,
      required this.itemName,
      required this.productIdName,
      required this.productId,
      required this.uom,
      required this.type,
      required this.stdQty,
      required this.newStdQty,
      required this.scrapFactor,
      required this.lumbs,
      required this.actualQty,
      required this.qoh,
      required this.atp,
      required this.addedNew,
      this.hasManualInput = false,
      required this.reportingLocal});
}

class ProductDetailsLocal {
  String? fgQuantity;
  String? workEffortParentId;
  String? workEffortChildId;
  String? productId;
  String? machineNumber;
  String? routingId;
  String? productName;
  String? productIdTo;
  String? bomQty;
  String? quantityToProduce;
  String? stdQty;
  String? uom;
  String? newStdQty;
  TextEditingController? actualQtyAllowed;
  String? singleFgScrapValue;
  String? scrapQty;
  bool? checkBox = false;
  String? rejectedQty;
  String? productIdInvType;

  ProductDetailsLocal(
      {required this.fgQuantity,
      required this.workEffortParentId,
      required this.workEffortChildId,
      required this.productId,
      required this.machineNumber,
      required this.routingId,
      required this.productName,
      required this.productIdTo,
      required this.bomQty,
      required this.quantityToProduce,
      required this.stdQty,
      required this.actualQtyAllowed,
      required this.uom,
      this.singleFgScrapValue,
      required this.checkBox,
      required this.scrapQty,
      required this.newStdQty,
      required this.productIdInvType,
      required this.rejectedQty});
}

class CreateReportingTable {
  String? productId;
  String? internalBatchNo;
  String? workEffortId;
  String? routingId;
  String? acceptedQuantity;
  String? planQuantity;
  String? rejectedQuantity;
  String? reworkQuantity;
  String? startDate;
  String? endDate;
  String? statusId;
  String? unitWeight;
  List<ToolList>? toolList;
  String? operatorId;
  String? inspectedBy;
  String? acceptedWeight;
  String? rejectedWeight;
  String? reworkWeight;
  String? downTimeReason;
  String? downTimeComments;
  String? downTimeMins;
  String? downTimeSeqId;

  List<RejectionReason>? rejectionReasonsList;
  List<ReworkReason>? reworkReasonsList;

  CreateReportingTable({
    this.productId,
    this.internalBatchNo,
    this.workEffortId,
    this.routingId,
    this.acceptedQuantity,
    this.planQuantity,
    this.rejectedQuantity,
    this.reworkQuantity,
    this.startDate,
    this.endDate,
    this.statusId,
    this.unitWeight,
    this.toolList,
    this.operatorId,
    this.inspectedBy,
    this.acceptedWeight,
    this.rejectedWeight,
    this.reworkWeight,
    this.downTimeReason,
    this.downTimeComments,
    this.downTimeMins,
    this.downTimeSeqId,
    this.rejectionReasonsList,
    this.reworkReasonsList,
  });

  CreateReportingTable.fromJson(Map<String, dynamic> json) {
    productId = json['productId'];
    workEffortId = json['workEffortId'];
    internalBatchNo = json['internalBatchNo'];
    routingId = json['routingId'];
    acceptedQuantity = json['acceptedQuantity'];
    planQuantity = json['planQuantity'];
    rejectedQuantity = json['rejectedQuantity'];
    reworkQuantity = json['reworkQuantity'];
    startDate = json['startDate'];
    endDate = json['endDate'];
    statusId = json['statusId'];
    unitWeight = json['unitWeight'];
    operatorId = json['operator'];
    inspectedBy = json['inspectedBy'];
    acceptedWeight = json['acceptedWeight'];
    rejectedWeight = json['rejectedWeight'];
    reworkWeight = json['reworkWeight'];
    downTimeReason = json['downTimeReason'];
    downTimeComments = json['downTimeComments'];
    downTimeMins = json['downTimeMins'];
    downTimeSeqId = json['downTimeSeqId'];

    if (json['rejectionReasonsList'] != null) {
      rejectionReasonsList = (json['rejectionReasonsList'] as List)
          .map((e) => RejectionReason.fromJson(e))
          .toList();
    }
    if (json['toolList'] != null) {
      toolList =
          (json['toolList'] as List).map((e) => ToolList.fromJson(e)).toList();
    }

    if (json['reworkReasonsList'] != null) {
      reworkReasonsList = (json['reworkReasonsList'] as List)
          .map((e) => ReworkReason.fromJson(e))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['productId'] = productId;
    data['internalBatchNo'] = internalBatchNo;
    data['workEffortId'] = workEffortId;
    data['routingId'] = routingId;
    data['acceptedQuantity'] = acceptedQuantity;
    data['planQuantity'] = planQuantity;
    data['rejectedQuantity'] = rejectedQuantity;
    data['reworkQuantity'] = reworkQuantity;
    data['startDate'] = startDate;
    data['endDate'] = endDate;
    data['statusId'] = statusId;
    data['unitWeight'] = unitWeight;
    data['operator'] = operatorId;
    data['inspectedBy'] = inspectedBy;
    data['acceptedWeight'] = acceptedWeight;
    data['rejectedWeight'] = rejectedWeight;
    data['reworkWeight'] = reworkWeight;
    data['downTimeReason'] = downTimeReason;
    data['downTimeComments'] = downTimeComments;
    data['downTimeMins'] = downTimeMins;
    data['downTimeSeqId'] = downTimeSeqId;
    if (toolList != null) {
      data['toolList'] = toolList!.map((e) => e.toJson()).toList();
    }
    if (rejectionReasonsList != null) {
      data['rejectionReasonsList'] =
          rejectionReasonsList!.map((e) => e.toJson()).toList();
    }
    if (reworkReasonsList != null) {
      data['reworkReasonsList'] =
          reworkReasonsList!.map((e) => e.toJson()).toList();
    }
    return data;
  }
}

class RejectionReason {
  String? rejectionReasonId;
  String? rejectionQuantity;
  String? rejectionLocation;

  RejectionReason(
      {this.rejectionReasonId, this.rejectionQuantity, this.rejectionLocation});

  RejectionReason.fromJson(Map<String, dynamic> json) {
    rejectionReasonId = json['rejectionReasonId'];
    rejectionQuantity = json['rejectionQuantity'];
    rejectionLocation = json['rejectionLocation'];
  }

  Map<String, dynamic> toJson() {
    return {
      'rejectionReasonId': rejectionReasonId,
      'rejectionQuantity': rejectionQuantity,
      'rejectionLocation': rejectionLocation,
    };
  }
}

class ReworkReason {
  String? reworkReasonId;
  String? reworkQuantity;
  String? reworkLocation;

  ReworkReason({this.reworkReasonId, this.reworkQuantity, this.reworkLocation});

  ReworkReason.fromJson(Map<String, dynamic> json) {
    reworkReasonId = json['reworkReasonId'];
    reworkQuantity = json['reworkQuantity'];
    reworkLocation = json['reworkLocation'];
  }

  Map<String, dynamic> toJson() {
    return {
      'reworkReasonId': reworkReasonId,
      'reworkQuantity': reworkQuantity,
      'reworkLocation': reworkLocation,
    };
  }
}

class SubmitBomItemLocal {
  String? rmProductId;
  String? type;
  String? quantity;
  String? scrapFactor;
  String? standardQty;
  String? lumbs;
  List<FGProductList>? fgProductList;

  SubmitBomItemLocal(
      {this.rmProductId,
      this.type,
      this.quantity,
      this.scrapFactor,
      this.standardQty,
      this.lumbs,
      this.fgProductList});
  SubmitBomItemLocal.fromJson(Map<String, dynamic> json) {
    rmProductId = json['rmProductId'];
    type = json['type'];
    quantity = json['quantity'];
    scrapFactor = json['scrapFactor'];
    standardQty = json['standardQty'];
    lumbs = json['lumps'];
    if (json['fgProductList'] != null) {
      fgProductList = <FGProductList>[];
      json['fgProductList'].forEach((v) {
        fgProductList!.add(FGProductList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['rmProductId'] = rmProductId;
    data['type'] = type;
    data['quantity'] = quantity;
    data['scrapFactor'] = scrapFactor;
    data['standardQty'] = standardQty;
    data['lumps'] = lumbs;
    if (fgProductList != null) {
      data['fgProductList'] = fgProductList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FGProductList {
  String? fgProductId;
  String? fgGrindedStdQty;
  String? workEffortParentId;
  String? workEffortChildId;
  String? fgScrapFactor;

  FGProductList(
      {this.fgProductId,
      this.fgGrindedStdQty,
      this.workEffortParentId,
      this.workEffortChildId,
      this.fgScrapFactor});
  FGProductList.fromJson(Map<String, dynamic> json) {
    fgProductId = json['fgProductId'];
    fgGrindedStdQty = json["fgGrindedStdQty"];
    workEffortParentId = json['workEffortParentId'];
    workEffortChildId = json['workEffortChildId'];
    fgScrapFactor = json['fgScrapFactor'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['fgProductId'] = fgProductId;
    data['fgGrindedStdQty'] = fgGrindedStdQty;
    data['workEffortParentId'] = workEffortParentId;
    data['workEffortChildId'] = workEffortChildId;
    data['fgScrapFactor'] = fgScrapFactor;
    return data;
  }
}

class CompleteBomItemLocal {
  String? lumps;
  String? rmProductId;
  String? type;
  String? quantity;
  String? scrapFactor;
  String? standardQty;
  List<FGCompleteProductList>? fgProductList;

  CompleteBomItemLocal(
      {this.lumps,
      this.rmProductId,
      this.type,
      this.quantity,
      this.scrapFactor,
      this.standardQty,
      this.fgProductList});
  CompleteBomItemLocal.fromJson(Map<String, dynamic> json) {
    lumps = json['lumps'];
    rmProductId = json['rmProductId'];
    type = json['type'];
    quantity = json['quantity'];
    scrapFactor = json['scrapFactor'];
    standardQty = json['standardQty'];
    if (json['fgProductList'] != null) {
      fgProductList = <FGCompleteProductList>[];
      json['fgProductList'].forEach((v) {
        fgProductList!.add(FGCompleteProductList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['lumps'] = lumps;
    data['rmProductId'] = rmProductId;
    data['type'] = type;
    data['quantity'] = quantity;
    data['scrapFactor'] = scrapFactor;
    data['standardQty'] = standardQty;
    if (fgProductList != null) {
      data['fgProductList'] = fgProductList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ScrapDetailsLocal {
  String? productId;
  String? locationSeqId;
  String? quantity;
  String? workEffortId;

  ScrapDetailsLocal({
    this.productId,
    this.locationSeqId,
    this.quantity,
    this.workEffortId,
  });
  ScrapDetailsLocal.fromJson(Map<String, dynamic> json) {
    productId = json['productId'];
    locationSeqId = json['locationSeqId'];
    quantity = json['quantity'];
    workEffortId = json['workEffortId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['productId'] = productId;
    data['locationSeqId'] = locationSeqId;
    data['quantity'] = quantity;
    data['workEffortId'] = workEffortId;
    return data;
  }
}

class FGCompleteProductList {
  String? fgProductId;
  String? fgGrindedStdQty;
  String? fgQuantity;
  String? productIdInvType;
  String? fgScrapFactor;
  String? workEffortParentId;
  String? workEffortChildId;
  String? fgRejectedQty;

  FGCompleteProductList(
      {this.fgProductId,
      this.fgGrindedStdQty,
      this.fgQuantity,
      this.productIdInvType,
      this.fgScrapFactor,
      this.workEffortParentId,
      this.workEffortChildId,
      this.fgRejectedQty});
  FGCompleteProductList.fromJson(Map<String, dynamic> json) {
    fgProductId = json['fgProductId'];
    fgGrindedStdQty = json['fgGrindedStdQty'];
    fgScrapFactor = json['fgScrapFactor'];
    fgQuantity = json['fgQuantity'];
    productIdInvType = json["productIdInvType"];
    workEffortParentId = json['workEffortParentId'];
    workEffortChildId = json['workEffortChildId'];
    fgRejectedQty = json['fgRejectedQty'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['fgProductId'] = fgProductId;
    data['fgGrindedStdQty'] = fgGrindedStdQty;
    data['fgScrapFactor'] = fgScrapFactor;
    data['fgQuantity'] = fgQuantity;
    data['productIdInvType'] = productIdInvType;
    data['workEffortParentId'] = workEffortParentId;
    data['workEffortChildId'] = workEffortChildId;
    data['fgRejectedQty'] = fgRejectedQty;
    return data;
  }
}

class FGRemoveList {
  String? fgProductId;
  String? workEffortParentId;
  String? workEffortChildId;

  FGRemoveList(
      {this.fgProductId, this.workEffortParentId, this.workEffortChildId});
  FGRemoveList.fromJson(Map<String, dynamic> json) {
    fgProductId = json['fgProductId'];
    workEffortParentId = json['workEffortParentId'];
    workEffortChildId = json['workEffortChildId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['fgProductId'] = fgProductId;
    data['workEffortParentId'] = workEffortParentId;
    data['workEffortChildId'] = workEffortChildId;
    return data;
  }
}
