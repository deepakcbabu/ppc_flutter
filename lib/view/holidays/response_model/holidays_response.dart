class HolidaysResponse {
  List<HolidayItem>? holidaysList;

  HolidaysResponse({this.holidaysList});

  HolidaysResponse.fromJson(Map<String, dynamic> json) {
    final data =
        json["ApiResponse"]?["ApiResponseData"] ?? json["ApiResponseData"] ?? json;
    final rawList = data is Map ? data["holidaysList"] : null;

    if (rawList is List) {
      holidaysList = [];
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          holidaysList!.add(HolidayItem.fromJson(item));
        } else if (item is Map) {
          holidaysList!.add(HolidayItem.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
  }
}

class HolidayItem {
  String? holidayId;
  String? holidayDate;
  String? reason;

  HolidayItem({
    this.holidayId,
    this.holidayDate,
    this.reason,
  });

  HolidayItem.fromJson(Map<String, dynamic> json) {
    holidayId = json["holidayId"]?.toString();
    holidayDate = json["holidayDate"]?.toString();
    reason = json["reason"]?.toString();
  }
}
