class MachineMappingInitResponse {
  List<OperationItem>? operationList;
  List<MachineItem>? machineList;
  List<PartCodeItem>? partCodeList;

  MachineMappingInitResponse({this.operationList, this.machineList, this.partCodeList});

  MachineMappingInitResponse.fromJson(Map<String, dynamic> json) {
    if (json['operationList'] != null) {
      operationList = <OperationItem>[];
      json['operationList'].forEach((v) => operationList!.add(OperationItem.fromJson(v)));
    }
    if (json['machineList'] != null) {
      machineList = <MachineItem>[];
      json['machineList'].forEach((v) => machineList!.add(MachineItem.fromJson(v)));
    }
    if (json['partCodeList'] != null) {
      partCodeList = <PartCodeItem>[];
      json['partCodeList'].forEach((v) => partCodeList!.add(PartCodeItem.fromJson(v)));
    }
  }
}

class OperationItem {
  String? workEffortId;
  String? workEffortName;
  OperationItem({this.workEffortId, this.workEffortName});
  OperationItem.fromJson(Map<String, dynamic> json) {
    workEffortId = json['workEffortId'];
    workEffortName = json['workEffortName'];
  }
}

class MachineItem {
  String? fixedAssetId;
  String? fixedAssetName;
  MachineItem({this.fixedAssetId, this.fixedAssetName});
  MachineItem.fromJson(Map<String, dynamic> json) {
    fixedAssetId = json['fixedAssetId'];
    fixedAssetName = json['fixedAssetName'];
  }
}

class PartCodeItem {
  String? productId;
  String? internalName;
  PartCodeItem({this.productId, this.internalName});
  PartCodeItem.fromJson(Map<String, dynamic> json) {
    productId = json['productId'];
    internalName = json['internalName'];
  }
}