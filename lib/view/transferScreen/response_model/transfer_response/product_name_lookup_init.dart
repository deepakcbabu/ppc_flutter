// ignore_for_file: no_leading_underscores_for_local_identifiers

class ProductLookupResponse {
  ProductLookupResponse({
    required this.productIdList,
    required this.productCategoryList,
    required this.productTypeList,
  });
  late final List<dynamic> productIdList;
  late final List<ProductCategoryList> productCategoryList;
  late final List<ProductTypeList> productTypeList;

  ProductLookupResponse.fromJson(Map<String, dynamic> json) {
    productIdList = List.castFrom<dynamic, dynamic>(json['productIdList']);
    productCategoryList = List.from(json['productCategoryList'])
        .map((e) => ProductCategoryList.fromJson(e))
        .toList();
    productTypeList = List.from(json['productTypeList'])
        .map((e) => ProductTypeList.fromJson(e))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['productIdList'] = productIdList;
    _data['productCategoryList'] =
        productCategoryList.map((e) => e.toJson()).toList();
    _data['productTypeList'] = productTypeList.map((e) => e.toJson()).toList();
    return _data;
  }
}

class ProductCategoryList {
  ProductCategoryList({
    required this.productCategoryId,
    required this.description,
  });
  late final String productCategoryId;
  late final String description;

  ProductCategoryList.fromJson(Map<String, dynamic> json) {
    productCategoryId = json['productCategoryId'] ?? "";
    description = json['description'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['productCategoryId'] = productCategoryId;
    _data['description'] = description;
    return _data;
  }
}

class ProductTypeList {
  ProductTypeList({
    required this.description,
    required this.productTypeId,
  });
  late final String description;
  late final String productTypeId;

  ProductTypeList.fromJson(Map<String, dynamic> json) {
    description = json['description'] ?? "";
    productTypeId = json['productTypeId'] ?? "";
  }

  Map<String, dynamic> toJson() {
    final _data = <String, dynamic>{};
    _data['description'] = description;
    _data['productTypeId'] = productTypeId;
    return _data;
  }
}
