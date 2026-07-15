// ignore_for_file: prefer_collection_literals

import 'package:suja_flutter/view/productionReporting/response_model/get_scrap_details.dart';

class EditConsumptionReportingResponseData {
  String? productionRunGroupId;
  bool? isReGrinded;
  String? facilityId;
  String? totalScrap;
  String? statusId;
  String? statusDesc;
  List<ConsumptionProductList>? consumptionProductList;
  List<ScrapProductList>? scrapProductList;

  EditConsumptionReportingResponseData(
      {this.productionRunGroupId,
      this.isReGrinded,
      this.facilityId,
      this.totalScrap,
      this.statusId,
      this.statusDesc,
      this.consumptionProductList});

  EditConsumptionReportingResponseData.fromJson(Map<String, dynamic> json) {
    productionRunGroupId = json['productionRunGroupId'];
    isReGrinded = json['isReGrinded'];
    facilityId = json['facilityId'];
    totalScrap = json['totalScrap'];
    statusId = json['statusId'];
    statusDesc = json['statusDesc'];
    if (json['consumptionProductList'] != null) {
      consumptionProductList = <ConsumptionProductList>[];
      json['consumptionProductList'].forEach((v) {
        consumptionProductList!.add(ConsumptionProductList.fromJson(v));
      });
    }
    if (json['scrapProductList'] != null) {
      scrapProductList = <ScrapProductList>[];
      json['scrapProductList'].forEach((v) {
        scrapProductList!.add(ScrapProductList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['productionRunGroupId'] = productionRunGroupId;
    data['isReGrinded'] = isReGrinded;
    data['facilityId'] = facilityId;
    data['totalScrap'] = totalScrap;
    data['statusId'] = statusId;
    data['statusDesc'] = statusDesc;
    if (consumptionProductList != null) {
      data['consumptionProductList'] =
          consumptionProductList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ConsumptionProductList {
  String? rmProductId;
  String? rmProductName;
  bool? reGrindedMaterial;
  String? uomId;
  String? uomDesc;
  String? qoh;
  String? quantity;
  String? scrapFactor;
  String? stdQty;
  String? reGrindedStandardQuantity;
  String? lumps;
  List<FgProductList>? fgProductList;

  ConsumptionProductList(
      {this.rmProductId,
      this.rmProductName,
      this.reGrindedMaterial,
      this.uomId,
      this.uomDesc,
      this.qoh,
      this.quantity,
      this.scrapFactor,
      this.stdQty,
      this.reGrindedStandardQuantity,
      this.lumps,
      this.fgProductList});

  ConsumptionProductList.fromJson(Map<String, dynamic> json) {
    rmProductId = json['rmProductId'];
    rmProductName = json['rmProductName'];
    reGrindedMaterial = json['reGrindedMaterial'];
    uomId = json['uomId'];
    uomDesc = json['uomDesc'];
    qoh = json['qoh'];
    quantity = json['quantity'];
    scrapFactor = json['scrapFactor'];
    stdQty = json['stdQty'];
    reGrindedStandardQuantity = json['reGrindedStandardQuantity'];
    lumps = json['lumps'];
    if (json['fgProductList'] != null) {
      fgProductList = <FgProductList>[];
      json['fgProductList'].forEach((v) {
        fgProductList!.add(FgProductList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['rmProductId'] = rmProductId;
    data['rmProductName'] = rmProductName;
    data['reGrindedMaterial'] = reGrindedMaterial;
    data['uomId'] = uomId;
    data['uomDesc'] = uomDesc;
    data['qoh'] = qoh;
    data['quantity'] = quantity;
    data['scrapFactor'] = scrapFactor;
    data['stdQty'] = stdQty;
    data['lumps'] = lumps;
    data['reGrindedStandardQuantity'] = reGrindedStandardQuantity;
    if (fgProductList != null) {
      data['fgProductList'] = fgProductList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FgProductList {
  String? productId;
  String? fgQuantity;
  String? fgRejectedQty;
  String? inventoryItemTypeId;
  String? fgReGrindedStandardQuantity;
  String? workEffortParentId;
  String? workEffortChildId;
  String? machineNumber;
  String? routingId;
  String? productName;
  String? productIdTo;
  String? bomQty;
  String? quantityToProduce;
  String? stdQty;
  String? uom;
  String? fgScrapFactor;
  String? newStdQty;
  String? fgAcutalQuantity;

  FgProductList(
      {this.productId,
      this.fgQuantity,
      this.inventoryItemTypeId,
      this.fgReGrindedStandardQuantity,
      this.fgRejectedQty,
      this.workEffortParentId,
      this.workEffortChildId,
      this.machineNumber,
      this.routingId,
      this.productName,
      this.productIdTo,
      this.bomQty,
      this.quantityToProduce,
      this.stdQty,
      this.uom,
      this.fgScrapFactor,
      this.newStdQty,
      this.fgAcutalQuantity});

  FgProductList.fromJson(Map<String, dynamic> json) {
    productId = json['productId'];
    fgQuantity = json['fgQuantity'];
    fgReGrindedStandardQuantity = json['fgReGrindedStandardQuantity'];
    inventoryItemTypeId = json['inventoryItemTypeId'];
    fgRejectedQty = json['fgRejectedQty'];
    workEffortParentId = json['workEffortParentId'];
    workEffortChildId = json['workEffortChildId'];
    machineNumber = json['machineNumber'];
    routingId = json['routingId'];
    productName = json['productName'];
    productIdTo = json['productIdTo'];
    bomQty = json['bomQty'];
    quantityToProduce = json['quantityToProduce'];
    stdQty = json['stdQty'];
    uom = json['uom'];
    fgScrapFactor = json['fgScrapFactor'];
    newStdQty = json['newStdQty'];
    fgAcutalQuantity = json['fgAcutalQuantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['productId'] = productId;
    data['fgQuantity'] = fgQuantity;
    data['fgReGrindedStandardQuantity'] = fgReGrindedStandardQuantity;
    data['inventoryItemTypeId'] = inventoryItemTypeId;
    data['fgRejectedQty'] = fgRejectedQty;
    data['workEffortParentId'] = workEffortParentId;
    data['workEffortChildId'] = workEffortChildId;
    data['machineNumber'] = machineNumber;
    data['routingId'] = routingId;
    data['productName'] = productName;
    data['productIdTo'] = productIdTo;
    data['bomQty'] = bomQty;
    data['quantityToProduce'] = quantityToProduce;
    data['stdQty'] = stdQty;
    data['uom'] = uom;
    data['fgScrapFactor'] = fgScrapFactor;
    data['newStdQty'] = newStdQty;
    data['fgAcutalQuantity'] = fgAcutalQuantity;
    return data;
  }
}

class ScrapProductList {
  List<LocationList> locationList; // Always non-null
  String? workEffortId;
  String? machineId;
  String? productId;
  String? netWt;
  String? uomDesc;
  String? unitCost;
  String? scrapProductName;
  String? uomId;
  String? scrapProductId;
  String? grossWt;
  String? machineName;
  String? locationDesc;
  String? locationSeqId;
  String? acceptedQty;
  String? reworkQty;
  String? totalQty;
  String? totalScrapQty;

  ScrapProductList({
    List<LocationList>? locationList,
    this.workEffortId,
    this.machineId,
    this.productId,
    this.netWt,
    this.uomDesc,
    this.unitCost,
    this.scrapProductName,
    this.uomId,
    this.scrapProductId,
    this.grossWt,
    this.acceptedQty,
    this.reworkQty,
    this.totalQty,
    this.locationDesc,
    this.locationSeqId,
    this.machineName,
  }) : locationList = locationList ?? [];

  ScrapProductList.fromJson(Map<String, dynamic> json)
      : locationList = (json['locationList'] as List?)
                ?.map((v) => LocationList.fromJson(v))
                .toList() ??
            [] {
    workEffortId = json['workEffortId'];
    machineId = json['machineId'];
    productId = json['productId'];
    netWt = json['netWt'];
    uomDesc = json['uomDesc'];
    unitCost = json['unitCost'];
    scrapProductName = json['scrapProductName'];
    uomId = json['uomId'];
    scrapProductId = json['scrapProductId'];
    grossWt = json['grossWt'];
    acceptedQty = json['acceptedQty'];
    reworkQty = json['reworkQty'];
    locationDesc = json['locationDesc'];
    locationSeqId = json['locationSeqId'];
    totalQty = json['totalQty'];
    machineName = json['machineName'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['locationList'] = locationList.map((v) => v.toJson()).toList();
    data['workEffortId'] = workEffortId;
    data['machineId'] = machineId;
    data['productId'] = productId;
    data['locationDesc'] = locationDesc;
    data['locationSeqId'] = locationSeqId;
    data['netWt'] = netWt;
    data['uomDesc'] = uomDesc;
    data['unitCost'] = unitCost;
    data['scrapProductName'] = scrapProductName;
    data['uomId'] = uomId;
    data['scrapProductId'] = scrapProductId;
    data['grossWt'] = grossWt;
    data['acceptedQty'] = acceptedQty;
    data['reworkQty'] = reworkQty;
    data['totalQty'] = totalQty;
    data['machineName'] = machineName;
    return data;
  }
}
