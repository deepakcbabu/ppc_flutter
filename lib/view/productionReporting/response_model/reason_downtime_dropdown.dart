// ignore_for_file: prefer_collection_literals

class ReasonDownTimeDropDownResponse {
  List<DownTimeList>? downTimeList;

  ReasonDownTimeDropDownResponse({this.downTimeList});

  ReasonDownTimeDropDownResponse.fromJson(Map<String, dynamic> json) {
    if (json['downTimeList'] != null) {
      downTimeList = <DownTimeList>[];
      json['downTimeList'].forEach((v) {
        downTimeList!.add(DownTimeList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (downTimeList != null) {
      data['downTimeList'] = downTimeList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class DownTimeList {
  String? enumId;
  String? description;

  DownTimeList({this.enumId, this.description});

  DownTimeList.fromJson(Map<String, dynamic> json) {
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
