// ignore_for_file: prefer_collection_literals

class ToolsResponseData {
  List<ToolList>? toolList;

  ToolsResponseData({this.toolList});

  ToolsResponseData.fromJson(Map<String, dynamic> json) {
    if (json['toolList'] != null) {
      toolList = <ToolList>[];
      json['toolList'].forEach((v) {
        toolList!.add(ToolList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (toolList != null) {
      data['toolList'] = toolList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ToolList {
  String? toolId;

  ToolList({this.toolId});

  ToolList.fromJson(Map<String, dynamic> json) {
    toolId = json['toolId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['toolId'] = toolId;
    return data;
  }
}
