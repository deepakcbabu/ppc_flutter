// ignore_for_file: prefer_collection_literals
import 'package:flutter/material.dart';

class GetBomDetailsResponseData {
  List<RmProducts>? rmProducts;
  List<ProductDetails>? productDetails;

  GetBomDetailsResponseData({this.rmProducts, this.productDetails});

  GetBomDetailsResponseData.fromJson(Map<String, dynamic> json) {
    // Case 1: API returns rmProducts
    if (json['rmProducts'] != null) {
      rmProducts = <RmProducts>[];
      json['rmProducts'].forEach((v) {
        rmProducts!.add(RmProducts.fromJson(v));
      });
    }

    // Case 2: API directly returns productDetails
    if (json['productDetails'] != null) {
      productDetails = <ProductDetails>[];
      json['productDetails'].forEach((v) {
        productDetails!.add(ProductDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();

    if (rmProducts != null) {
      data['rmProducts'] = rmProducts!.map((v) => v.toJson()).toList();
    }

    if (productDetails != null) {
      data['productDetails'] = productDetails!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class RmProducts {
  String? rmProductId;
  String? rmProductName;
  String? uomId;
  String? uomDesc;
  String? qoh;
  String? atp;
  String? stdQty;
  String? bomQty;
  List<ProductDetails>? productDetails;

  RmProducts(
      {this.rmProductId,
      this.rmProductName,
      this.uomId,
      this.uomDesc,
      this.qoh,
      this.atp,
      this.stdQty,
      this.productDetails});

  RmProducts.fromJson(Map<String, dynamic> json) {
    rmProductId = json['rmProductId'];
    rmProductName = json['rmProductName'];
    uomId = json['uomId'];
    uomDesc = json['uomDesc'];
    qoh = json['qoh'];
    atp = json['atp'];
    stdQty = json['stdQty'];
    if (json['productDetails'] != null) {
      productDetails = <ProductDetails>[];
      json['productDetails'].forEach((v) {
        productDetails!.add(ProductDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['rmProductId'] = rmProductId;
    data['rmProductName'] = rmProductName;
    data['uomId'] = uomId;
    data['uomDesc'] = uomDesc;
    data['qoh'] = qoh;
    data['atp'] = atp;
    data['stdQty'] = stdQty;
    if (productDetails != null) {
      data['productDetails'] = productDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ProductDetails {
  String? workEffortParentId;
  String? workEffortChildId;
  String? productId;
  String? machineNumber;
  String? routingId;
  String? productName;
  String? productIdTo;
  String? bomQty;
  dynamic quantityToProduce;
  String? stdQty;
  String? newStqQty;
  String? uom;
  String? lumpsQuantity;
  TextEditingController? actualQtyAllowed;
  TextEditingController scrapFactorTextField = TextEditingController();
  bool? checkBox = false;

  ProductDetails({
    this.workEffortParentId,
    this.workEffortChildId,
    this.productId,
    this.machineNumber,
    this.routingId,
    this.productName,
    this.productIdTo,
    this.bomQty,
    this.quantityToProduce,
    this.stdQty,
    this.lumpsQuantity,
    String? actualQtyAllowed,
    String? scrapFactorTextField,
    this.uom,
    this.checkBox,
  }) : actualQtyAllowed =
            TextEditingController(text: actualQtyAllowed ?? '0.0');

  ProductDetails.fromJson(Map<String, dynamic> json) {
    workEffortParentId = json['workEffortParentId'];
    workEffortChildId = json['workEffortChildId'];
    productId = json['productId'];
    machineNumber = json['machineNumber'];
    routingId = json['routingId'];
    productName = json['productName'];
    productIdTo = json['productIdTo'];
    bomQty = json['bomQty'];
    quantityToProduce = json['quantityToProduce'];
    stdQty = json['stdQty'];
    lumpsQuantity = json['lumpsQuantity'];
    uom = json['uom'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['workEffortParentId'] = workEffortParentId;
    data['workEffortChildId'] = workEffortChildId;
    data['productId'] = productId;
    data['machineNumber'] = machineNumber;
    data['routingId'] = routingId;
    data['productName'] = productName;
    data['productIdTo'] = productIdTo;
    data['bomQty'] = bomQty;
    data['quantityToProduce'] = quantityToProduce;
    data['stdQty'] = stdQty;
    data['lumpsQuantity'] = lumpsQuantity;
    data['uom'] = uom;
    return data;
  }
}
