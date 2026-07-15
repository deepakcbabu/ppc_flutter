// ignore_for_file: prefer_collection_literals

class ProductDropDownResponseData {
  List<ProductDetails>? productDetails;

  ProductDropDownResponseData({this.productDetails});

  ProductDropDownResponseData.fromJson(Map<String, dynamic> json) {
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
  String? grossWt;
  String? netWt;
  String? isDefault;
  String? productName;
  String? unitWeight;
  String? acceptedUom;
  String? rejectedUom;

  ProductDetails(
      {this.productId,
      this.grossWt,
      this.netWt,
      this.isDefault,
      this.productName,
      this.unitWeight,
      this.acceptedUom,
      this.rejectedUom});

  ProductDetails.fromJson(Map<String, dynamic> json) {
    productId = json['productId'];
    grossWt = json['grossWt'];
    netWt = json['netWt'];
    isDefault = json['isDefault'];
    productName = json['productName'];
    unitWeight = json['unitWeight'];
    acceptedUom = json['acceptedUom'];
    rejectedUom = json['rejectedUom'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['productId'] = productId;
    data['grossWt'] = grossWt;
    data['netWt'] = netWt;
    data['isDefault'] = isDefault;
    data['productName'] = productName;
    data['unitWeight'] = unitWeight;
    data['acceptedUom'] = acceptedUom;
    data['rejectedUom'] = rejectedUom;
    return data;
  }
}
