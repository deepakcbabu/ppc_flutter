class ShiftDropdownResponseData {
  List<ShiftDetails>? shiftDetails;

  ShiftDropdownResponseData({this.shiftDetails});

  ShiftDropdownResponseData.fromJson(Map<String, dynamic> json) {
    if (json['shiftDetails'] != null) {
      shiftDetails = <ShiftDetails>[];
      json['shiftDetails'].forEach((v) {
        shiftDetails!.add(ShiftDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (shiftDetails != null) {
      data['shiftDetails'] = shiftDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ShiftDetails {
  String? shiftId;
  String? description;
  String? startTime;
  String? endTime;

  ShiftDetails({this.shiftId, this.description, this.startTime, this.endTime});

  ShiftDetails.fromJson(Map<String, dynamic> json) {
    shiftId = json['shiftId'];
    description = json['description'];
    startTime = json['startTime'];
    endTime = json['endTime'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['shiftId'] = shiftId;
    data['description'] = description;
    data['startTime'] = startTime;
    data['endTime'] = endTime;
    return data;
  }
}
