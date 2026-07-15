// ignore_for_file: unnecessary_this, unnecessary_new, prefer_collection_literals, no_leading_underscores_for_local_identifiers

class TransferInit {
  List<ToFacilityList>? toFacilityList;
  List<FromFacilityList>? fromFacilityList;

  TransferInit({required this.toFacilityList, required this.fromFacilityList});

  TransferInit.fromJson(Map<String, dynamic> json) {
    if (json['toFacilityList'] != null) {
      toFacilityList = <ToFacilityList>[];
      json['toFacilityList'].forEach((v) {
        toFacilityList!.add(new ToFacilityList.fromJson(v));
      });
    }
    if (json['fromFacilityList'] != null) {
      fromFacilityList = <FromFacilityList>[];
      json['fromFacilityList'].forEach((v) {
        fromFacilityList!.add(new FromFacilityList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (this.toFacilityList != null) {
      data['toFacilityList'] =
          this.toFacilityList!.map((v) => v.toJson()).toList();
    }
    if (this.fromFacilityList != null) {
      data['fromFacilityList'] =
          this.fromFacilityList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class FromFacilityList {
  FromFacilityList({
    required this.facilityId,
    required this.facilityName,
  });
  late final String facilityId;
  late final String facilityName;

  FromFacilityList.fromJson(Map<String, dynamic> json) {
    facilityId = json['facilityId'];
    facilityName = json['facilityName'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['facilityId'] = facilityId;
    _data['facilityName'] = facilityName;
    return _data;
  }
}

class ToFacilityList {
  String? facilityId;
  String? facilityName;

  ToFacilityList({this.facilityId, this.facilityName});

  ToFacilityList.fromJson(Map<String, dynamic> json) {
    facilityId = json['facilityId'];
    facilityName = json['facilityName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['facilityId'] = this.facilityId;
    data['facilityName'] = this.facilityName;
    return data;
  }
}
