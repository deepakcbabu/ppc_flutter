// ignore_for_file: prefer_collection_literals, unnecessary_this, unnecessary_new

class TransferFacilityLocation {
  List<FacilityLocationList>? facilityLocationList;

  TransferFacilityLocation({this.facilityLocationList});

  TransferFacilityLocation.fromJson(Map<String, dynamic> json) {
    if (json['facilityLocationList'] != null) {
      facilityLocationList = <FacilityLocationList>[];
      json['facilityLocationList'].forEach((v) {
        facilityLocationList!.add(new FacilityLocationList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.facilityLocationList != null) {
      data['facilityLocationList'] =
          this.facilityLocationList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FacilityLocationList {
  String? locationSeqId;

  FacilityLocationList({this.locationSeqId});

  FacilityLocationList.fromJson(Map<String, dynamic> json) {
    locationSeqId = json['locationSeqId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['locationSeqId'] = this.locationSeqId;
    return data;
  }
}
