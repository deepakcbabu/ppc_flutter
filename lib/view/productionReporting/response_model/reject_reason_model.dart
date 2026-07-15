// ignore_for_file: prefer_collection_literals

class RejectionReasonResponseData {
  List<RejectionLocation>? rejectionLocation;
  List<RejectionReason>? rejectionReason;

  RejectionReasonResponseData({this.rejectionLocation, this.rejectionReason});

  RejectionReasonResponseData.fromJson(Map<String, dynamic> json) {
    if (json['rejectionLocation'] != null) {
      rejectionLocation = <RejectionLocation>[];
      json['rejectionLocation'].forEach((v) {
        rejectionLocation!.add(RejectionLocation.fromJson(v));
      });
    }
    if (json['rejectionReason'] != null) {
      rejectionReason = <RejectionReason>[];
      json['rejectionReason'].forEach((v) {
        rejectionReason!.add(RejectionReason.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (rejectionLocation != null) {
      data['rejectionLocation'] =
          rejectionLocation!.map((v) => v.toJson()).toList();
    }
    if (rejectionReason != null) {
      data['rejectionReason'] =
          rejectionReason!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class RejectionLocation {
  String? areaId;
  String? locationSeqId;

  RejectionLocation({this.areaId, this.locationSeqId});

  RejectionLocation.fromJson(Map<String, dynamic> json) {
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

class RejectionReason {
  String? enumId;
  String? description;

  RejectionReason({this.enumId, this.description});

  RejectionReason.fromJson(Map<String, dynamic> json) {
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