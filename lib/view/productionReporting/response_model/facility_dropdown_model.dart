// ignore_for_file: prefer_collection_literals

class FacilityDropDownResponseData {
  List<FacilityList>? facilityList;
  FacilityDropDownResponseData({this.facilityList});
  FacilityDropDownResponseData.fromJson(Map<String, dynamic> json) {
    if (json['facilityList'] != null) {
      facilityList = <FacilityList>[];
      json['facilityList'].forEach((v) {
        facilityList!.add(FacilityList.fromJson(v));
      });
    }
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (facilityList != null) {
      data['facilityList'] = facilityList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FacilityList {
  String? facilityId;
  String? facilityName;
  FacilityList({this.facilityId, this.facilityName});
  FacilityList.fromJson(Map<String, dynamic> json) {
    facilityId = json['facilityId'];
    facilityName = json['facilityName'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['facilityId'] = facilityId;
    data['facilityName'] = facilityName;
    return data;
  }
}
