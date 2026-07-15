// ignore_for_file: prefer_collection_literals

class ReWorkReasonResponseData {
  List<ReworkLocation>? reworkLocation;
  List<ReworkReason>? reworkReason;

  ReWorkReasonResponseData({this.reworkLocation, this.reworkReason});

  ReWorkReasonResponseData.fromJson(Map<String, dynamic> json) {
    if (json['reworkLocation'] != null) {
      reworkLocation = <ReworkLocation>[];
      json['reworkLocation'].forEach((v) {
        reworkLocation!.add(ReworkLocation.fromJson(v));
      });
    }
    if (json['reworkReason'] != null) {
      reworkReason = <ReworkReason>[];
      json['reworkReason'].forEach((v) {
        reworkReason!.add(ReworkReason.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (reworkLocation != null) {
      data['reworkLocation'] =
          reworkLocation!.map((v) => v.toJson()).toList();
    }
    if (reworkReason != null) {
      data['reworkReason'] = reworkReason!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ReworkLocation {
  String? areaId;
  String? locationSeqId;

  ReworkLocation({this.areaId, this.locationSeqId});

  ReworkLocation.fromJson(Map<String, dynamic> json) {
    areaId = json['areaId'];
    locationSeqId = json['locationSeqId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['areaId'] = areaId;
    data['locationSeqId'] = locationSeqId;
    return data;
  }
}

class ReworkReason {
  String? enumId;
  String? description;

  ReworkReason({this.enumId, this.description});

  ReworkReason.fromJson(Map<String, dynamic> json) {
    enumId = json['enumId'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['enumId'] = enumId;
    data['description'] = description;
    return data;
  }
}