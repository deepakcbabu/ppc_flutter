class TranferLocalTable {
  TranferLocalTable({
    required this.productId,
    required this.quantity,
    required this.qoh,
    required this.fromFacility,
    required this.fromLocation,
    required this.lotNo,
    this.isSelected,
  });

  final String? productId;
  final String? quantity;
  final String? qoh;
  final String? fromFacility;
  final String? fromLocation;
  final String? lotNo;
  bool? isSelected = false;

  factory TranferLocalTable.fromJson(Map<String, dynamic> json) {
    return TranferLocalTable(
        productId: json['productId'] ?? "",
        quantity: json['quantity'] ?? "0",
        qoh: json['qoh'] ?? "",
        fromFacility: json['fromFacility'] ?? "",
        fromLocation: json['fromLocation'] ?? "",
        lotNo: json['json'] ?? "");
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['productId'] = productId;
    data['quantity'] = quantity;
    data['qoh'] = qoh;
    data['fromFacility'] = fromFacility;
    data['fromLocation'] = fromLocation;
    data['lotNo'] = lotNo;
    return data;
  }
}
