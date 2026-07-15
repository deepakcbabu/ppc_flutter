// ignore_for_file: unnecessary_new, prefer_collection_literals

import 'package:flutter/material.dart';

class TransferGetDetails {
  List<TransferProductList>? transferProductList;
  int? transferProductListSize;

  TransferGetDetails({this.transferProductList, this.transferProductListSize});

  TransferGetDetails.fromJson(Map<String, dynamic> json) {
    if (json['transferProductList'] != null) {
      transferProductList = <TransferProductList>[];
      json['transferProductList'].forEach((v) {
        transferProductList!.add(TransferProductList.fromJson(v));
      });
    }
    transferProductListSize = json["transferProductListSize"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (transferProductList != null) {
      data['transferProductList'] =
          transferProductList!.map((v) => v.toJson()).toList();
    }
    data['transferProductListSize'] = transferProductListSize;
    return data;
  }
}

class TransferProductList {
  String? lotNo;
  String? productId;
  String? productName;
  String? fromFacility;
  String? fromLocation;
  String? qoh;
  String? qtyValue;
  String? inventoryItemId;
  bool? checkoutlist = false;
  TextEditingController qtyController = TextEditingController();
  bool? isSelected = false;
  // bool isSelected = false;

  TransferProductList({
    this.lotNo,
    this.productId,
    this.productName,
    this.fromFacility,
    this.fromLocation,
    this.qoh,
    this.inventoryItemId,
    this.qtyValue,
    this.checkoutlist = false,
  });

  TransferProductList.fromJson(Map<String, dynamic> json) {
    lotNo = json['lotNo'];
    productId = json['productId'];
    productName = json['productName'];
    fromFacility = json['fromFacility'];
    fromLocation = json['fromLocation'];
    qoh = json['qoh'];
    qtyValue = json['qoh'];
    // qtyController = TextEditingController(text: json['qoh'].toString());
    inventoryItemId = json['inventoryItemId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lotNo'] = lotNo;
    data['productId'] = productId;
    data['productName'] = productName;
    data['fromFacility'] = fromFacility;
    data['fromLocation'] = fromLocation;
    data['qoh'] = qoh;
    data['inventoryItemId'] = inventoryItemId;
    return data;
  }
}
