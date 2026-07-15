// ignore_for_file: no_leading_underscores_for_local_identifiers

class ApiResponseData {
  ApiResponseData({
    required this.responseMessage,
    required this.inventoryItemId,
    required this.transferId,
  });
  late final String responseMessage;
  late final String inventoryItemId;
  late final String transferId;

  ApiResponseData.fromJson(Map<String, dynamic> json) {
    responseMessage = json['responseMessage'];
    inventoryItemId = json['inventoryItemId'];
    transferId = json['transferId'];
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['responseMessage'] = responseMessage;
    _data['inventoryItemId'] = inventoryItemId;
    _data['transferId'] = transferId;
    return _data;
  }
}

class TransferList {
  TransferList({
    required this.transferHeader,
    required this.tranferItemList,
  });
  late final TransferHeader transferHeader;
  late final List<TranferItemList> tranferItemList;

  TransferList.fromJson(Map<String, dynamic> json) {
    transferHeader = TransferHeader.fromJson(json['transferHeader']);
    tranferItemList = List.from(json['tranferItemList'])
        .map((e) => TranferItemList.fromJson(e))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['transferHeader'] = transferHeader.toJson();
    _data['tranferItemList'] = tranferItemList.map((e) => e.toJson()).toList();
    return _data;
  }
}

class TransferHeader {
  TransferHeader({
    required this.facilityId,
    required this.moveToLocation,
  });
  final String facilityId;
  final String moveToLocation;

  factory TransferHeader.fromJson(Map<String, dynamic> json) {
    return TransferHeader(
      facilityId: json['facilityId'] ?? "",
      moveToLocation: json['moveToLocation'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['facilityId'] = facilityId;

    _data['moveToLocation'] = moveToLocation;
    return _data;
  }
}

class TranferItemList {
  TranferItemList({
    required this.productId,
    required this.quantity,
    required this.qoh,
    required this.fromFacility,
    required this.fromLocation,
    required this.lotNo,
  });
  final String? productId;
  final String? quantity;
  final String? qoh;
  final String? fromFacility;
  final String? fromLocation;
  final String? lotNo;

  factory TranferItemList.fromJson(Map<String, dynamic> json) {
    return TranferItemList(
      productId: json['productId'] ?? "",
      quantity: json['quantity'] ?? "",
      qoh: json['qoh'] ?? "",
      fromFacility: json['fromFacility'] ?? "",
      fromLocation: json['fromLocation'] ?? "",
      lotNo: json['lotNo'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['productId'] = productId;
    _data['quantity'] = quantity;
    _data['qoh'] = qoh;
    _data['fromFacility'] = fromFacility;
    _data['fromLocation'] = fromLocation;
    _data['lotNo'] = lotNo;
    return _data;
  }
}
