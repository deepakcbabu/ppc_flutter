// ignore_for_file: prefer_collection_literals

class SearchApiProductionResponseData {
  List<ProductionReportingList>? productionReportingList;
  int? totalCount;

  SearchApiProductionResponseData(
      {this.productionReportingList, this.totalCount});

  SearchApiProductionResponseData.fromJson(Map<String, dynamic> json) {
    if (json['productionReportingList'] != null) {
      productionReportingList = <ProductionReportingList>[];
      json['productionReportingList'].forEach((v) {
        productionReportingList!.add(ProductionReportingList.fromJson(v));
      });
    }
    totalCount = json['totalCount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (productionReportingList != null) {
      data['productionReportingList'] =
          productionReportingList!.map((v) => v.toJson()).toList();
    }
    data['totalCount'] = totalCount;
    return data;
  }
}

class ProductionReportingList {
  String? serialNumber;
  String? workEffortId;
  String? workCenterId;
  String? productionRunGroupId;
  String? date;
  String? workCenterName;
  String? facilityId;
  String? facilityName;
  String? statusId;
  String? statusDesc;
  String? shiftId;
  String? shiftDesc;

  ProductionReportingList(
      {this.serialNumber,
      this.workEffortId,
      this.workCenterId,
      this.productionRunGroupId,
      this.date,
      this.workCenterName,
      this.facilityId,
      this.facilityName,
      this.statusId,
      this.statusDesc,
      this.shiftId,
      this.shiftDesc});

  ProductionReportingList.fromJson(Map<String, dynamic> json) {
    serialNumber = json['serialNumber'];
    workEffortId = json['workEffortId'];
    workCenterId = json['workCenterId'];
    productionRunGroupId = json['productionRunGroupId'];
    date = json['date'];
    workCenterName = json['workCenterName'];
    facilityId = json['facilityId'];
    facilityName = json['facilityName'];
    statusId = json['statusId'];
    statusDesc = json['statusDesc'];
    shiftId = json['shiftId'];
    shiftDesc = json['shiftDesc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['serialNumber'] = serialNumber;
    data['workEffortId'] = workEffortId;
    data['workCenterId'] = workCenterId;
    data['productionRunGroupId'] = productionRunGroupId;
    data['date'] = date;
    data['workCenterName'] = workCenterName;
    data['facilityId'] = facilityId;
    data['facilityName'] = facilityName;
    data['statusId'] = statusId;
    data['statusDesc'] = statusDesc;
    data['shiftId'] = shiftId;
    data['shiftDesc'] = shiftDesc;
    return data;
  }
}
