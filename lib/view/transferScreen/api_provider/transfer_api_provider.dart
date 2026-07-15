// ignore_for_file: avoid_print, unnecessary_null_comparison, prefer_final_fields, prefer_interpolation_to_compose_strings, library_prefixes, use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suja_flutter/common_responsive/responsive.dart';
import 'package:suja_flutter/common_themes/XmpButton.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import 'package:suja_flutter/common_themes/xmp_textfield.dart';
import 'package:suja_flutter/common_widgets/xmp_dropdown.dart';
import 'package:suja_flutter/utils/common_function.dart';
import 'package:suja_flutter/utils/common_text_style.dart';
import 'package:suja_flutter/utils/constrants.dart';
import 'package:suja_flutter/view/transferScreen/response_model/transfer_response/inbuilt.dart';
import 'package:suja_flutter/view/transferScreen/response_model/transfer_response/productSearch_lookup_response.dart';
import 'package:suja_flutter/view/transferScreen/response_model/transfer_response/product_name_lookup_init.dart';
import 'package:suja_flutter/view/transferScreen/response_model/transfer_response/transfer_facility_location_response.dart';
import 'package:suja_flutter/view/transferScreen/response_model/transfer_response/transfer_get_details_response.dart';
import 'package:suja_flutter/view/transferScreen/response_model/transfer_response/transfer_init_response.dart';
import 'package:suja_flutter/view/transferScreen/response_model/transfer_response/transfer_submit_response.dart';
import 'package:provider/provider.dart';
import '/common_constants/api_keys.dart';
import '../../../common_config/enum.dart';
import '../../../common_constants/endpoints.dart';
import '../../../common_constants/txn_ids.dart';
import '../../../common_model/ApiError.dart';
import '../../../common_network/api_service.dart';
// import "package:universal_html/html.dart" as HTML;

class TransferScreenProvider extends ChangeNotifier {
  TextEditingController transferdateController = TextEditingController();
  TextEditingController productionIdMainController =
      TextEditingController(text: "");
  TextEditingController productNameController = TextEditingController();
  TextEditingController finishedGoodsController = TextEditingController();
  TextEditingController productIdController = TextEditingController();

  bool bannerError = false;
  bool popUpError = false;
  bool isSuccess = false;
  bool isFailure = false;
  String bannerErrorText = "";
  String bannerErrorSubText = "";
  bool? isPageVisible = false;
  bool? isChecked = false;
  // bool? isChecked2 = false;
  bool? hideTable = false;

  bool? showDataTable = false;
  String finalCategoryValue = "--Select--";
  String finalTypeValue = "--Select--";
  String finaltypeId = "";

  //From Facility
  List<FromFacilityList> fromFacilityList = [];
  List<String> fromFacilityDropDown = [];
  String? finalFromFacility;
  String? sendFacilityValue;

  //To Facility
  List<ToFacilityList> toFacilityList = [];
  List<String> toFacilityDropdown = [];
  String? finalToFacility;
  String? sendToFacilityValue;

  // Get Details
  List<TransferProductList> transferProductList = [];
  List<TransferProductList> transferLocalList = [];

  // From Location
  List<FacilityLocationList> fromLocationList = [];
  List<String> fromLocationDropdown = [];
  String? finalFromLocation;
  String? productId = '';

  // To Location
  List<FacilityLocationList> toLocationList = [];
  List<String> toLocationDropdown = [];
  String? finalToLocation;

  //Local Data Section

  ProductLookupResponse? productLookapiResponse;
  List<ProductCategoryList> productCategoryListinit = [];
  List<ProductTypeList> productTypeListinit = [];
  String? finalproductLookupCategoryValue = "";

  //Search Pop-up
  SearchProductIdLookupResponse? createInsproductApiResponse;
  List<ProductIdList>? createInsproductIdListData = [];

  //show error message variabels
  //show error message variabels
  bool showMsgInMain = false;
  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  String? msgText;
  showMessage(MSG_TYPE type, String msg) async {
    showMsgInMain = true;
    msgText = msg;
    msgType = type;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 10));
    showMsgInMain = false;
    notifyListeners();
  }

  removeMessage() {
    showMsgInMain = false;
    notifyListeners();
  }

  void selecttransferRun(TransferProductList prodRun) {
    transferLocalList.add(prodRun);
    notifyListeners();
  }

  void deselecttransferRun(TransferProductList prodRun) {
    transferLocalList.remove(prodRun);
    notifyListeners();
  }

  //Get From Facility Dropdown

  Future<void> getFromFacilityDropDown(BuildContext context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.transferFromFacility,
          mandParams: {},
          addParams: {});
      final response = TransferInit.fromJson(res);
      fromFacilityList = response.fromFacilityList!;
      fromFacilityDropDown = [];
      for (FromFacilityList value in response.fromFacilityList!) {
        fromFacilityDropDown.add(value.facilityName);
      }
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  // Get From Location Dropdown
  Future<void> getFromLocationDropDown(BuildContext context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.transferFromLocation,
          mandParams: {ApiKeys.facilityId: sendFacilityValue},
          addParams: {});
      finalFromLocation = "";
      final response = TransferFacilityLocation.fromJson(res);
      fromLocationList = response.facilityLocationList!;
      fromLocationDropdown = [];
      for (FacilityLocationList value in response.facilityLocationList!) {
        fromLocationDropdown.add(value.locationSeqId!);
        print("$fromFacilityDropDown valueee");
      }
      // print(toFacilityDropdown);
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  // Get Details
  getDetails(BuildContext context, String? facilityId, String? fromLocation,
      String? prductId) async {
    if (fromLocation != null) {
      fromLocation = fromLocation;
    } else {
      fromLocation = '';
    }
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.transferGetDetails,
          mandParams: {
            ApiKeys.facilityId: facilityId,
            ApiKeys.fromLocation: fromLocation,
            ApiKeys.productId: prductId,
            ApiKeys.viewIndex: viewIndex.toString(),
            ApiKeys.viewSize: viewSize.toString(),
          },
          addParams: {});

      final response = TransferGetDetails.fromJson(res);
      transferProductList = response.transferProductList!;
      totalListSize = response.transferProductListSize!;
      notifyListeners();
    } on ApiError catch (e) {
      notifyListeners();
      showMessage(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  // Get To Facility Dropdown
  Future<void> getToFacilityDropDown(BuildContext context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.transferFromFacility,
          mandParams: {},
          addParams: {});
      final response = TransferInit.fromJson(res);
      toFacilityList = response.toFacilityList!;
      toFacilityDropdown = [];
      for (ToFacilityList value in toFacilityList) {
        toFacilityDropdown.add("${value.facilityId} - ${value.facilityName}");
      }
      // print(toFacilityDropdown);
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  // Submit Transfer Api
  Map<String, dynamic> toJson(
    List<TranferLocalTable> listValue,
  ) {
    final data = <String, dynamic>{};
    data['TranferLocalTable'] = listValue.map((e) => e.toJson()).toList();
    return data;
  }

  List<TranferLocalTable> transferLocalValue = [];
  List<TranferItemList> itemValue = [];

  //Submit API

  Future<void> transferSubmit(BuildContext context) async {
    bool checkQuantity = false;
    bool checkBox = false;
    itemValue = [];
    for (int i = 0; i < transferProductList.length; i++) {
      if (transferProductList[i].isSelected!) {
        checkBox = true;

        checkQuantity = transferProductList[i].qtyController.text.isNotEmpty;
        if (finalFromLocation != null) {
          finalFromLocation = finalFromLocation;
        } else {
          finalFromLocation = '';
        }

        itemValue.add(TranferItemList(
            productId: transferProductList[i].productId.toString(),
            quantity: transferProductList[i].qtyController.text.toString(),
            qoh: transferProductList[i].qoh.toString(),
            fromFacility: sendFacilityValue.toString(),
            fromLocation: finalFromLocation.toString(),
            lotNo: transferProductList[i].lotNo!));
      } else {
        checkQuantity = true;
      }
    }

    if (itemValue.isNotEmpty && checkBox == true && checkQuantity) {
      if (finalToLocation != null) {
        finalToLocation = finalToLocation;
      } else {
        finalToLocation = '';
      }

      TransferList data = TransferList(
          transferHeader: TransferHeader(
              facilityId: sendToFacilityValue.toString(),
              moveToLocation: finalToLocation.toString()),
          tranferItemList: itemValue);
      try {
        final res = await ApiService().get(
            apiEndpoint: Endpoints.init,
            tx: TxnID.transferSubmitData,
            mandParams: {
              "transferList": [data]
            },
            addParams: {});
        print(res);
        showMessage(MSG_TYPE.SUCCESS, "Sucessfully Submitted");
        transferProductList = [];
        transferLocalList = [];
        finalFromLocation = null;
        finalToFacility = null;
        finalFromFacility = null;
        productionIdMainController.text = '';
        itemValue = [];
        finalToLocation = null;
        sendFacilityValue = null;
        notifyListeners();
      } on ApiError catch (e) {
        showMessage(MSG_TYPE.ERROR, e.details.toString());
      }
    } else if (!checkQuantity && checkBox) {
      closeProgress(context);
      showMessage(MSG_TYPE.ERROR, "Qty can't be Empty");
    } else {
      closeProgress(context);
      showMessage(
          MSG_TYPE.ERROR, "Please add atleast one declaration to Submit");
    }
  }

  bool? transferCheckBoxValue = false;
  void transferSetCheckBox(int i, bool value) {
    transferProductList[i].isSelected = value;
    bool transferallSelected = false;
    for (int i = 0; i < transferProductList.length; i++) {
      if (transferProductList[i].isSelected == false) {
        transferallSelected = false;
        break;
      } else {
        transferallSelected = true;
      }
    }
    transferCheckBoxValue = transferallSelected;
    notifyListeners();
  }

  void tranferSetCheckBoxValue() {
    if (transferCheckBoxValue! || !transferCheckBoxValue!) {
      for (int i = 0; i < transferProductList.length; i++) {
        transferProductList[i].isSelected = transferCheckBoxValue;
      }
      notifyListeners();
    } else {
      int length = 0;
      for (int i = 0; i < transferProductList.length; i++) {
        if (transferProductList[i].isSelected == true) {
          length++;
        }
      }
      if (length == transferProductList.length) {
        transferCheckBoxValue = true;
      }
    }
    notifyListeners();
  }

  Future<void> getToLocationDropDown(BuildContext context) async {
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.transferFromLocation,
          mandParams: {ApiKeys.facilityId: sendToFacilityValue},
          addParams: {});
      finalToLocation = "";
      final response = TransferFacilityLocation.fromJson(res);
      toLocationList = response.facilityLocationList!;
      toLocationDropdown = [];
      for (FacilityLocationList value in response.facilityLocationList!) {
        toLocationDropdown.add(value.locationSeqId!);
      }
      print(toLocationDropdown);
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  // Production LookUp Screen for Product Type
  getProductNamepopupDropdown(context) async {
    showProgress(context);
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.productLookupInit,
          mandParams: {});
      productLookapiResponse = ProductLookupResponse.fromJson(res);
      if (productLookapiResponse != null) {
        productLookapiResponse = productLookapiResponse;
        if (productCategoryListinit.isEmpty) {
          for (int i = 0;
              i < productLookapiResponse!.productCategoryList.length;
              i++) {
            productCategoryListinit
                .add(productLookapiResponse!.productCategoryList[i]);
            notifyListeners();
          }
          notifyListeners();
        }
        if (productTypeListinit.isEmpty) {
          for (int i = 0;
              i < productLookapiResponse!.productTypeList.length;
              i++) {
            productTypeListinit.add(productLookapiResponse!.productTypeList[i]);
            notifyListeners();
          }
          notifyListeners();
        }
      }
      closeProgress(context);
      tansferproductionLookup(context);
      notifyListeners();
    } on ApiError catch (e) {
      closeProgress(context);
      showMessage(MSG_TYPE.ERROR, e.details.toString());
    }
  }

  // Production LookUp Screen for Search Data
  Future createInspecPopup(
      BuildContext context,
      String productId,
      String productName,
      String productTypeId,
      String finalproductLookupCategoryValue) async {
    showProgress(context);
    try {
      final res = await ApiService().get(
          apiEndpoint: Endpoints.init,
          tx: TxnID.searchProductIdLookUp,
          mandParams: {
            ApiKeys.productId: productId,
            ApiKeys.productName: productName,
            ApiKeys.productTypeId: productTypeId,
            ApiKeys.productCategoryId: finalproductLookupCategoryValue
          });
      createInsproductApiResponse = SearchProductIdLookupResponse.fromJson(res);
      if (createInsproductApiResponse != null) {
        createInsproductApiResponse = createInsproductApiResponse;
        createInsproductIdListData = createInsproductApiResponse!.productIdList;
      }
      closeProgress(context);
      notifyListeners();
      print(createInsproductApiResponse!.productIdList.length);
    } on ApiError catch (e) {
      closeProgress(context);
      showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  int viewIndex = 0;
  int viewSize = 10;
  int totalListSize = 0;

  //Pagination Block
  setViewSize(String size, BuildContext ctx) {
    viewSize = int.parse(size);
    getDetails(
      ctx,
      sendFacilityValue.toString(),
      finalFromLocation.toString(),
      productId.toString(),
    );
  }

  navigateToFirstPage(BuildContext ctx) {
    viewIndex = 0;
    getDetails(
      ctx,
      sendFacilityValue.toString(),
      finalFromLocation.toString(),
      productId.toString(),
    );
    notifyListeners();
  }

  navigateToNextPage(BuildContext ctx) {
    if (viewIndex < totalListSize ~/ viewSize) {
      ++viewIndex;

      getDetails(
        ctx,
        sendFacilityValue.toString(),
        finalFromLocation.toString(),
        productId.toString(),
      );
    }
    notifyListeners();
  }

  navigateToPreviousPage(BuildContext ctx) {
    if (viewIndex > 0) {
      --viewIndex;
      getDetails(
        ctx,
        sendFacilityValue.toString(),
        finalFromLocation.toString(),
        productId.toString(),
      );
    }
    notifyListeners();
  }

  navigateToLastPage(BuildContext ctx) {
    viewIndex = totalListSize ~/ viewSize;
    getDetails(
      ctx,
      sendFacilityValue.toString(),
      finalFromLocation.toString(),
      productId.toString(),
    );
    notifyListeners();
  }

  tansferproductionLookup(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          return Consumer<TransferScreenProvider>(
              builder: (context, provider, _) {
            return Center(
              child: SizedBox(
                width: 1050,
                height: 500,
                child: StatefulBuilder(
                  builder: (context, setState) => Dialog(
                    child: SizedBox(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: Column(
                          children: [
                            Container(
                              height: 35,
                              color: xmpTableHeader,
                              child: Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 10),
                                    child: Text(
                                      "Product Search",
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: xmpDefaultFont),
                                    ),
                                  ),
                                  const Spacer(),
                                  InkWell(
                                      onTap: () {
                                        setState(() {
                                          productIdController =
                                              TextEditingController();
                                          productNameController.text = "";
                                          finalCategoryValue = "--Select--";
                                          productCategoryListinit = [];
                                          productTypeListinit = [];
                                          createInsproductIdListData = [];
                                          notifyListeners();
                                          Navigator.pop(context);
                                        });
                                      },
                                      child: const Icon(Icons.cancel)),
                                  const SizedBox(width: 5)
                                ],
                              ),
                            ),
                            const SizedBox(height: 15),
                            GridView(
                              shrinkWrap: true,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: XmpResponsive.isDesktop(
                                                  context) ||
                                              XmpResponsive.isTablet(context)
                                          ? 3
                                          : 1,
                                      mainAxisExtent: 65.0,
                                      crossAxisSpacing: 0,
                                      mainAxisSpacing: 0.0),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          text: "Product Id",
                                          style: headerTextSyle(),
                                          children: [
                                            TextSpan(
                                                style: TextStyle(
                                                    color: xmpfailureMessage))
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      XmpTextField(
                                        inputFormatters: <TextInputFormatter>[
                                          LengthLimitingTextInputFormatter(20),
                                        ],
                                        focus: true,
                                        controller: productIdController,
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          text: "Product Name",
                                          style: headerTextSyle(),
                                          children: [
                                            TextSpan(
                                                style: TextStyle(
                                                    color: xmpfailureMessage))
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      XmpTextField(
                                        controller: productNameController,
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          text: "Product Category",
                                          style: headerTextSyle(),
                                          children: [
                                            TextSpan(
                                                style: TextStyle(
                                                    color: xmpfailureMessage))
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      XmpDropDown(
                                          items: [
                                            "--Select--",
                                            ...List.generate(
                                              productCategoryListinit.length,
                                              (index) {
                                                return productCategoryListinit[
                                                        index]
                                                    .description
                                                    .toString();
                                              },
                                            ),
                                          ],
                                          onChange: (value) {
                                            setState(() {
                                              finalCategoryValue = value!;
                                              print(finalCategoryValue);
                                              for (int i = 0;
                                                  i <
                                                      productCategoryListinit
                                                          .length;
                                                  i++) {
                                                if (value ==
                                                    productCategoryListinit[i]
                                                        .description) {
                                                  finalproductLookupCategoryValue =
                                                      productCategoryListinit[i]
                                                          .productCategoryId;
                                                  notifyListeners();
                                                }
                                              }
                                            });
                                          },
                                          selectedItem: finalCategoryValue)
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      RichText(
                                        text: TextSpan(
                                          text: "Product Type",
                                          style: headerTextSyle(),
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      XmpDropDown(
                                          items: [
                                            "--Select--",
                                            ...List.generate(
                                              productTypeListinit.length,
                                              (index) {
                                                return productTypeListinit[
                                                        index]
                                                    .description
                                                    .toString();
                                              },
                                            ),
                                          ],
                                          onChange: (value) {
                                            setState(() {
                                              finalTypeValue = value!;
                                              print(finalTypeValue);
                                              for (int i = 0;
                                                  i <
                                                      productTypeListinit
                                                          .length;
                                                  i++) {
                                                if (value ==
                                                    productTypeListinit[i]
                                                        .description) {
                                                  finaltypeId =
                                                      productTypeListinit[i]
                                                          .productTypeId;
                                                  notifyListeners();
                                                }
                                              }
                                            });
                                          },
                                          selectedItem: finalTypeValue)
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                XmpButton(
                                  color: mainColor,
                                  fontColor: whiteColor,
                                  textarea: "Search",
                                  onPressed: () {
                                    if (finalTypeValue == "--Select--") {
                                      finaltypeId = "";
                                    }
                                    if (finalCategoryValue == "--Select--") {
                                      finalproductLookupCategoryValue = "";
                                    }
                                    provider.createInspecPopup(
                                      context,
                                      productIdController.text.toString(),
                                      productNameController.text.toString(),
                                      finaltypeId.toString(),
                                      finalproductLookupCategoryValue
                                          .toString(),
                                    );
                                    notifyListeners();
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            provider.createInsproductApiResponse != null &&
                                    provider
                                        .createInsproductIdListData!.isNotEmpty
                                ? Expanded(
                                    child: Container(
                                      margin: XmpResponsive.isDesktop(context)
                                          ? const EdgeInsets.all(10)
                                          : const EdgeInsets.all(0),
                                      color: XmpResponsive.isDesktop(context)
                                          ? xmpPrimeColor
                                          : xmpTableAreaColor,
                                      width: MediaQuery.of(context).size.width,
                                      child: ListView(
                                          scrollDirection: Axis.vertical,
                                          children: [
                                            Center(
                                                child: Container(
                                              width: MediaQuery.of(context)
                                                  .size
                                                  .width,
                                              decoration: const BoxDecoration(
                                                borderRadius: BorderRadius.all(
                                                    Radius.circular(8)),
                                                boxShadow: <BoxShadow>[
                                                  BoxShadow(
                                                    color: Color.fromRGBO(
                                                        0, 0, 0, 0.2),
                                                    blurRadius: 3.0,
                                                    offset: Offset(0.0, 0.75),
                                                  ),
                                                ],
                                                color: Colors.white,
                                              ),
                                              child: Theme(
                                                data: ThemeData(
                                                  splashColor:
                                                      Colors.transparent,
                                                  highlightColor:
                                                      Colors.transparent,
                                                  hoverColor:
                                                      Colors.transparent,
                                                  focusColor:
                                                      Colors.transparent,
                                                ),
                                                child: SingleChildScrollView(
                                                    child: DataTable(
                                                  headingRowHeight: 35,
                                                  sortColumnIndex: 1,
                                                  columnSpacing: 32.0,
                                                  dataRowHeight: 35,
                                                  border: TableBorder(
                                                      verticalInside:
                                                          BorderSide(
                                                              color: xmpBorder,
                                                              width: 0.5)),
                                                  decoration:
                                                      const BoxDecoration(
                                                    border: Border(
                                                      top: BorderSide(
                                                          width: 1.0,
                                                          color: Color.fromRGBO(
                                                              211,
                                                              211,
                                                              211,
                                                              0.5)),
                                                      bottom: BorderSide(
                                                          width: 1.0,
                                                          color: Color.fromRGBO(
                                                              211,
                                                              211,
                                                              211,
                                                              0.5)),
                                                    ),
                                                  ),
                                                  headingRowColor:
                                                      MaterialStateColor
                                                          .resolveWith((states) =>
                                                              const Color
                                                                      .fromRGBO(
                                                                  248,
                                                                  248,
                                                                  249,
                                                                  1)),
                                                  columns: <DataColumn>[
                                                    DataColumn(
                                                        label: Expanded(
                                                      child: Text(
                                                        "S No.",
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                            fontSize:
                                                                size.width <
                                                                        1440
                                                                    ? 13.0
                                                                    : 12.0,
                                                            color:
                                                                xmpDefaultFont,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    )),
                                                    DataColumn(
                                                        label: Expanded(
                                                      child: Text(
                                                        "Product Name/ID",
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                            fontSize:
                                                                size.width <
                                                                        1440
                                                                    ? 13.0
                                                                    : 12.0,
                                                            color:
                                                                xmpDefaultFont,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    )),
                                                    DataColumn(
                                                        label: Expanded(
                                                      child: Text(
                                                        "Product Type",
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                            fontSize:
                                                                size.width <
                                                                        1440
                                                                    ? 13.0
                                                                    : 12.0,
                                                            color:
                                                                xmpDefaultFont,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    )),
                                                    DataColumn(
                                                        label: Expanded(
                                                      child: Text(
                                                        "Product Category",
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: TextStyle(
                                                            fontSize:
                                                                size.width <
                                                                        1440
                                                                    ? 13.0
                                                                    : 12.0,
                                                            color:
                                                                xmpDefaultFont,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    )),
                                                  ],
                                                  rows: List.generate(
                                                      provider.createInsproductIdListData!
                                                              .isEmpty
                                                          ? 0
                                                          : provider
                                                              .createInsproductIdListData!
                                                              .length, (index) {
                                                    return DataRow(
                                                      cells: [
                                                        DataCell(
                                                          Align(
                                                            alignment: Alignment
                                                                .center,
                                                            child: Text(
                                                              "${index + 1}",
                                                              maxLines: 1,
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 13,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataCell(
                                                          onTap: () {
                                                            Navigator.pop(
                                                                context);

                                                            productionIdMainController
                                                                    .text =
                                                                "${provider.createInsproductIdListData![index].internalName.toString()}  -  ${provider.createInsproductIdListData![index].productId.toString()}";
                                                            provider
                                                                .createInsproductIdListData!
                                                                .clear();
                                                            productIdController
                                                                .text = "";
                                                            productNameController
                                                                .text = "";
                                                            notifyListeners();
                                                          },
                                                          Align(
                                                            alignment: Alignment
                                                                .centerLeft,
                                                            child: Text(
                                                                "${provider.createInsproductIdListData![index].internalName.toString()} [${provider.createInsproductIdListData![index].productId.toString()}]",
                                                                maxLines: 1,
                                                                style: CommonStyle
                                                                    .MainText14w500Underline()),
                                                          ),
                                                        ),
                                                        DataCell(
                                                          Align(
                                                            alignment: Alignment
                                                                .center,
                                                            child: Text(
                                                              provider
                                                                  .createInsproductIdListData![
                                                                      index]
                                                                  .prodTypeDesc
                                                                  .toString(),
                                                              maxLines: 1,
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 13,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                        DataCell(
                                                          Align(
                                                            alignment: Alignment
                                                                .center,
                                                            child: Text(
                                                              provider
                                                                  .createInsproductIdListData![
                                                                      index]
                                                                  .prodCategopryDesc
                                                                  .toString(),
                                                              maxLines: 1,
                                                              style:
                                                                  const TextStyle(
                                                                fontSize: 13,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    );
                                                  }),
                                                )),
                                              ),
                                            )),
                                          ]),
                                    ),
                                  )
                                : const SizedBox(
                                    height: 150,
                                    child: Center(
                                      child: Text(
                                        "No Result Found !",
                                      ),
                                    ),
                                  )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          });
        });
  }
}
