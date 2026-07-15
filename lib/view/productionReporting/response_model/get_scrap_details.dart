// ignore_for_file: prefer_collection_literals

class ScrapDetailsResponseData {
  List<ScrapDetails>? scrapDetails;

  ScrapDetailsResponseData({this.scrapDetails});

  ScrapDetailsResponseData.fromJson(Map<String, dynamic> json) {
    if (json['scrapDetails'] != null) {
      scrapDetails = <ScrapDetails>[];
      json['scrapDetails'].forEach((v) {
        scrapDetails!.add(ScrapDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (scrapDetails != null) {
      data['scrapDetails'] = scrapDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ScrapDetails {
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
  String? locationId;
  String? acceptedQty;
  String? reworkQty;
  String? totalQty;
  String? totalScrapQty;
  bool? checkBox = false;

  ScrapDetails(
      {List<LocationList>? locationList,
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
      this.machineName,
      this.locationDesc,
      this.locationId,
      this.totalScrapQty,
      this.checkBox})
      : locationList = locationList ?? [];

  ScrapDetails.fromJson(Map<String, dynamic> json)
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
    totalQty = json['totalQty'];
    machineName = json['machineName'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['locationList'] = locationList.map((v) => v.toJson()).toList();
    data['workEffortId'] = workEffortId;
    data['machineId'] = machineId;
    data['productId'] = productId;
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

class LocationList {
  String? areaId;
  String? locationSeqId;

  LocationList({this.areaId, this.locationSeqId});

  LocationList.fromJson(Map<String, dynamic> json) {
    areaId = json['areaId'];
    locationSeqId = json['locationSeqId'];
  }

  Map<String, dynamic> toJson() {
    return {
      'areaId': areaId,
      'locationSeqId': locationSeqId,
    };
  }
}
