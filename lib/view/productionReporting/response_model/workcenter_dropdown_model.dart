// ignore_for_file: prefer_collection_literals

class WorkcenterDropdownResponseData {
  List<WorkCenterList>? workCenterList;

  WorkcenterDropdownResponseData({this.workCenterList});

  WorkcenterDropdownResponseData.fromJson(Map<String, dynamic> json) {
    if (json['workCenterList'] != null) {
      workCenterList = <WorkCenterList>[];
      json['workCenterList'].forEach((v) {
        workCenterList!.add(WorkCenterList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (workCenterList != null) {
      data['workCenterList'] = workCenterList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class WorkCenterList {
  String? workCenterId;
  String? workCenterDescription;

  WorkCenterList({this.workCenterId, this.workCenterDescription});

  WorkCenterList.fromJson(Map<String, dynamic> json) {
    workCenterId = json['workCenterId'];
    workCenterDescription = json['workCenterDescription'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['workCenterId'] = workCenterId;
    data['workCenterDescription'] = workCenterDescription;
    return data;
  }
}
