class ScheduleListResponse {
  List<PartSchedule>? scheduleList;

  ScheduleListResponse({this.scheduleList});

  ScheduleListResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json["partScheduleList"] ??
        json["scheduleList"] ??
        json["partSchedule"] ??
        json["partSchedules"];

    if (rawList is List) {
      scheduleList = <PartSchedule>[];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          scheduleList!.add(PartSchedule.fromJson(item));
        } else if (item is Map) {
          scheduleList!.add(
            PartSchedule.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
  }
}

class PartSchedule {
  String? partCode;
  String? partDescription;
  int? quantity;

  PartSchedule({this.partCode, this.partDescription, this.quantity});

  PartSchedule.fromJson(Map<String, dynamic> json) {
    partCode = json["partCode"]?.toString();
    partDescription = json["partDescription"]?.toString();
    quantity = json["quantity"] is int
        ? json["quantity"] as int
        : int.tryParse(json["quantity"]?.toString() ?? "");
  }
}
