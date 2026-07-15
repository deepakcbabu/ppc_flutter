// ignore_for_file: prefer_collection_literals

class ProductConsumptionDropdownResponsedata {
  List<ProductDetails>? productDetails;

  ProductConsumptionDropdownResponsedata({this.productDetails});

  ProductConsumptionDropdownResponsedata.fromJson(Map<String, dynamic> json) {
    if (json['productDetails'] != null) {
      productDetails = <ProductDetails>[];
      json['productDetails'].forEach((v) {
        productDetails!.add(ProductDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    if (productDetails != null) {
      data['productDetails'] = productDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductDetails {
  String? productId;
  String? reGrindedMaterial;
  String? productName;
  String? uomId;
  String? qoh;
  String? atp;
  String? uomDesc;

  ProductDetails(
      {this.productId, this.reGrindedMaterial, this.productName, this.uomId, this.qoh, this.atp, this.uomDesc});

  ProductDetails.fromJson(Map<String, dynamic> json) {
    productId = json['productId'];
    reGrindedMaterial = json['reGrindedMaterial'];
    productName = json['productName'];
    uomId = json['uomId'];
    qoh = json['qoh'];
    atp = json['atp'];
    uomDesc = json['uomDesc'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['productId'] = productId;
    data['reGrindedMaterial'] = reGrindedMaterial;
    data['productName'] = productName;
    data['uomId'] = uomId;
    data['qoh'] = qoh;
    data['atp'] = atp;
    data['uomDesc'] = uomDesc;
    return data;
  }
}
