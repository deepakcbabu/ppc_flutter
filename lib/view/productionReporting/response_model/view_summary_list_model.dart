// ignore_for_file: prefer_collection_literals

class ViewSummaryListResponseData {
  SummaryList? summaryList;

  ViewSummaryListResponseData({this.summaryList});

  ViewSummaryListResponseData.fromJson(Map<String, dynamic> json) {
    summaryList = json['summaryList'] != null
        ? SummaryList.fromJson(json['summaryList'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (summaryList != null) {
      data['summaryList'] = summaryList!.toJson();
    }
    return data;
  }
}

class SummaryList {
  String? totalInput;
  String? totalOutput;
  String? totalRejection;
  String? difference;
  String? differentialRatio;
  String? wastagePercentage;
  String? remarks;
  SummaryList(
      {this.totalInput,
      this.totalOutput,
      this.totalRejection,
      this.difference,
      this.differentialRatio,
      this.wastagePercentage,
      this.remarks});

  SummaryList.fromJson(Map<String, dynamic> json) {
    totalInput = json['totalInput'];
    totalOutput = json['totalOutput'];
    totalRejection = json['totalRejection'];
    difference = json['difference'];
    differentialRatio = json['differentialRatio'];
    wastagePercentage = json['wastagePercentage'];
    remarks = json['remarks'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['totalInput'] = totalInput;
    data['totalOutput'] = totalOutput;
    data['totalRejection'] = totalRejection;
    data['difference'] = difference;
    data['differentialRatio'] = differentialRatio;
    data['wastagePercentage'] = wastagePercentage;
    data['remarks'] = remarks;
    return data;
  }
}
