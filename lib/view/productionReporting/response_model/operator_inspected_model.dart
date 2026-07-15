// ignore_for_file: prefer_collection_literals

class OperatorInspectedResponseData {
  List<QaList>? qaList;
  List<WorkerList>? workerList;

  OperatorInspectedResponseData({this.qaList, this.workerList});

  OperatorInspectedResponseData.fromJson(Map<String, dynamic> json) {
    if (json['qaList'] != null) {
      qaList = <QaList>[];
      json['qaList'].forEach((v) {
        qaList!.add(QaList.fromJson(v));
      });
    }
    if (json['workerList'] != null) {
      workerList = <WorkerList>[];
      json['workerList'].forEach((v) {
        workerList!.add(WorkerList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (qaList != null) {
      data['qaList'] = qaList!.map((v) => v.toJson()).toList();
    }
    if (workerList != null) {
      data['workerList'] = workerList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class QaList {
  String? partyName;
  String? partyId;

  QaList({this.partyName, this.partyId});

  QaList.fromJson(Map<String, dynamic> json) {
    partyName = json['partyName'];
    partyId = json['partyId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['partyName'] = partyName;
    data['partyId'] = partyId;
    return data;
  }
}

class WorkerList {
  String? partyName;
  String? partyId;

  WorkerList({this.partyName, this.partyId});

  WorkerList.fromJson(Map<String, dynamic> json) {
    partyName = json['partyName'];
    partyId = json['partyId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['partyName'] = partyName;
    data['partyId'] = partyId;
    return data;
  }
}
