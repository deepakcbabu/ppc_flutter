// ignore_for_file: prefer_collection_literals

class CreateReportingReponseData {
  String? productionRunGroupId;
  List<ProductionRunIdList>? productionRunIdList;

  CreateReportingReponseData(
      {this.productionRunGroupId, this.productionRunIdList});

  CreateReportingReponseData.fromJson(Map<String, dynamic> json) {
    productionRunGroupId = json['productionRunGroupId'];
    if (json['productionRunIdList'] != null) {
      productionRunIdList = <ProductionRunIdList>[];
      json['productionRunIdList'].forEach((v) {
        productionRunIdList!.add(ProductionRunIdList.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['productionRunGroupId'] = productionRunGroupId;
    if (productionRunIdList != null) {
      data['productionRunIdList'] =
          productionRunIdList!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductionRunIdList {
  String? productionRunId;
  String? productId;

  ProductionRunIdList({this.productionRunId, this.productId});

  ProductionRunIdList.fromJson(Map<String, dynamic> json) {
    productionRunId = json['productionRunId'];
    productId = json['productId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['productionRunId'] = productionRunId;
    data['productId'] = productId;
    return data;
  }
}
