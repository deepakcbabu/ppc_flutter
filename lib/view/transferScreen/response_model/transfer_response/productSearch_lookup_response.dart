// ignore_for_file: prefer_collection_literals, no_leading_underscores_for_local_identifiers, file_names

class SearchProductIdLookupResponse {
  SearchProductIdLookupResponse({
    required this.productIdList,
  });
  late final List<ProductIdList> productIdList;

  SearchProductIdLookupResponse.fromJson(Map<String, dynamic> json) {
    productIdList = List.from(json['productIdList'])
        .map((e) => ProductIdList.fromJson(e))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['productIdList'] = productIdList.map((e) => e.toJson()).toList();
    return _data;
  }
}

class ProductIdList {
  String? internalName;
  String? productId;
  String? productTypeId;
  String? prodTypeDesc;
  String? prodCategopryDesc;

  ProductIdList(
      {this.internalName,
      this.productId,
      this.productTypeId,
      this.prodTypeDesc,
      this.prodCategopryDesc});

  ProductIdList.fromJson(Map<String, dynamic> json) {
    internalName = json['internalName'];
    productId = json['productId'];
    productTypeId = json['productTypeId'];
    prodTypeDesc = json['prodTypeDesc'];
    prodCategopryDesc = json['prodCategopryDesc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['internalName'] = internalName;
    data['productId'] = productId;
    data['productTypeId'] = productTypeId;
    data['prodTypeDesc'] = prodTypeDesc;
    data['prodCategopryDesc'] = prodCategopryDesc;
    return data;
  }
}
