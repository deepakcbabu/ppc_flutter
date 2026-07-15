import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../common_widgets/xmp_dropdown.dart';
import '../../../utils/common_function.dart';
import '../../../utils/common_text_style.dart';
import '../../productionReporting/response_model/facility_dropdown_model.dart';
import '../../transferScreen/response_model/transfer_response/productSearch_lookup_response.dart';
import '../../transferScreen/response_model/transfer_response/product_name_lookup_init.dart';
import '/common_network/api_service.dart';
import '../../../common_config/enum.dart';
import '../../../common_constants/endpoints.dart';
import '../../../common_constants/txn_ids.dart';
import '../../../common_model/ApiError.dart';
import '../response_model/mrp_output_response.dart';
import '../../../utils/constrants.dart';
import '../../../common_constants/api_keys.dart';
import '../../../common_constants/commonstring.dart';
import '../../../common_responsive/responsive.dart';
import '../../../common_themes/XmpButton.dart';
import '../../../common_themes/app_colors.dart';
import '../../../common_themes/xmp_textfield.dart';

class MrpOutputProvider extends ChangeNotifier {
  List<MrpOutput> mrpList = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool hasMore = true;
  bool hasSearched = false;
  bool isCreating = false;
  bool showMsgInMain = false;
  int viewIndex = 0;
  MSG_TYPE msgType = MSG_TYPE.SUCCESS;
  String? msgText;
  ProductLookupResponse? productLookapiResponse;
  TextEditingController productIdController = TextEditingController();
  List<ProductCategoryList> productCategoryListinit = [];
  List<ProductTypeList> productTypeListinit = [];
  String? finalproductLookupCategoryValue = "";
  String _facilityId = "";
  List<FacilityList> facilityList = [];
  String? searchFacilityDesc = CommonString.select;
  String? searchFacilityId = "";
  List<RequirementTypeItem> requirementList = [];
  List<String> get requirementTypeOptions => [
        CommonString.select,
        ...requirementList
            .map((e) => e.description?.toString() ?? "")
            .where((e) => e.isNotEmpty),
      ];
  String? searchRequirementTypeDesc = CommonString.select;
  String _requirementType = "";
  String _productKeyword = "";
  String finaltypeId = "";
  String finalCategoryValue = "--Select--";
  String finalTypeValue = "--Select--";
  SearchProductIdLookupResponse? createInsproductApiResponse;
  List<ProductIdList>? createInsproductIdListData = [];
  TextEditingController productNameController = TextEditingController();
  TextEditingController productionIdMainController =
      TextEditingController(text: "");
  final Set<int> _selectedIndexes = <int>{};

  int get selectedCount => _selectedIndexes.length;

  bool isRowSelected(int index) => _selectedIndexes.contains(index);

  bool get isAllSelected =>
      mrpList.isNotEmpty && _selectedIndexes.length == mrpList.length;

  void toggleRowSelection(int index, bool selected) {
    if (selected) {
      _selectedIndexes.add(index);
    } else {
      _selectedIndexes.remove(index);
    }
    notifyListeners();
  }

  void toggleSelectAll(bool selected) {
    _selectedIndexes.clear();
    if (selected) {
      for (int i = 0; i < mrpList.length; i++) {
        _selectedIndexes.add(i);
      }
    }
    notifyListeners();
  }

  Future<void> searchMrpOutput() async {
    _productKeyword = selectedProductId;
    hasSearched = true;
    hasMore = true;
    viewIndex = 0;
    _selectedIndexes.clear();
    mrpList = [];
    await _fetchMrpOutput(isInitialLoad: true);
  }

  void resetScreenStateOnLoad() {
    mrpList = [];
    _selectedIndexes.clear();
    isLoading = false;
    isLoadingMore = false;
    hasMore = true;
    hasSearched = false;
    viewIndex = 0;
    msgText = null;

    searchRequirementTypeDesc = CommonString.select;
    _requirementType = "";

    notifyListeners();
  }

  Future<void> loadMoreMrpOutput() async {
    if (!hasSearched || !hasMore || isLoading || isLoadingMore) {
      return;
    }
    await _fetchMrpOutput(isInitialLoad: false);
  }

  Future<void> _fetchMrpOutput({required bool isInitialLoad}) async {
    if (isInitialLoad) {
      isLoading = true;
      msgText = null;
    } else {
      isLoadingMore = true;
    }
    notifyListeners();

    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getMrpList,
        mandParams: {
          "facilityId": searchFacilityId ?? "",
          "requirementType": _requirementType,
          "partCode": _productKeyword,
          "planDate": "",
          "viewIndex": viewIndex.toString(),
        },
        addParams: {},
      );

      final response = MrpOutputResponse.fromJson(res);
      final fetchedList = response.mrpList ?? [];

      if (isInitialLoad) {
        mrpList = fetchedList;
      } else {
        mrpList.addAll(fetchedList);
      }

      if (fetchedList.isEmpty) {
        hasMore = false;
      } else {
        viewIndex += 1;
      }

      msgType = MSG_TYPE.SUCCESS;
      msgText = null;
    } on ApiError catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = e.details.toString();
      await showMessage(MSG_TYPE.ERROR, msgText ?? "");
    } catch (e) {
      msgType = MSG_TYPE.ERROR;
      msgText = "Failed to load MRP list";
      await showMessage(MSG_TYPE.ERROR, msgText ?? "");
    } finally {
      isLoading = false;
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<String?> createRequirementFromSelection() async {
    if (_selectedIndexes.isEmpty) {
      return "Please select at least one line item";
    }

    isCreating = true;
    notifyListeners();

    try {
      final List<Map<String, dynamic>> selectedLines = _selectedIndexes
          .map((index) => mrpList[index].toRequirementMap())
          .toList(growable: false);

      await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.createRequirement,
        mandParams: {
          "requirementList": selectedLines,
        },
        addParams: {},
      );
      // remove the successfully created lines from the list so UI reflects changes
      if (_selectedIndexes.isNotEmpty) {
        final toRemove = _selectedIndexes.toSet();
        final newList = <MrpOutput>[];
        for (int i = 0; i < mrpList.length; i++) {
          if (!toRemove.contains(i)) newList.add(mrpList[i]);
        }
        mrpList = newList;
      }

      _selectedIndexes.clear();
      notifyListeners();
      return "Requirement created successfully";
    } on ApiError catch (e) {
      return e.details.toString();
    } catch (_) {
      return "Failed to create requirement";
    } finally {
      isCreating = false;
      notifyListeners();
    }
  }

  Future<void> facilityDropdownApi(context, searchField, editField) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getFacility,
        mandParams: {},
        addParams: {},
      );
      final facilityDropDownResponseData =
          FacilityDropDownResponseData.fromJson(_toMap(res));
      facilityList = [];
      facilityList.clear();
      if (facilityDropDownResponseData.facilityList != null) {
        for (int i = 0;
            i < facilityDropDownResponseData.facilityList!.length;
            i++) {
          facilityList.add(facilityDropDownResponseData.facilityList![i]);
        }
      }
      if (editField == false && facilityList.length == 1) {
        searchFacilityDesc = facilityList[0].facilityName.toString();
        searchFacilityId = facilityList[0].facilityId.toString();
      }
      notifyListeners();
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  Future<void> requirementDropdownApi(context, searchField, editField) async {
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.getRequirementType,
        mandParams: {},
        addParams: {},
      );

      final payload = _extractApiResponseData(_toMap(res));
      final dynamic rawList = payload["requirementTypeList"] ??
          payload["requirementList"] ??
          _toMap(res)["requirementTypeList"] ??
          _toMap(res)["requirementList"];

      requirementList = [];
      requirementList.clear();
      if (rawList is List) {
        for (final item in rawList) {
          if (item is Map<String, dynamic>) {
            requirementList.add(RequirementTypeItem.fromJson(item));
          } else if (item is Map) {
            requirementList.add(
                RequirementTypeItem.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }

      if (editField == false && requirementList.length == 1) {
        searchRequirementTypeDesc = requirementList[0].description.toString();
        _requirementType = requirementList[0].requirementTypeId.toString();
      } else if (!requirementTypeOptions.contains(searchRequirementTypeDesc)) {
        searchRequirementTypeDesc = CommonString.select;
        _requirementType = "";
      }
      notifyListeners();
    } on ApiError catch (e) {
      await showMessage(MSG_TYPE.ERROR, e.details.toString());
      notifyListeners();
    }
  }

  Map<String, dynamic> _toMap(dynamic res) {
    if (res is Map<String, dynamic>) return res;
    if (res is Map) return Map<String, dynamic>.from(res);
    return {};
  }

  Map<String, dynamic> _extractApiResponseData(Map<String, dynamic> json) {
    final apiResponse = json["ApiResponse"];
    if (apiResponse is Map<String, dynamic>) {
      final apiResponseData = apiResponse["ApiResponseData"];
      if (apiResponseData is Map<String, dynamic>) {
        return apiResponseData;
      }
      if (apiResponseData is Map) {
        return Map<String, dynamic>.from(apiResponseData);
      }
    }

    final rootApiResponseData = json["ApiResponseData"];
    if (rootApiResponseData is Map<String, dynamic>) {
      return rootApiResponseData;
    }
    if (rootApiResponseData is Map) {
      return Map<String, dynamic>.from(rootApiResponseData);
    }

    return json;
  }

  Future<void> showMessage(MSG_TYPE type, String message) async {
    showMsgInMain = true;
    msgType = type;
    msgText = message;
    notifyListeners();
    await Future.delayed(const Duration(seconds: 5));
    if (!showMsgInMain) return;
    showMsgInMain = false;
    notifyListeners();
  }

  void updateSearchFacility(String? facilityDesc) {
    if (facilityDesc != null && facilityDesc != CommonString.select) {
      for (int i = 0; i < facilityList.length; i++) {
        if (facilityDesc == facilityList[i].facilityName) {
          searchFacilityDesc = facilityList[i].facilityName;
          searchFacilityId = facilityList[i].facilityId;
          notifyListeners();
          return;
        }
      }
    }
    searchFacilityDesc = CommonString.select;
    searchFacilityId = "";
    notifyListeners();
  }

  void removeMessage() {
    showMsgInMain = false;
    notifyListeners();
  }

  void clearSelection() {
    _selectedIndexes.clear();
    notifyListeners();
  }

  void updateRequirementType(String? requirementType) {
    if (requirementType == null || requirementType == CommonString.select) {
      searchRequirementTypeDesc = CommonString.select;
      _requirementType = "";
      notifyListeners();
      return;
    }

    for (int i = 0; i < requirementList.length; i++) {
      final currentDescription = requirementList[i].description;
      final currentTypeId = requirementList[i].requirementTypeId;
      if (requirementType == currentDescription ||
          requirementType == currentTypeId) {
        searchRequirementTypeDesc = currentDescription ?? currentTypeId;
        _requirementType = requirementList[i].requirementTypeId ?? "";
        notifyListeners();
        return;
      }
    }

    searchRequirementTypeDesc = CommonString.select;
    _requirementType = "";
    notifyListeners();
  }

  String get selectedProductId {
    final text = productionIdMainController.text.trim();
    if (text.isEmpty) return "";

    final bracketMatch = RegExp(r'\[(.*?)\]').firstMatch(text);
    if (bracketMatch != null && bracketMatch.groupCount >= 1) {
      return bracketMatch.group(1)?.trim() ?? "";
    }

    final parts = text.split(' - ');
    if (parts.length > 1) {
      return parts.last.trim();
    }

    return text;
  }

  void clearSelectedProduct() {
    productionIdMainController.clear();
    _productKeyword = "";
    notifyListeners();
  }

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

  tansferproductionLookup(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          return Consumer<MrpOutputProvider>(builder: (context, provider, _) {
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
}

class RequirementTypeItem {
  String? requirementTypeId;
  String? description;

  RequirementTypeItem({this.requirementTypeId, this.description});

  RequirementTypeItem.fromJson(Map<String, dynamic> json) {
    requirementTypeId = json['requirementTypeId']?.toString();
    description =
        (json['description'] ?? json['requirementTypeName'])?.toString();
  }
}
