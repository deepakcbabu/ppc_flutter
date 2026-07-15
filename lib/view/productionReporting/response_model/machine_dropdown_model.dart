// ignore_for_file: prefer_collection_literals

class MachineNumberDropDownResponse {
  List<MachineNumberDetails>? machineNumberDetails;

  MachineNumberDropDownResponse({this.machineNumberDetails});

  MachineNumberDropDownResponse.fromJson(Map<String, dynamic> json) {
    if (json['machineNumberDetails'] != null) {
      machineNumberDetails = <MachineNumberDetails>[];
      json['machineNumberDetails'].forEach((v) {
        machineNumberDetails!.add(MachineNumberDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (machineNumberDetails != null) {
      data['machineNumberDetails'] =
          machineNumberDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MachineNumberDetails {
  String? workEffortId;
  String? description;

  MachineNumberDetails({this.workEffortId, this.description});

  MachineNumberDetails.fromJson(Map<String, dynamic> json) {
    workEffortId = json['workEffortId'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['workEffortId'] = workEffortId;
    data['description'] = description;
    return data;
  }
}
