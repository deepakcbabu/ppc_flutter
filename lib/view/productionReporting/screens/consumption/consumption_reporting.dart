// ignore_for_file: no_leading_underscores_for_local_identifiers, library_prefixes, unused_import, use_build_context_synchronously, avoid_print, unnecessary_null_comparison, avoid_function_literals_in_foreach_calls, invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suja_flutter/view/productionReporting/response_model/get_scrap_details.dart';
import 'package:intl/intl.dart';
import 'package:suja_flutter/common_extension.dart/extension.dart';
import '../../utilis/consumption_reporting_utils.dart';
import '/common_constants/constants.dart';
import '/common_model/ApiError.dart';
import '/common_network/service.dart';
import '/common_widgets/XmpTextArea.dart';
import '/utils/common_function.dart';
import '/utils/shared_prefs.dart';
import '/view/loginScreen/screens/login_page.dart';
import '/view/productionReporting/response_model/inbuilt_model.dart';
import '/view/productionReporting/router/production_reporting_search.dart';
import '/common_config/enum.dart';
import '/view/productionReporting/response_model/bom_table_model.dart'
    as getBom;
import '/common_constants/commonstring.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/xmp_dialog_box.dart';
import '/utils/constrants.dart';
import 'package:provider/provider.dart';
import '../../../../common_themes/app_colors.dart';
import '../../../../common_themes/xmp_textfield.dart';
import '../../../../common_widgets/xmp_dropdown.dart';
import '../../../../utils/common_text_style.dart';
import '../../api_provider/reporting_api_provider.dart';
import '/view/productionReporting/response_model/view_summary_list_model.dart';

class ConsumptionReportingScreen extends StatefulWidget {
  final String? id;
  const ConsumptionReportingScreen({Key? key, this.id}) : super(key: key);

  @override
  State<ConsumptionReportingScreen> createState() =>
      _ConsumptionReportingScreenState();
}

class _ConsumptionReportingScreenState
    extends State<ConsumptionReportingScreen> {
  late ScrollController _scrollController;
  bool _isAtTop = true;
  @override
  void initState() {
    super.initState();
    // Unfocus any text fields that might be active
    FocusManager.instance.primaryFocus?.unfocus();
    // Initialize provider and load initial data
    _initializeProvider();
    // Initialize the ScrollController and add a listener
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  // Initialize provider for API calls and shared preference data
  void _initializeProvider() {
    ProductionReportingProvider provider =
        context.read<ProductionReportingProvider>();
    Timer.run(() async {
      facilityId = await SharedPrefs.getFacility;
      _loadSharedPrefsData();
      provider.cancelScrap.clear();
      provider.cancelScrap = [];
      provider.reportingLocals.clear();
      provider.consumptionReportingLocal.clear();
      provider.consumptionReportingLocal = [];
      if (provider.statusId == "PROD_GROUP_CREATED") {
        provider.consumptionProductDropDownAPI(context);
      }
      if (productionGroupRunid != "" &&
          widget.id != null &&
          provider.statusIdforConsumption != "PROD_GROUP_CREATED") {
        provider.getProductIonConsumptionAPI(context);
      } else {
        provider.getBomProductDetailsList.clear();
        provider.cancelButton.clear();
        provider.fetchAndProcessBomDetailsNew("");
      }
    });
  }

  // Load shared preferences data
  void _loadSharedPrefsData() {
    setState(() {
      completeReporting = SharedPrefs.getmenuPRCOMPLETE;
      cancelReporting = SharedPrefs.getmenuPRCANCEL;
      submitReporting = SharedPrefs.getmenuPRSUBMIT;
      createReporting = SharedPrefs.getmenuPRCREATE;
    });
  }

  // Scroll listener to handle scroll position changes
  void _scrollListener() {
    if (_scrollController.position.atEdge) {
      bool isTop = _scrollController.position.pixels == 0;
      if (isTop && !_isAtTop) {
        setState(() {
          _isAtTop = true;
        });
      } else if (!isTop && _isAtTop) {
        setState(() {
          _isAtTop = false;
        });
      }
    }
  }

  // Clean up the controller when the widget is disposed
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Method to scroll to the top or bottom of the list
  void scrollToPosition() {
    double targetPosition =
        _isAtTop ? _scrollController.position.maxScrollExtent : 0.0;
    _scrollController.animateTo(
      targetPosition,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
    setState(() {
      _isAtTop = !_isAtTop;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionReportingProvider>(
        builder: (context, provider, _) {
      return WillPopScope(
        onWillPop:
            provider.consumptionReportingLocal.isNotEmpty && widget.id == null
                ? () => onWillPop(context)
                : null,
        child: Scaffold(
          backgroundColor: homepagecolor,
          body: ListView(controller: _scrollController, children: [
            Column(
              children: [
                provider.showMsgInMain
                    ? Padding(
                        padding: const EdgeInsets.only(
                            top: 10.0, left: 10.0, right: 10.0),
                        child: Visibility(
                          visible: provider.showMsgInMain,
                          child: Container(
                            decoration: BoxDecoration(
                              color: provider.msgType == MSG_TYPE.ERROR
                                  ? xmpFailureArea
                                  : xmpSuccessArea,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(5.0),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 1.0, horizontal: 16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      provider.msgText!,
                                      style: TextStyle(
                                        color:
                                            provider.msgType == MSG_TYPE.ERROR
                                                ? xmpfailureMessage
                                                : xmpSuccessMessage,
                                        fontSize: 12.0,
                                      ),
                                    ),
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.close,
                                          color:
                                              provider.msgType == MSG_TYPE.ERROR
                                                  ? xmpfailureMessage
                                                  : xmpSuccessMessage,
                                          size: 15.0,
                                        ),
                                        onPressed: () {
                                          provider.removeMessage();
                                        },
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    : const SizedBox(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0.0, 8, 0),
                  child: Row(children: [
                    IconButton(
                        onPressed: () {
                          if (widget.id == null) {
                            provider.consumptionReportingLocal.isNotEmpty
                                ? showDialog(
                                    barrierDismissible: false,
                                    context: context,
                                    builder: (_) => XmpDialogBox(
                                        title: CommonString.warning,
                                        description: CommonString.lostMessage,
                                        onPress: () async {
                                          setState(() {
                                            Navigator.pushNamed(context,
                                                'suja/productionreporting/create');
                                          });
                                        },
                                        onCancel: () {
                                          setState(() {
                                            Navigator.pop(context);
                                          });
                                        }))
                                : Navigator.pushNamed(context,
                                    'suja/productionreporting/create');
                          } else {
                            Navigator.pushNamed(context,
                                "suja/productionreporting/edit/${widget.id}");
                          }
                        },
                        icon: const Icon(Icons.arrow_back_ios, size: 16)),
                    Text(
                        widget.id != null && completeReporting == true
                            ? "${CommonString.viewConsumptionReporting} [${widget.id.toString()}]"
                            : CommonString.consumptionReporting,
                        style: CommonStyle.BlackText16w600()),
                    const Spacer(),
                  ]),
                ),
                widget.id != null &&
                        completeReporting == true &&
                        submitReporting == false
                    ? const SizedBox()
                    : provider.statusId != "PROD_GROUP_CREATED"
                        ? const SizedBox()
                        : Card(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.0)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width,
                                height: 80,
                                child: ListView(
                                    shrinkWrap: true,
                                    physics: const BouncingScrollPhysics(),
                                    scrollDirection: Axis.horizontal,
                                    children: [
                                      Row(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                10.0, 0.0, 10.0, 0.0),
                                            child: SizedBox(
                                              width: XmpResponsive.isDesktop(
                                                      context)
                                                  ? 300
                                                  : 120,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  XmpDropDown(
                                                      requiredfield: true,
                                                      items: [
                                                        CommonString.select,
                                                        ...List.generate(
                                                          provider
                                                              .consumptionProductlist
                                                              .length,
                                                          (index) {
                                                            return "${provider.consumptionProductlist[index].productName.toString()} [${provider.consumptionProductlist[index].productId}]";
                                                          },
                                                        )
                                                      ],
                                                      onChange: (val) {
                                                        if (provider
                                                            .consumptionProductlist
                                                            .isNotEmpty) {
                                                          if (val !=
                                                              CommonString
                                                                  .select) {
                                                            for (int i = 0;
                                                                i <
                                                                    provider
                                                                        .consumptionProductlist
                                                                        .length;
                                                                i++) {
                                                              if (val ==
                                                                  "${provider.consumptionProductlist[i].productName} [${provider.consumptionProductlist[i].productId}]") {
                                                                setState(() {
                                                                  provider.consumptionproductNameDesc =
                                                                      val;
                                                                  provider.consumptionproductNameId =
                                                                      provider
                                                                          .consumptionProductlist[
                                                                              i]
                                                                          .productId;
                                                                  provider.consumptionQoh =
                                                                      provider
                                                                          .consumptionProductlist[
                                                                              i]
                                                                          .qoh;
                                                                  provider.consumptionAtp =
                                                                      provider
                                                                          .consumptionProductlist[
                                                                              i]
                                                                          .atp;
                                                                  provider.consumptionUom =
                                                                      provider
                                                                          .consumptionProductlist[
                                                                              i]
                                                                          .uomDesc;
                                                                  provider.reGrindedMaterial = provider
                                                                      .consumptionProductlist[
                                                                          i]
                                                                      .reGrindedMaterial
                                                                      .toString();
                                                                });
                                                              }
                                                            }
                                                          } else if (val ==
                                                              CommonString
                                                                  .select) {
                                                            setState(() {
                                                              provider.consumptionproductNameDesc =
                                                                  CommonString
                                                                      .select;
                                                              provider.consumptionproductNameId =
                                                                  "";
                                                              provider.consumptionQoh =
                                                                  "";
                                                              provider.consumptionAtp =
                                                                  "";
                                                              provider.consumptionUom =
                                                                  "";
                                                              provider.reGrindedMaterial =
                                                                  "No";
                                                            });
                                                          }
                                                        }
                                                      },
                                                      selectedItem: provider
                                                          .consumptionproductNameDesc,
                                                      labeltext: CommonString
                                                          .productNameId),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                      provider.consumptionUom
                                                          .toString(),
                                                      style: CommonStyle
                                                          .blueText12w400())
                                                ],
                                              ),
                                            ),
                                          ),
                                          provider.hideQuantity == true
                                              ? Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          10.0, 0.0, 10.0, 0.0),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          RichText(
                                                            text: TextSpan(
                                                              text: CommonString
                                                                  .quantity,
                                                              style: CommonStyle
                                                                  .MainText14w400(),
                                                            ),
                                                          ),
                                                          RichText(
                                                            text: TextSpan(
                                                              text: " *",
                                                              style: CommonStyle
                                                                  .RedText14w400(),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 5),
                                                      SizedBox(
                                                        width: XmpResponsive
                                                                .isDesktop(
                                                                    context)
                                                            ? 240
                                                            : 120,
                                                        height: 40,
                                                        child: XmpTextField(
                                                            textInputType:
                                                                const TextInputType
                                                                        .numberWithOptions(
                                                                    decimal:
                                                                        true),
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter
                                                                  .allow(RegExp(
                                                                      r'^\d{0,6}(\.\d{0,2})?'))
                                                            ],
                                                            style: CommonStyle
                                                                .BlackText14w500(),
                                                            controller: provider
                                                                .consumptionquatityController),
                                                      ),
                                                    ],
                                                  ),
                                                )
                                              : const SizedBox(),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 8, top: 8.0),
                                            child: Row(
                                              children: [
                                                Radio(
                                                  value: 1,
                                                  groupValue: provider.bomItem,
                                                  onChanged: (dynamic value) {
                                                    setState(() {
                                                      provider.bomItem = value;
                                                      provider.hideQuantity =
                                                          false;
                                                    });
                                                  },
                                                ),
                                                const SizedBox(width: 10),
                                                Text(CommonString.bomItem,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                                const SizedBox(width: 16),
                                                Radio(
                                                  value: 2,
                                                  groupValue: provider.bomItem,
                                                  onChanged: (dynamic value) {
                                                    setState(() {
                                                      provider.bomItem = value;
                                                      provider.hideQuantity =
                                                          true;
                                                    });
                                                  },
                                                ),
                                                const SizedBox(width: 10),
                                                Text(
                                                    CommonString.additionalItem,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                                const SizedBox(width: 30),
                                                XmpButton(
                                                    onPressed: () async {
                                                      if (provider
                                                              .consumptionproductNameId
                                                              .toString() ==
                                                          "") {
                                                        provider.showMessage(
                                                            MSG_TYPE.ERROR,
                                                            "${CommonString.productNameId} ${CommonString.isRequired}");
                                                      } else if (provider
                                                              .bomItem ==
                                                          2) {
                                                        if (provider
                                                            .consumptionquatityController
                                                            .text
                                                            .isEmpty) {
                                                          provider.showMessage(
                                                              MSG_TYPE.ERROR,
                                                              "${CommonString.quantity} ${CommonString.isRequired}");
                                                        } else {
                                                          if (provider
                                                              .consumptionReportingLocal
                                                              .isEmpty) {
                                                            // Make the API call if the list is empty
                                                            try {
                                                              final res =
                                                                  await ApiService()
                                                                      .get(
                                                                apiEndpoint:
                                                                    Endpoints
                                                                        .init,
                                                                tx: TxnID
                                                                    .getAddScarp,
                                                                mandParams: {
                                                                  ApiKeys.productionRunGroupId:
                                                                      productionGroupRunid,
                                                                },
                                                                addParams: {},
                                                              );
                                                              final getBomDetailsResponseData =
                                                                  getBom.GetBomDetailsResponseData
                                                                      .fromJson(
                                                                          res);
                                                              provider
                                                                  .getBomProductDetailsList
                                                                  .clear(); // Clear the list before adding new items
                                                              if (getBomDetailsResponseData !=
                                                                      null &&
                                                                  getBomDetailsResponseData
                                                                          .productDetails !=
                                                                      null) {
                                                                provider
                                                                    .getBomProductDetailsList
                                                                    .addAll(getBomDetailsResponseData
                                                                        .productDetails!);
                                                              }
                                                              bomAddtionalDialogueBox(
                                                                  context,
                                                                  CommonString
                                                                      .additionalItem,
                                                                  false,
                                                                  false,
                                                                  "",
                                                                  "");
                                                            } on ApiError catch (e) {
                                                              print(
                                                                  "Get Add Addtional BOM Details Consumption Api Fail: ${e.details}");
                                                              provider.showMessage(
                                                                  MSG_TYPE
                                                                      .ERROR,
                                                                  e.details
                                                                      .toString());
                                                            }
                                                          } else {
                                                            // Check if productId exists in consumptionReportingLocal
                                                            bool isProductIdInList = provider
                                                                .consumptionReportingLocal
                                                                .any((e) =>
                                                                    e.productId ==
                                                                    provider
                                                                        .consumptionproductNameId);

                                                            if (isProductIdInList) {
                                                              // Show a message if the productId is already in the list
                                                              provider.showMessage(
                                                                  MSG_TYPE
                                                                      .ERROR,
                                                                  "The product already added in list");
                                                            } else {
                                                              // Make the API call if productId is not in the list
                                                              try {
                                                                final res =
                                                                    await ApiService()
                                                                        .get(
                                                                  apiEndpoint:
                                                                      Endpoints
                                                                          .init,
                                                                  tx: TxnID
                                                                      .getAddScarp,
                                                                  mandParams: {
                                                                    ApiKeys.productionRunGroupId:
                                                                        productionGroupRunid,
                                                                  },
                                                                  addParams: {},
                                                                );
                                                                final getBomDetailsResponseData =
                                                                    getBom.GetBomDetailsResponseData
                                                                        .fromJson(
                                                                            res);
                                                                provider
                                                                    .getBomProductDetailsList
                                                                    .clear(); // Clear the list before adding new items
                                                                if (getBomDetailsResponseData !=
                                                                        null &&
                                                                    getBomDetailsResponseData
                                                                            .productDetails !=
                                                                        null) {
                                                                  provider
                                                                      .getBomProductDetailsList
                                                                      .addAll(getBomDetailsResponseData
                                                                          .productDetails!);
                                                                }
                                                                bomAddtionalDialogueBox(
                                                                    context,
                                                                    CommonString
                                                                        .additionalItem,
                                                                    false,
                                                                    false,
                                                                    "",
                                                                    "");
                                                              } on ApiError catch (e) {
                                                                print(
                                                                    "Get Add Additional Consumption Api Fail: ${e.details}");
                                                                provider.showMessage(
                                                                    MSG_TYPE
                                                                        .ERROR,
                                                                    e.details
                                                                        .toString());
                                                              }
                                                            }
                                                          }
                                                        }
                                                      } else {
                                                        if (provider
                                                            .consumptionReportingLocal
                                                            .isEmpty) {
                                                          try {
                                                            final res =
                                                                await ApiService()
                                                                    .get(
                                                              apiEndpoint:
                                                                  Endpoints
                                                                      .init,
                                                              tx: TxnID
                                                                  .getBomAddtionalItem,
                                                              mandParams: {
                                                                ApiKeys.productionRunGroupId:
                                                                    productionGroupRunid,
                                                                ApiKeys.productId:
                                                                    provider
                                                                        .consumptionproductNameId,
                                                              },
                                                              addParams: {},
                                                            );
                                                            final getBomDetailsResponseData =
                                                                getBom.GetBomDetailsResponseData
                                                                    .fromJson(
                                                                        res);
                                                            provider
                                                                .getBomProductDetailsList
                                                                .clear(); // Clear the list before adding new items
                                                            if (getBomDetailsResponseData !=
                                                                    null &&
                                                                getBomDetailsResponseData
                                                                        .productDetails !=
                                                                    null) {
                                                              provider
                                                                  .getBomProductDetailsList
                                                                  .addAll(getBomDetailsResponseData
                                                                      .productDetails!);
                                                            }
                                                            bomAddtionalDialogueBox(
                                                                context,
                                                                CommonString
                                                                    .bomItem,
                                                                false,
                                                                false,
                                                                "",
                                                                "");
                                                          } on ApiError catch (e) {
                                                            print(
                                                                "Get BOM Details Consumption Api Fail: ${e.details}");
                                                            provider.showMessage(
                                                                MSG_TYPE.ERROR,
                                                                "Error while updating"
                                                                    .toString());
                                                          }
                                                        } else {
                                                          // Check if productId exists in consumptionReportingLocal
                                                          bool isProductIdInList = provider
                                                              .consumptionReportingLocal
                                                              .any((e) =>
                                                                  e.productId ==
                                                                  provider
                                                                      .consumptionproductNameId);
                                                          if (isProductIdInList) {
                                                            // Show a message if the productId is already in the list
                                                            provider.showMessage(
                                                                MSG_TYPE.ERROR,
                                                                "The product already added in list");
                                                          } else {
                                                            // Make the API call if productId is not in the list
                                                            try {
                                                              final res =
                                                                  await ApiService()
                                                                      .get(
                                                                apiEndpoint:
                                                                    Endpoints
                                                                        .init,
                                                                tx: TxnID
                                                                    .getBomAddtionalItem,
                                                                mandParams: {
                                                                  ApiKeys.productionRunGroupId:
                                                                      productionGroupRunid,
                                                                  ApiKeys.productId:
                                                                      provider
                                                                          .consumptionproductNameId,
                                                                },
                                                                addParams: {},
                                                              );
                                                              final getBomDetailsResponseData =
                                                                  getBom.GetBomDetailsResponseData
                                                                      .fromJson(
                                                                          res);
                                                              provider
                                                                  .getBomProductDetailsList
                                                                  .clear(); // Clear the list before adding new items
                                                              if (getBomDetailsResponseData !=
                                                                      null &&
                                                                  getBomDetailsResponseData
                                                                          .productDetails !=
                                                                      null) {
                                                                provider
                                                                    .getBomProductDetailsList
                                                                    .addAll(getBomDetailsResponseData
                                                                        .productDetails!);
                                                              }
                                                              bomAddtionalDialogueBox(
                                                                  context,
                                                                  CommonString
                                                                      .bomItem,
                                                                  false,
                                                                  false,
                                                                  "",
                                                                  "");
                                                            } on ApiError catch (i) {
                                                              print(
                                                                  "Get BOM Details Consumption Api Fail: ${i.details}");
                                                              provider.showMessage(
                                                                  MSG_TYPE
                                                                      .ERROR,
                                                                  i.details
                                                                      .toString());
                                                            }
                                                          }
                                                        }
                                                      }
                                                    },
                                                    textarea: CommonString.add,
                                                    color: mainColor,
                                                    fontColor: whiteColor),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ]),
                              ),
                            ),
                          ),
                // //Consumption Reporting  Name Field
                provider.consumptionReportingLocal.isNotEmpty
                    ? Padding(
                        padding:
                            const EdgeInsets.fromLTRB(25.0, 10.0, 25.0, 10.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(CommonString.consumptionReporting,
                                style: CommonStyle.BlackText16w600()),
                            widget.id != null &&
                                    completeReporting == true &&
                                    submitReporting == false
                                ? const SizedBox()
                                : provider.statusId != "PROD_GROUP_CREATED"
                                    ? const SizedBox()
                                    : Row(
                                        children: [
                                          XmpButton(
                                              onPressed: () async {
                                                try {
                                                  final res =
                                                      await ApiService().get(
                                                    apiEndpoint: Endpoints.init,
                                                    tx: TxnID.getAddScarp,
                                                    mandParams: {
                                                      ApiKeys.productionRunGroupId:
                                                          productionGroupRunid,
                                                    },
                                                    addParams: {},
                                                  );
                                                  final getBomDetailsResponseData =
                                                      getBom.GetBomDetailsResponseData
                                                          .fromJson(res);
                                                  provider
                                                      .getBomProductDetailsList
                                                      .clear(); // Clear the list before adding new items
                                                  if (getBomDetailsResponseData !=
                                                          null &&
                                                      getBomDetailsResponseData
                                                              .productDetails !=
                                                          null) {
                                                    provider
                                                        .getBomProductDetailsList
                                                        .addAll(
                                                            getBomDetailsResponseData
                                                                .productDetails!);
                                                  }
                                                  bomAddtionalScrapLumbsDetails(
                                                      context,
                                                      CommonString.addScrap,
                                                      false,
                                                      true,
                                                      "",
                                                      "");
                                                } on ApiError catch (e) {
                                                  print(
                                                      "Add Scrap BOM Details Consumption Api Fail: ${e.details}");
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      e.details.toString());
                                                }
                                              },
                                              textarea: CommonString.addLumps,
                                              color: mainColor,
                                              fontColor: whiteColor),
                                          const SizedBox(width: 20.0),
                                          XmpButton(
                                              onPressed: () async {
                                                try {
                                                  final res =
                                                      await ApiService().get(
                                                    apiEndpoint: Endpoints.init,
                                                    tx: TxnID
                                                        .getAddScarpDetails,
                                                    mandParams: {
                                                      ApiKeys.productionRunGroupId:
                                                          productionGroupRunid,
                                                      ApiKeys.facilityId:
                                                          facilityId.toString()
                                                    },
                                                    addParams: {},
                                                  );
                                                  final getSrapDetailsResponse =
                                                      ScrapDetailsResponseData
                                                          .fromJson(res);
                                                  provider.scrapDetails
                                                      .clear(); // Clear the list before adding new items
                                                  if (getSrapDetailsResponse !=
                                                          null &&
                                                      getSrapDetailsResponse
                                                              .scrapDetails !=
                                                          null) {
                                                    provider.scrapDetails.addAll(
                                                        getSrapDetailsResponse
                                                            .scrapDetails!);
                                                  }
                                                  addScrapDialogueBox(
                                                    context,
                                                    false,
                                                  );
                                                } on ApiError catch (e) {
                                                  print(
                                                      "Add Scrap BOM Details Consumption Api Fail: ${e.details}");
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      e.details.toString());
                                                }
                                              },
                                              textarea: CommonString.addScrap,
                                              color: mainColor,
                                              fontColor: whiteColor),
                                        ],
                                      ),
                          ],
                        ),
                      )
                    : const SizedBox(),
                // // Consumption Reporting Local Table
                provider.consumptionReportingLocal.isNotEmpty
                    ? Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                                10.0, 20.0, 10.0, 20.0),
                            child: Card(
                              elevation: 2,
                              child: Theme(
                                data: ThemeData(
                                  splashColor: Colors.transparent,
                                  highlightColor: Colors.transparent,
                                  hoverColor: Colors.transparent,
                                  focusColor: Colors.transparent,
                                ),
                                child: SizedBox(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: SizedBox(
                                      child: DataTable(
                                        dataTextStyle: const TextStyle(),
                                        border: TableBorder(
                                            verticalInside: BorderSide(
                                                color: xmpBorder, width: 0.5)),
                                        headingRowHeight: 50,
                                        sortColumnIndex: 1,
                                        columnSpacing: 32.0,
                                        dataRowHeight: 50,
                                        sortAscending: true,
                                        decoration: BoxDecoration(
                                          border: Border(
                                            top: BorderSide(
                                                width: 1.0,
                                                color: xmpTableHeader),
                                            bottom: BorderSide(
                                                width: 1.0,
                                                color: xmpTableHeader),
                                          ),
                                        ),
                                        headingRowColor:
                                            MaterialStateColor.resolveWith(
                                                (states) => xmpTableHeader),
                                        columns: <DataColumn>[
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(CommonString.serialNo,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(
                                                  CommonString.productIdName,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                          DataColumn(
                                            label: Flexible(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Text(CommonString.uom,
                                                    textAlign: TextAlign.center,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Flexible(
                                              flex: 1,
                                              child: Align(
                                                  alignment: Alignment.center,
                                                  child: Text(CommonString.type,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: CommonStyle
                                                          .BlackText14w600())),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Flexible(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Text(
                                                    CommonString.stdQuantity,
                                                    textAlign: TextAlign.center,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Flexible(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Text(CommonString.lumps,
                                                    textAlign: TextAlign.center,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Flexible(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Text(
                                                    CommonString.actualQty,
                                                    textAlign: TextAlign.center,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Flexible(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Text(CommonString.qoh,
                                                    textAlign: TextAlign.center,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                            ),
                                          ),
                                          DataColumn(
                                            label: Flexible(
                                              flex: 1,
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Text(CommonString.action,
                                                    textAlign: TextAlign.center,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                            ),
                                          ),
                                        ],
                                        rows: List.generate(
                                          provider.consumptionReportingLocal
                                                  .isEmpty
                                              ? 0
                                              : provider
                                                  .consumptionReportingLocal
                                                  .length,
                                          (i) {
                                            for (int j = 0;
                                                j <
                                                    provider
                                                        .consumptionReportingLocal
                                                        .length;
                                                j++) {
                                              double totalQtySum = 0.0;
                                              for (int s = 0;
                                                  s <
                                                      provider
                                                          .consumptionReportingLocal[
                                                              j]
                                                          .reportingLocal!
                                                          .length;
                                                  s++) {
                                                double totalNewStdQty = double
                                                            .tryParse(provider
                                                                    .consumptionReportingLocal[
                                                                        j]
                                                                    .reportingLocal![
                                                                        s]
                                                                    .newStdQty ??
                                                                '0') !=
                                                        0.0
                                                    ? double.tryParse(provider
                                                                .consumptionReportingLocal[
                                                                    j]
                                                                .reportingLocal![
                                                                    s]
                                                                .newStdQty ??
                                                            '0') ??
                                                        0.0
                                                    : double.tryParse(provider
                                                                .consumptionReportingLocal[j]
                                                                .reportingLocal![s]
                                                                .stdQty ??
                                                            '0') ??
                                                        0.0;

                                                totalQtySum += totalNewStdQty;
                                              }
                                              provider
                                                      .consumptionReportingLocal[j]
                                                      .stdQty =
                                                  totalQtySum
                                                      .toStringAsFixed(4);
                                              provider
                                                      .consumptionReportingLocal[j]
                                                      .newStdQty =
                                                  totalQtySum
                                                      .toStringAsFixed(4);
                                            }
                                            // Initialize totals outside the loop
                                            // Initialize totals outside the loop
                                            double totalScrapFactor = 0.0;
                                            double totalActualQty = 0.0;
                                            double overallTotalStdQty = 0.0;

                                            bool? hasAnyTrue = false;
                                            // Calculate the totals only if the list has more than one item
                                            if (provider
                                                    .consumptionReportingLocal
                                                    .length >
                                                1) {
                                              hasAnyTrue = provider
                                                  .consumptionReportingLocal
                                                  .any((product) =>
                                                      product
                                                          .reGrindedMaterial ==
                                                      true);
                                              totalScrapFactor = provider
                                                  .consumptionReportingLocal
                                                  .map((product) =>
                                                      double.tryParse(
                                                          product.scrapFactor ??
                                                              '0') ??
                                                      0.0)
                                                  .reduce((a, b) => a + b);
                                              overallTotalStdQty = provider
                                                  .consumptionReportingLocal
                                                  .map((product) {
                                                if (product.reGrindedMaterial ==
                                                    true) {
                                                  // If the product is regrinded material, treat its quantity as 0
                                                  return 0.0;
                                                } else {
                                                  // Otherwise, calculate the quantity based on newStdQty or stdQty
                                                  double newQty =
                                                      double.tryParse(product
                                                                  .newStdQty ??
                                                              '0') ??
                                                          0.0;
                                                  return newQty != 0
                                                      ? newQty
                                                      : (double.tryParse(
                                                              product.stdQty ??
                                                                  '0') ??
                                                          0.0);
                                                }
                                              }).reduce((a, b) => a + b);
                                              provider.consumptionReportingLocal
                                                  .forEach((product) {
                                                if (!product.hasManualInput) {
                                                  if (product.type !=
                                                      CommonString
                                                          .additionalItem) {
                                                    // Initialize stdQty as 0.0 by default
                                                    double stdQty = 0.0;
                                                    // Check if the product is marked as regrinded material
                                                    if (product
                                                            .reGrindedMaterial ==
                                                        true) {
                                                      stdQty =
                                                          0.0; // Treat as 0 if regrinded material
                                                    } else {
                                                      // Determine which quantity to use: newStdQty or stdQty
                                                      double newQty = double
                                                              .tryParse(product
                                                                      .newStdQty ??
                                                                  '0') ??
                                                          0.0;
                                                      stdQty = newQty != 0
                                                          ? newQty // Use newStdQty if it's not 0
                                                          : (double.tryParse(
                                                                  product.stdQty ??
                                                                      '0') ??
                                                              0.0); // Otherwise, use stdQty
                                                    }
                                                    // Parse scrapFactor
                                                    double scrapFactor =
                                                        double.tryParse(product
                                                                    .scrapFactor ??
                                                                '0') ??
                                                            0.0;
                                                    // Calculate expected actualQty as the sum of stdQty and scrapFactor
                                                    double expectedActualQty =
                                                        stdQty + scrapFactor;
                                                    // Update the actualQty text field with the calculated value
                                                    product.actualQty.text =
                                                        expectedActualQty
                                                            .toStringAsFixed(2);
                                                  }
                                                }
                                              });
                                              totalActualQty = provider
                                                  .consumptionReportingLocal
                                                  .map((product) =>
                                                      double.tryParse(product
                                                          .actualQty.text) ??
                                                      0.0)
                                                  .reduce((a, b) => a + b);
                                            } else if (provider
                                                .consumptionReportingLocal
                                                .isNotEmpty) {
                                              totalScrapFactor = double.parse(
                                                  provider
                                                          .consumptionReportingLocal[
                                                              0]
                                                          .scrapFactor ??
                                                      '0');
                                              totalActualQty = double.parse(
                                                  provider
                                                      .consumptionReportingLocal[
                                                          0]
                                                      .actualQty
                                                      .text);
                                              overallTotalStdQty = double.parse(
                                                  provider
                                                          .consumptionReportingLocal[
                                                              0]
                                                          .stdQty ??
                                                      '0');

                                              if (!provider
                                                  .consumptionReportingLocal[0]
                                                  .hasManualInput) {
                                                if (provider
                                                        .consumptionReportingLocal[
                                                            0]
                                                        .type !=
                                                    CommonString
                                                        .additionalItem) {
                                                  double stdQty =
                                                      double.tryParse(provider
                                                                  .consumptionReportingLocal[
                                                                      0]
                                                                  .stdQty ??
                                                              '0') ??
                                                          0.0;
                                                  double scrapFactor =
                                                      double.tryParse(provider
                                                                  .consumptionReportingLocal[
                                                                      0]
                                                                  .scrapFactor ??
                                                              '0') ??
                                                          0.0;
                                                  totalActualQty =
                                                      stdQty + scrapFactor;
                                                  provider
                                                          .consumptionReportingLocal[
                                                              0]
                                                          .actualQty
                                                          .text =
                                                      totalActualQty
                                                          .toStringAsFixed(4);
                                                }
                                              }
                                            }
                                            provider.totalScrapFactorConsum =
                                                totalScrapFactor
                                                    .toStringAsFixed(2);
                                            provider.totalActualQtyConsum =
                                                totalActualQty
                                                    .toStringAsFixed(2);

                                            provider.overallTotalStdQtyConsum =
                                                overallTotalStdQty
                                                    .toStringAsFixed(2);
                                            return DataRow(
                                              cells: [
                                                DataCell(
                                                  SizedBox(
                                                      width: 20,
                                                      child: Text(
                                                          textAlign:
                                                              TextAlign.center,
                                                          "${i + 1}",
                                                          style: CommonStyle
                                                              .BlackText14w500())),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 220,
                                                    child: Text(
                                                        textAlign:
                                                            TextAlign.left,
                                                        provider
                                                            .consumptionReportingLocal[
                                                                i]
                                                            .productIdName
                                                            .toString(),
                                                        style: CommonStyle
                                                            .BlackText14w500()),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 100,
                                                    child: Text(
                                                        textAlign:
                                                            TextAlign.left,
                                                        provider
                                                            .consumptionReportingLocal[
                                                                i]
                                                            .uom
                                                            .toString(),
                                                        style: CommonStyle
                                                            .BlackText14w500()),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    child: Text(
                                                        textAlign:
                                                            TextAlign.left,
                                                        provider
                                                            .consumptionReportingLocal[
                                                                i]
                                                            .type
                                                            .toString(),
                                                        style: CommonStyle
                                                            .BlackText14w500()),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 100,
                                                    child: Text(
                                                      textAlign:
                                                          TextAlign.center,
                                                      provider
                                                                  .consumptionReportingLocal[
                                                                      i]
                                                                  .reGrindedMaterial ==
                                                              false
                                                          ? provider
                                                              .consumptionReportingLocal[
                                                                  i]
                                                              .stdQty
                                                              .toString()
                                                          : "0",
                                                      style: CommonStyle
                                                          .BlackText14w500(),
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 100,
                                                    child: Text(
                                                        textAlign:
                                                            TextAlign.center,
                                                        provider
                                                            .consumptionReportingLocal[
                                                                i]
                                                            .scrapFactor!
                                                            .trimToFourDigit()
                                                            .toString(),
                                                        style: CommonStyle
                                                            .BlackText14w500()),
                                                  ),
                                                ),
                                                DataCell(
                                                  widget.id != null &&
                                                          completeReporting ==
                                                              true &&
                                                          submitReporting ==
                                                              false
                                                      ? SizedBox(
                                                          height: 40,
                                                          child: XmpTextField(
                                                            readOnly: true,
                                                            filledColor:
                                                                readOnlyFieldColor,
                                                            onChanged: (val) {},
                                                            controller: provider
                                                                .consumptionReportingLocal[
                                                                    i]
                                                                .actualQty,
                                                            textInputType:
                                                                const TextInputType
                                                                        .numberWithOptions(
                                                                    decimal:
                                                                        true),
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter
                                                                  .allow(RegExp(
                                                                      r'^\d{0,6}(\.\d{0,2})?'))
                                                            ],
                                                            style: CommonStyle
                                                                .BlackText14w500(),
                                                          ))
                                                      : SizedBox(
                                                          height: 40,
                                                          child: XmpTextField(
                                                            readOnly: widget
                                                                            .id !=
                                                                        null &&
                                                                    completeReporting ==
                                                                        true &&
                                                                    provider.statusId !=
                                                                        "PROD_GROUP_CREATED"
                                                                ? true
                                                                : false,
                                                            filledColor: widget
                                                                            .id !=
                                                                        null &&
                                                                    completeReporting ==
                                                                        true &&
                                                                    provider.statusId !=
                                                                        "PROD_GROUP_CREATED"
                                                                ? readOnlyFieldColor
                                                                : null,
                                                            onChanged: (val) {
                                                              if (val
                                                                  .isNotEmpty) {
                                                                provider
                                                                    .consumptionReportingLocal[
                                                                        i]
                                                                    .hasManualInput = true;
                                                                // Update the actualQty for the current index
                                                                val = provider
                                                                    .consumptionReportingLocal[
                                                                        i]
                                                                    .actualQty
                                                                    .text;
                                                                // Initialize totalActualQty//
                                                                double
                                                                    totalActualQty =
                                                                    0.0;
                                                                try {
                                                                  if (provider
                                                                          .consumptionReportingLocal
                                                                          .length >
                                                                      1) {
                                                                    // Multiple values: calculate the total including the newly entered value
                                                                    totalActualQty = provider
                                                                        .consumptionReportingLocal
                                                                        .map(
                                                                            (product) {
                                                                      if (product
                                                                          .actualQty
                                                                          .text
                                                                          .isEmpty) {
                                                                        // Handle empty actualQty
                                                                        return 0.0;
                                                                      }
                                                                      try {
                                                                        return double.tryParse(product.actualQty.text) ??
                                                                            0.0;
                                                                      } catch (e) {
                                                                        // Handle invalid input
                                                                        print(
                                                                            "Invalid input for actualQty: ${product.actualQty.text}");
                                                                        return 0.0;
                                                                      }
                                                                    }).reduce((a,
                                                                                b) =>
                                                                            a +
                                                                            b);
                                                                  } else {
                                                                    // Single value: check if the entered value is empty
                                                                    if (val
                                                                        .isEmpty) {
                                                                      totalActualQty =
                                                                          0.0;
                                                                    } else {
                                                                      totalActualQty =
                                                                          double.tryParse(val) ??
                                                                              0.0;
                                                                    }
                                                                  }
                                                                } catch (e) {
                                                                  // Handle any unexpected errors during parsing
                                                                  print(
                                                                      "Error calculating totalActualQty: $e");
                                                                  totalActualQty =
                                                                      0.0; // Set a default value in case of error
                                                                }
                                                                setState(() {
                                                                  // Update the displayed totalActualQty
                                                                  provider.totalActualQtyConsum =
                                                                      totalActualQty
                                                                          .toStringAsFixed(
                                                                              2);
                                                                });
                                                              }
                                                            },
                                                            controller: provider
                                                                .consumptionReportingLocal[
                                                                    i]
                                                                .actualQty,
                                                            textInputType:
                                                                const TextInputType
                                                                        .numberWithOptions(
                                                                    decimal:
                                                                        true),
                                                            inputFormatters: [
                                                              FilteringTextInputFormatter
                                                                  .allow(RegExp(
                                                                      r'^\d{0,6}(\.\d{0,2})?'))
                                                            ],
                                                            style: CommonStyle
                                                                .BlackText14w500(),
                                                          )),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 120,
                                                    child: Text(
                                                        textAlign:
                                                            TextAlign.center,
                                                        provider
                                                                    .consumptionReportingLocal[
                                                                        i]
                                                                    .qoh !=
                                                                null
                                                            ? provider
                                                                .consumptionReportingLocal[
                                                                    i]
                                                                .qoh
                                                                .toString()
                                                            : "",
                                                        style: CommonStyle
                                                            .BlackText14w500()),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                      child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      InkWell(
                                                        onTap: () async {
                                                          viewBomItem(
                                                              context,
                                                              CommonString
                                                                  .bomItem,
                                                              true,
                                                              provider
                                                                  .consumptionReportingLocal[
                                                                      i]
                                                                  .productId
                                                                  .toString(),
                                                              provider
                                                                  .consumptionReportingLocal[
                                                                      i]
                                                                  .productIdName
                                                                  .toString(),
                                                              provider
                                                                  .consumptionReportingLocal[
                                                                      i]
                                                                  .reportingLocal!);
                                                        },
                                                        child: Text(
                                                          "View",
                                                          style: CommonStyle
                                                              .MainText14w500Underline(),
                                                        ),
                                                      ),
                                                      const SizedBox(width: 10),
                                                      hasAnyTrue == false &&
                                                              submitReporting ==
                                                                  true &&
                                                              provider.statusId ==
                                                                  "PROD_GROUP_CREATED"
                                                          ? InkWell(
                                                              onTap: () {
                                                                showDialog(
                                                                    barrierDismissible:
                                                                        false,
                                                                    context:
                                                                        context,
                                                                    builder: (_) => XmpDialogBox(
                                                                        title: CommonString.delete,
                                                                        description: CommonString.deleteConfirm,
                                                                        onPress: () async {
                                                                          setState(
                                                                              () {
                                                                            if (provider.consumptionReportingLocal[i].addedNew ==
                                                                                true) {
                                                                              if (provider.consumptionReportingLocal[i].reGrindedMaterial == true) {
                                                                                for (int j = 0; j < provider.consumptionReportingLocal.length; j++) {
                                                                                  for (int s = 0; s < provider.consumptionReportingLocal[j].reportingLocal!.length; s++) {
                                                                                    setState(() {
                                                                                      provider.consumptionReportingLocal[j].reportingLocal![s].newStdQty = "0";
                                                                                    });
                                                                                  }
                                                                                }
                                                                              }
                                                                              provider.removeScrapQty(provider.consumptionReportingLocal[i].productId!);
                                                                              provider.consumptionReportingLocal.removeAt(i);
                                                                              Navigator.pop(context);
                                                                            } else {
                                                                              provider.removeConsumptionAPI(context, provider.consumptionReportingLocal[i].productId.toString(), i);
                                                                            }
                                                                          });
                                                                        },
                                                                        onCancel: () {
                                                                          setState(
                                                                              () {
                                                                            Navigator.pop(context);
                                                                          });
                                                                        }));
                                                              },
                                                              child: Text(
                                                                CommonString
                                                                    .remove,
                                                                style: CommonStyle
                                                                    .MainText14w500Underline(),
                                                              ),
                                                            )
                                                          : const SizedBox()
                                                    ],
                                                  )),
                                                ),
                                              ],
                                            );
                                          },
                                        )..add(DataRow(cells: [
                                            const DataCell(Text("")),
                                            const DataCell(Text("")),
                                            const DataCell(Text("")),
                                            DataCell(Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(CommonString.total,
                                                  textAlign: TextAlign.right,
                                                  style: CommonStyle
                                                      .BlackText16w600()),
                                            )),
                                            DataCell(Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                textAlign: TextAlign.right,
                                                provider
                                                    .overallTotalStdQtyConsum,
                                                style: CommonStyle
                                                    .BlackText16w600(),
                                              ),
                                            )),
                                            DataCell(Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                textAlign: TextAlign.right,
                                                provider.totalScrapFactorConsum
                                                    .toString(),
                                                style:
                                                    CommonStyle.RedText16w600(),
                                              ),
                                            )),
                                            DataCell(Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                textAlign: TextAlign.right,
                                                provider.totalActualQtyConsum
                                                    .toString(),
                                                style: CommonStyle
                                                    .GreenText16w600(),
                                              ),
                                            )),
                                            const DataCell(Text("")),
                                            const DataCell(Text(""))
                                          ])),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          provider.cancelScrap.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      25.0, 0.0, 0.0, 0.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(CommonString.scrapDetails,
                                          style: CommonStyle.BlackText16w600()),
                                    ],
                                  ),
                                )
                              : const SizedBox(),
                          provider.cancelScrap.isNotEmpty
                              ? Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      10.0, 20.0, 10.0, 20.0),
                                  child: Card(
                                    elevation: 2,
                                    child: Theme(
                                      data: ThemeData(
                                        splashColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                        hoverColor: Colors.transparent,
                                        focusColor: Colors.transparent,
                                      ),
                                      child: SizedBox(
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: SizedBox(
                                            child: DataTable(
                                                dataTextStyle:
                                                    const TextStyle(),
                                                border: TableBorder(
                                                    verticalInside: BorderSide(
                                                        color: xmpBorder,
                                                        width: 0.5)),
                                                headingRowHeight: 50,
                                                sortColumnIndex: 1,
                                                columnSpacing: 32.0,
                                                dataRowHeight: 50,
                                                sortAscending: true,
                                                decoration: BoxDecoration(
                                                  border: Border(
                                                    top: BorderSide(
                                                        width: 1.0,
                                                        color: xmpTableHeader),
                                                    bottom: BorderSide(
                                                        width: 1.0,
                                                        color: xmpTableHeader),
                                                  ),
                                                ),
                                                headingRowColor:
                                                    MaterialStateColor
                                                        .resolveWith((states) =>
                                                            xmpTableHeader),
                                                columns: <DataColumn>[
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString.serialNo,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString
                                                              .machineNo,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString
                                                              .productIdName,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString.grossWt,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString.netWt,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString.uom,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString
                                                              .accpetedQty,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString
                                                              .totalScrap,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString.unitCost,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString.location,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                  DataColumn(
                                                      label: Flexible(
                                                    flex: 1,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Text(
                                                          CommonString.action,
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: CommonStyle
                                                              .BlackText14w600()),
                                                    ),
                                                  )),
                                                ],
                                                rows: List.generate(
                                                    provider.cancelScrap.isEmpty
                                                        ? 0
                                                        : provider.cancelScrap
                                                            .length, (index) {
                                                  return DataRow(
                                                    cells: [
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment:
                                                              Alignment.center,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              "${index + 1}",
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .left,
                                                              provider
                                                                  .cancelScrap[
                                                                      index]
                                                                  .machineName
                                                                  .toString(),
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .left,
                                                              "${provider.cancelScrap[index].scrapProductName.toString()} [${provider.scrapDetails[index].scrapProductId.toString()}]",
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .left,
                                                              provider
                                                                  .cancelScrap[
                                                                      index]
                                                                  .grossWt
                                                                  .toString(),
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .left,
                                                              provider
                                                                  .cancelScrap[
                                                                      index]
                                                                  .netWt
                                                                  .toString(),
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .left,
                                                              provider
                                                                  .cancelScrap[
                                                                      index]
                                                                  .uomDesc
                                                                  .toString(),
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .left,
                                                              provider
                                                                  .cancelScrap[
                                                                      index]
                                                                  .totalQty
                                                                  .toString(),
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment:
                                                              Alignment.center,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              provider
                                                                          .cancelScrap[
                                                                              index]
                                                                          .totalScrapQty !=
                                                                      null
                                                                  ? provider
                                                                      .scrapDetails[
                                                                          index]
                                                                      .totalScrapQty
                                                                      .toString()
                                                                  : "0.0",
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment:
                                                              Alignment.center,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              provider
                                                                  .cancelScrap[
                                                                      index]
                                                                  .unitCost
                                                                  .toString(),
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(
                                                        SizedBox(
                                                            child: Align(
                                                          alignment:
                                                              Alignment.center,
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              provider
                                                                  .cancelScrap[
                                                                      index]
                                                                  .locationDesc
                                                                  .toString(),
                                                              style: CommonStyle
                                                                  .BlackText14w500()),
                                                        )),
                                                      ),
                                                      DataCell(SizedBox(
                                                        child: Align(
                                                            alignment: Alignment
                                                                .center,
                                                            child: InkWell(
                                                              onTap: () {
                                                                showDialog(
                                                                    barrierDismissible:
                                                                        false,
                                                                    context:
                                                                        context,
                                                                    builder: (_) => XmpDialogBox(
                                                                        title: CommonString.delete,
                                                                        description: CommonString.deleteConfirm,
                                                                        onPress: () async {
                                                                          setState(
                                                                              () {
                                                                            provider.deselectScrap(provider.cancelScrap[index]);
                                                                            Navigator.pop(context);
                                                                          });
                                                                        },
                                                                        onCancel: () {
                                                                          setState(
                                                                              () {
                                                                            Navigator.pop(context);
                                                                          });
                                                                        }));
                                                              },
                                                              child: Text(
                                                                CommonString
                                                                    .remove,
                                                                style: CommonStyle
                                                                    .MainText14w500Underline(),
                                                              ),
                                                            )),
                                                      )),
                                                    ],
                                                  );
                                                })),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                              : const SizedBox(),
                          provider.statusId == "PROD_GROUP_CREATED"
                              ? buildCreatedStatusWidgets(
                                  widget.id, context, provider)
                              : buildNonCreatedStatusWidgets(context, provider),
                        ],
                      )
                    : Column(
                        children: [
                          const SizedBox(height: 120),
                          nodataFounddata(),
                        ],
                      )
              ],
            ),
          ]),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: FloatingActionButton(
            backgroundColor: greyDividerColor,
            focusColor: greyDividerColor,
            onPressed: () {
              scrollToPosition();
              setState(() {});
            },
            child: Icon(
              _isAtTop
                  ? Icons.keyboard_arrow_down_outlined
                  : Icons.keyboard_arrow_up_outlined,
              color: blackColor,
            ),
          ),
        ),
      );
    });
  }

  // POP-UP for Bom - Addtional - Scrap Item
  bomAddtionalDialogueBox(BuildContext context, String valueName, bool editPage,
      bool scrap, productId, productName) {
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          late ScrollController scrollController;
          bool isAtTop = true;
          scrollController = ScrollController();
          scrollController.addListener(() {
            if (scrollController.offset >=
                scrollController.position.maxScrollExtent) {
              // Reached the bottom of the list
              isAtTop = false;
            } else if (scrollController.offset <=
                scrollController.position.minScrollExtent) {
              // Reached the top of the list
              isAtTop = true;
            }
          });
          void scrollToPositionSheet() {
            if (isAtTop) {
              scrollController.animateTo(
                scrollController.position.maxScrollExtent,
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
              );
            } else {
              scrollController.animateTo(
                0.0,
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
              );
            }
            isAtTop = !isAtTop;
          }

          return Consumer<ProductionReportingProvider>(
              builder: (context, provider, _) {
            return Center(
                child: SizedBox(
              width: XmpResponsive.isDesktop(context) ||
                      XmpResponsive.isTablet(context)
                  ? 1800
                  : 800,
              height: XmpResponsive.isDesktop(context) ||
                      XmpResponsive.isTablet(context)
                  ? provider.showMsgInPopUp
                      ? 700
                      : 650
                  : 600,
              child: Dialog(
                child: Shortcuts(
                  shortcuts: <LogicalKeySet, Intent>{
                    LogicalKeySet(LogicalKeyboardKey.escape):
                        const ActivateIntent(),
                  },
                  child: Actions(
                      actions: <Type, Action<Intent>>{
                        ActivateIntent: CallbackAction<Intent>(
                          onInvoke: (Intent intent) {
                            Navigator.of(context).pop();
                            return null;
                          },
                        ),
                      },
                      child: Focus(
                        autofocus: true,
                        child: Scaffold(
                          floatingActionButtonLocation:
                              FloatingActionButtonLocation.endFloat,
                          floatingActionButton: FloatingActionButton(
                            backgroundColor: greyDividerColor,
                            focusColor: greyDividerColor,
                            onPressed: () {
                              scrollToPositionSheet();
                            },
                            child: Icon(
                              isAtTop
                                  ? Icons.keyboard_arrow_down_outlined
                                  : Icons.keyboard_arrow_up_outlined,
                              color: blackColor,
                            ),
                          ),
                          body: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: SizedBox(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        border: Border.all(color: mainColor),
                                        borderRadius:
                                            BorderRadius.circular(5.0),
                                        color: greydividerColor),
                                    height: 40,
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 20),
                                          child: Text(
                                              scrap == false
                                                  ? editPage == false
                                                      ? "$valueName : ${provider.consumptionproductNameDesc}"
                                                          .toUpperCase()
                                                      : "$valueName : $productName"
                                                          .toUpperCase()
                                                  : CommonString.addScrap
                                                      .toUpperCase(),
                                              style:
                                                  CommonStyle.MainText16w600()),
                                        ),
                                        const Spacer(),
                                        InkWell(
                                            onTap: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Icon(
                                              Icons.cancel,
                                              color: mainColor,
                                            )),
                                        const SizedBox(width: 5.0)
                                      ],
                                    ),
                                  ),
                                  provider.showMsgInPopUp
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                              top: 10.0,
                                              left: 10.0,
                                              right: 10.0),
                                          child: Visibility(
                                            visible: provider.showMsgInPopUp,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: provider.msgType ==
                                                        MSG_TYPE.ERROR
                                                    ? xmpFailureArea
                                                    : xmpSuccessArea,
                                                borderRadius:
                                                    const BorderRadius.all(
                                                  Radius.circular(5.0),
                                                ),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 1.0,
                                                        horizontal: 16.0),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        provider.msgText!,
                                                        style: TextStyle(
                                                          color: provider
                                                                      .msgType ==
                                                                  MSG_TYPE.ERROR
                                                              ? xmpfailureMessage
                                                              : xmpSuccessMessage,
                                                          fontSize: 12.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        IconButton(
                                                          icon: Icon(
                                                            Icons.close,
                                                            color: provider
                                                                        .msgType ==
                                                                    MSG_TYPE
                                                                        .ERROR
                                                                ? xmpfailureMessage
                                                                : xmpSuccessMessage,
                                                            size: 15.0,
                                                          ),
                                                          onPressed: () {
                                                            provider
                                                                .removeMessagePopUp();
                                                          },
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  provider.getBomProductDetailsList.isNotEmpty
                                      ? Expanded(
                                          child: Container(
                                            margin: XmpResponsive.isDesktop(
                                                        context) ||
                                                    XmpResponsive.isTablet(
                                                        context)
                                                ? const EdgeInsets.all(10)
                                                : const EdgeInsets.all(0),
                                            color: XmpResponsive.isDesktop(
                                                        context) ||
                                                    XmpResponsive.isTablet(
                                                        context)
                                                ? xmpPrimeColor
                                                : xmpTableAreaColor,
                                            width: MediaQuery.of(context)
                                                .size
                                                .width,
                                            child: ListView(
                                                controller: scrollController,
                                                scrollDirection: Axis.vertical,
                                                children: [
                                                  Center(
                                                      child: Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                            .size
                                                            .width,
                                                    decoration:
                                                        const BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  8)),
                                                      boxShadow: <BoxShadow>[
                                                        BoxShadow(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.2),
                                                          blurRadius: 3.0,
                                                          offset:
                                                              Offset(0.0, 0.75),
                                                        ),
                                                      ],
                                                      color: whiteColor,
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
                                                      child:
                                                          SingleChildScrollView(
                                                              child: DataTable(
                                                                  horizontalMargin:
                                                                      0,
                                                                  headingRowHeight:
                                                                      40,
                                                                  columnSpacing:
                                                                      55.0,
                                                                  dataRowHeight:
                                                                      50,
                                                                  border: TableBorder(
                                                                      verticalInside: BorderSide(
                                                                          color:
                                                                              xmpBorder,
                                                                          width:
                                                                              0.5)),
                                                                  onSelectAll:
                                                                      (val) {
                                                                    provider
                                                                        .checkAll(
                                                                            val);
                                                                  },
                                                                  decoration:
                                                                      const BoxDecoration(
                                                                    border:
                                                                        Border(
                                                                      top: BorderSide(
                                                                          width:
                                                                              1.0,
                                                                          color: Color.fromRGBO(
                                                                              211,
                                                                              211,
                                                                              211,
                                                                              0.5)),
                                                                      bottom: BorderSide(
                                                                          width:
                                                                              1.0,
                                                                          color:
                                                                              Color(0x7ED3D3D3)),
                                                                    ),
                                                                  ),
                                                                  headingRowColor: MaterialStateColor.resolveWith((states) =>
                                                                      const Color
                                                                              .fromRGBO(
                                                                          248,
                                                                          248,
                                                                          249,
                                                                          1)),
                                                                  columns: <
                                                                      DataColumn>[
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .serialNo,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .machineNo,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .productIdName,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    if (editPage ==
                                                                        true)
                                                                      DataColumn(
                                                                          label:
                                                                              Flexible(
                                                                        flex: 1,
                                                                        child:
                                                                            Align(
                                                                          alignment:
                                                                              Alignment.center,
                                                                          child: Text(
                                                                              "${CommonString.actualQty} ${CommonString.allocated}",
                                                                              textAlign: TextAlign.center,
                                                                              style: CommonStyle.BlackText14w600()),
                                                                        ),
                                                                      )),

                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            "${CommonString.produced} ${CommonString.qty}",
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),

                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child: Text(
                                                                          CommonString
                                                                              .uom,
                                                                          textAlign: TextAlign
                                                                              .left,
                                                                          style:
                                                                              CommonStyle.BlackText14w600()),
                                                                    )),
                                                                    //  Individual Scrap qty
                                                                    if (scrap ==
                                                                        true)
                                                                      DataColumn(
                                                                          label:
                                                                              Flexible(
                                                                        flex: 1,
                                                                        child:
                                                                            Align(
                                                                          alignment:
                                                                              Alignment.center,
                                                                          child: Text(
                                                                              "Scrap Qty (Gram)",
                                                                              textAlign: TextAlign.center,
                                                                              style: CommonStyle.BlackText14w600()),
                                                                        ),
                                                                      )),
                                                                  ],
                                                                  rows: List.generate(
                                                                      provider.getBomProductDetailsList
                                                                              .isEmpty
                                                                          ? 0
                                                                          : provider
                                                                              .getBomProductDetailsList
                                                                              .length,
                                                                      (index) {
                                                                    double producedQty = double.parse(provider
                                                                        .getBomProductDetailsList[
                                                                            index]
                                                                        .quantityToProduce
                                                                        .toString());
                                                                    if (editPage) {
                                                                      provider
                                                                          .cancelButton
                                                                          .clear();
                                                                      provider.cancelButton =
                                                                          [];
                                                                      for (int i =
                                                                              0;
                                                                          i < provider.consumptionReportingLocal.length;
                                                                          i++) {
                                                                        if (provider.consumptionReportingLocal[i].productId ==
                                                                            productId) {
                                                                          for (int j = 0;
                                                                              j < provider.consumptionReportingLocal[i].reportingLocal!.length;
                                                                              j++) {
                                                                            if (provider.consumptionReportingLocal[i].reportingLocal![j].productId ==
                                                                                provider.getBomProductDetailsList[i].productId) {
                                                                              provider.selectProdRun(provider.getBomProductDetailsList[j]);
                                                                            }
                                                                          }
                                                                        }
                                                                      }
                                                                    }
                                                                    return DataRow(
                                                                      cells: [
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                "${index + 1}",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                provider.getBomProductDetailsList[index].machineNumber.toString(),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                "${provider.getBomProductDetailsList[index].productName.toString()} [${provider.getBomProductDetailsList[index].productId.toString()}]",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        if (editPage ==
                                                                            true)
                                                                          DataCell(
                                                                            SizedBox(
                                                                                height: 40,
                                                                                child: XmpTextField(controller: provider.getBomProductDetailsList[index].actualQtyAllowed, textInputType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}(\.\d{0,2})?'))], style: CommonStyle.BlackText14w500())),
                                                                          ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                producedQty.toStringAsFixed(2),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              width: 35,
                                                                              child: Align(
                                                                                alignment: Alignment.center,
                                                                                child: Text(textAlign: TextAlign.left, provider.getBomProductDetailsList[index].uom.toString(), style: CommonStyle.BlackText14w500()),
                                                                              )),
                                                                        ),
                                                                        if (scrap ==
                                                                            true)
                                                                          DataCell(
                                                                              SizedBox(
                                                                            height:
                                                                                40,
                                                                            child: XmpTextField(
                                                                                controller: provider
                                                                                    .getBomProductDetailsList[
                                                                                        index]
                                                                                    .scrapFactorTextField,
                                                                                textInputType: const TextInputType.numberWithOptions(
                                                                                    decimal:
                                                                                        true),
                                                                                inputFormatters: [
                                                                                  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}(\.\d{0,2})?'))
                                                                                ],
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                      ],
                                                                      selected: provider
                                                                          .cancelButton
                                                                          .contains(
                                                                              provider.getBomProductDetailsList[index]),
                                                                      onSelectChanged:
                                                                          (value) {
                                                                        if (value!) {
                                                                          provider
                                                                              .selectProdRun((provider.getBomProductDetailsList[index]));
                                                                        } else {
                                                                          provider
                                                                              .deselectProdRun((provider.getBomProductDetailsList[index]));
                                                                        }
                                                                      },
                                                                    );
                                                                  }))),
                                                    ),
                                                  )),
                                                ]),
                                          ),
                                        )
                                      : const SizedBox(),
                                  const SizedBox(height: 20.0),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      XmpButton(
                                          onPressed: () async {
                                            if (provider.reGrindedMaterial !=
                                                "YES") {
                                              if (valueName !=
                                                  CommonString.addScrap) {
                                                if (provider
                                                    .cancelButton.isNotEmpty) {
                                                  // This is for Bom and Addtional Item Adding Item
                                                  setState(() {
                                                    addBomCalculation(context,
                                                        provider, valueName);
                                                  });
                                                  Navigator.pop(context);
                                                } else {
                                                  provider.showMessagePopUp(
                                                      MSG_TYPE.ERROR,
                                                      "Please select any one item");
                                                }
                                              } else {
                                                if (provider
                                                    .cancelButton.isEmpty) {
                                                  provider.showMessagePopUp(
                                                    MSG_TYPE.ERROR,
                                                    "Please select any one item",
                                                  );
                                                } else if (provider.cancelButton
                                                    .any((element) =>
                                                        element.scrapFactorTextField
                                                                .text ==
                                                            null ||
                                                        element
                                                            .scrapFactorTextField
                                                            .text
                                                            .isEmpty)) {
                                                  provider.showMessagePopUp(
                                                    MSG_TYPE.ERROR,
                                                    "Please enter Qty for selected Scrap",
                                                  );
                                                } else {
                                                  // This is for the scrap factor calculations
                                                  scrapCalculation(
                                                      context, provider);
                                                }
                                              }
                                            } else {
                                              if (provider
                                                  .cancelButton.isNotEmpty) {
                                                setState(() {
                                                  double qty = double.tryParse(
                                                          provider
                                                              .consumptionquatityController
                                                              .text) ??
                                                      0;
                                                  // Calculate the standard quantity for the products
                                                  calculateStandardQuantity(
                                                      qty, provider);
                                                  // Calculate the final sum and results based on the standard quantity
                                                  calculateFinalSumAndResults(
                                                      qty, provider);
                                                  // Update the product details with the new calculations
                                                  updateProductDetails(
                                                      valueName, provider);
                                                  // Reset provider state to initial values
                                                  provider.resetProviderState();
                                                  // Close the current screen or dialog
                                                  Navigator.pop(context);
                                                });
                                              } else {
                                                provider.showMessagePopUp(
                                                    MSG_TYPE.ERROR,
                                                    "Please select any one item");
                                              }
                                            }
                                          },
                                          textarea: editPage == false
                                              ? "  ${CommonString.add}  "
                                              : "  ${CommonString.update}  ",
                                          color: mainColor,
                                          fontColor: whiteColor),
                                      editPage == false
                                          ? const SizedBox()
                                          : const SizedBox(width: 20.0),
                                      editPage == false
                                          ? const SizedBox()
                                          : XmpButton(
                                              onPressed: () {
                                                setState(() {
                                                  Navigator.pop(context);
                                                });
                                              },
                                              textarea:
                                                  " ${CommonString.cancel} ",
                                              color: xmpCancelButton,
                                              fontColor: xmpDefaultFont,
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )),
                ),
              ),
            ));
          });
        });
  }

  // POP-UP for Bom - Addtional - Scrap Item
  addScrapDialogueBox(BuildContext context, bool editPage) {
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          late ScrollController scrollController;
          bool isAtTop = true;
          scrollController = ScrollController();
          scrollController.addListener(() {
            if (scrollController.offset >=
                scrollController.position.maxScrollExtent) {
              // Reached the bottom of the list
              isAtTop = false;
            } else if (scrollController.offset <=
                scrollController.position.minScrollExtent) {
              // Reached the top of the list
              isAtTop = true;
            }
          });
          void scrollToPositionSheet() {
            if (isAtTop) {
              scrollController.animateTo(
                scrollController.position.maxScrollExtent,
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
              );
            } else {
              scrollController.animateTo(
                0.0,
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
              );
            }
            isAtTop = !isAtTop;
          }

          return Consumer<ProductionReportingProvider>(
              builder: (context, provider, _) {
            return Center(
                child: SizedBox(
              width: XmpResponsive.isDesktop(context) ||
                      XmpResponsive.isTablet(context)
                  ? 1800
                  : 800,
              height: XmpResponsive.isDesktop(context) ||
                      XmpResponsive.isTablet(context)
                  ? provider.showMsgInPopUp
                      ? 700
                      : 650
                  : 600,
              child: Dialog(
                child: Shortcuts(
                  shortcuts: <LogicalKeySet, Intent>{
                    LogicalKeySet(LogicalKeyboardKey.escape):
                        const ActivateIntent(),
                  },
                  child: Actions(
                      actions: <Type, Action<Intent>>{
                        ActivateIntent: CallbackAction<Intent>(
                          onInvoke: (Intent intent) {
                            Navigator.of(context).pop();
                            return null;
                          },
                        ),
                      },
                      child: Focus(
                        autofocus: true,
                        child: Scaffold(
                          floatingActionButtonLocation:
                              FloatingActionButtonLocation.endFloat,
                          floatingActionButton: FloatingActionButton(
                            backgroundColor: greyDividerColor,
                            focusColor: greyDividerColor,
                            onPressed: () {
                              scrollToPositionSheet();
                            },
                            child: Icon(
                              isAtTop
                                  ? Icons.keyboard_arrow_down_outlined
                                  : Icons.keyboard_arrow_up_outlined,
                              color: blackColor,
                            ),
                          ),
                          body: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: SizedBox(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        border: Border.all(color: mainColor),
                                        borderRadius:
                                            BorderRadius.circular(5.0),
                                        color: greydividerColor),
                                    height: 40,
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 20),
                                          child: Text(
                                              CommonString.addScrap
                                                  .toUpperCase(),
                                              style:
                                                  CommonStyle.MainText16w600()),
                                        ),
                                        const Spacer(),
                                        InkWell(
                                            onTap: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Icon(
                                              Icons.cancel,
                                              color: mainColor,
                                            )),
                                        const SizedBox(width: 5.0)
                                      ],
                                    ),
                                  ),
                                  provider.showMsgInPopUp
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                              top: 10.0,
                                              left: 10.0,
                                              right: 10.0),
                                          child: Visibility(
                                            visible: provider.showMsgInPopUp,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: provider.msgType ==
                                                        MSG_TYPE.ERROR
                                                    ? xmpFailureArea
                                                    : xmpSuccessArea,
                                                borderRadius:
                                                    const BorderRadius.all(
                                                  Radius.circular(5.0),
                                                ),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 1.0,
                                                        horizontal: 16.0),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        provider.msgText!,
                                                        style: TextStyle(
                                                          color: provider
                                                                      .msgType ==
                                                                  MSG_TYPE.ERROR
                                                              ? xmpfailureMessage
                                                              : xmpSuccessMessage,
                                                          fontSize: 12.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        IconButton(
                                                          icon: Icon(
                                                            Icons.close,
                                                            color: provider
                                                                        .msgType ==
                                                                    MSG_TYPE
                                                                        .ERROR
                                                                ? xmpfailureMessage
                                                                : xmpSuccessMessage,
                                                            size: 15.0,
                                                          ),
                                                          onPressed: () {
                                                            provider
                                                                .removeMessagePopUp();
                                                          },
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  provider.scrapDetails.isNotEmpty
                                      ? Expanded(
                                          child: Container(
                                            margin: XmpResponsive.isDesktop(
                                                        context) ||
                                                    XmpResponsive.isTablet(
                                                        context)
                                                ? const EdgeInsets.all(10)
                                                : const EdgeInsets.all(0),
                                            color: XmpResponsive.isDesktop(
                                                        context) ||
                                                    XmpResponsive.isTablet(
                                                        context)
                                                ? xmpPrimeColor
                                                : xmpTableAreaColor,
                                            width: MediaQuery.of(context)
                                                .size
                                                .width,
                                            child: ListView(
                                                controller: scrollController,
                                                scrollDirection: Axis.vertical,
                                                children: [
                                                  Center(
                                                      child: Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                            .size
                                                            .width,
                                                    decoration:
                                                        const BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  8)),
                                                      boxShadow: <BoxShadow>[
                                                        BoxShadow(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.2),
                                                          blurRadius: 3.0,
                                                          offset:
                                                              Offset(0.0, 0.75),
                                                        ),
                                                      ],
                                                      color: whiteColor,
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
                                                      child:
                                                          SingleChildScrollView(
                                                              child: DataTable(
                                                                  horizontalMargin:
                                                                      0,
                                                                  headingRowHeight:
                                                                      40,
                                                                  columnSpacing:
                                                                      55.0,
                                                                  dataRowHeight:
                                                                      50,
                                                                  border: TableBorder(
                                                                      verticalInside: BorderSide(
                                                                          color:
                                                                              xmpBorder,
                                                                          width:
                                                                              0.5)),
                                                                  onSelectAll:
                                                                      (val) {
                                                                    provider
                                                                        .checkAllScrap(
                                                                            val);
                                                                  },
                                                                  decoration:
                                                                      const BoxDecoration(
                                                                    border:
                                                                        Border(
                                                                      top: BorderSide(
                                                                          width:
                                                                              1.0,
                                                                          color: Color.fromRGBO(
                                                                              211,
                                                                              211,
                                                                              211,
                                                                              0.5)),
                                                                      bottom: BorderSide(
                                                                          width:
                                                                              1.0,
                                                                          color:
                                                                              Color(0x7ED3D3D3)),
                                                                    ),
                                                                  ),
                                                                  headingRowColor: MaterialStateColor.resolveWith((states) =>
                                                                      const Color
                                                                              .fromRGBO(
                                                                          248,
                                                                          248,
                                                                          249,
                                                                          1)),
                                                                  columns: <
                                                                      DataColumn>[
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .serialNo,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .machineNo,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .productIdName,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .grossWt,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .netWt,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .uom,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .accpetedQty,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .totalScrap,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .unitCost,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .location,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                  ],
                                                                  rows: List.generate(
                                                                      provider.scrapDetails
                                                                              .isEmpty
                                                                          ? 0
                                                                          : provider
                                                                              .scrapDetails
                                                                              .length,
                                                                      (index) {
                                                                    final scrap =
                                                                        provider
                                                                            .scrapDetails[index];
                                                                    final acceptedQtyText = scrap
                                                                        .totalQty
                                                                        .toString()
                                                                        .trim();
                                                                    final acceptedQty = acceptedQtyText
                                                                            .isEmpty
                                                                        ? 0.0
                                                                        : double.tryParse(acceptedQtyText) ??
                                                                            0.0;
                                                                    final grossWt =
                                                                        double.tryParse(scrap.grossWt.toString()) ??
                                                                            0.0;
                                                                    final netWt =
                                                                        double.tryParse(scrap.netWt.toString()) ??
                                                                            0.0;
// ✅ Correct formula: (GrossWt - NetWt) * AcceptedQty
                                                                    final totalScrapQty =
                                                                        (grossWt -
                                                                                netWt) *
                                                                            acceptedQty;
// ✅ If acceptedQty is 0, keep totalScrapQty as 0
                                                                    scrap
                                                                        .totalScrapQty = acceptedQty ==
                                                                            0
                                                                        ? "0.00"
                                                                        : totalScrapQty
                                                                            .toStringAsFixed(2);
                                                                    // ✅ Handle locationList
                                                                    if (scrap
                                                                                .locationList ==
                                                                            null ||
                                                                        scrap
                                                                            .locationList
                                                                            .isEmpty ||
                                                                        scrap.locationList.length >
                                                                            1) {
                                                                      scrap.locationDesc =
                                                                          CommonString
                                                                              .select;
                                                                      scrap.locationId =
                                                                          "";
                                                                    } else if (scrap
                                                                            .locationList
                                                                            .length ==
                                                                        1) {
                                                                      // If only one location, auto-assign
                                                                      scrap.locationDesc = scrap
                                                                          .locationList[
                                                                              0]
                                                                          .areaId
                                                                          .toString();
                                                                      scrap.locationId = scrap
                                                                          .locationList[
                                                                              0]
                                                                          .locationSeqId;
                                                                    }
                                                                    return DataRow(
                                                                      cells: [
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                "${index + 1}",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                provider.scrapDetails[index].machineName.toString(),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                "${provider.scrapDetails[index].scrapProductName.toString()} [${provider.scrapDetails[index].scrapProductId.toString()}]",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                provider.scrapDetails[index].grossWt.toString(),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                provider.scrapDetails[index].netWt.toString(),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                provider.scrapDetails[index].uomDesc.toString(),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                provider.scrapDetails[index].totalQty != null ? provider.scrapDetails[index].totalQty.toString() : "0.0",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                provider.scrapDetails[index].totalScrapQty != null ? provider.scrapDetails[index].totalScrapQty.toString() : "0.0",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                provider.scrapDetails[index].unitCost.toString(),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        //
                                                                        DataCell(
                                                                            SizedBox(
                                                                          height:
                                                                              40,
                                                                          child:
                                                                              Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child:
                                                                                XmpDropDown(
                                                                              items: [
                                                                                CommonString.select,
                                                                                ...List.generate(
                                                                                  provider.scrapDetails[index].locationList.length,
                                                                                  (i) {
                                                                                    return provider.scrapDetails[index].locationList[i].areaId.toString();
                                                                                  },
                                                                                )
                                                                              ],
                                                                              onChange: (val) {
                                                                                if (provider.scrapDetails[index].locationList.isNotEmpty) {
                                                                                  provider.scrapDetails[index].locationDesc = CommonString.select;
                                                                                  provider.scrapDetails[index].locationId = "";
                                                                                  if (val != CommonString.select) {
                                                                                    for (int i = 0; i < provider.scrapDetails[index].locationList.length; i++) {
                                                                                      if (val == provider.scrapDetails[index].locationList[i].areaId) {
                                                                                        setState(() {
                                                                                          provider.scrapDetails[index].locationDesc = provider.scrapDetails[index].locationList[i].areaId;
                                                                                          provider.scrapDetails[index].locationId = provider.scrapDetails[index].locationList[i].locationSeqId;
                                                                                        });
                                                                                      }
                                                                                    }
                                                                                  } else if (val == CommonString.select) {
                                                                                    setState(() {
                                                                                      provider.scrapDetails[index].locationDesc = CommonString.select;
                                                                                      provider.scrapDetails[index].locationId = "";
                                                                                    });
                                                                                  }
                                                                                }
                                                                              },
                                                                              selectedItem: provider.scrapDetails[index].locationDesc,
                                                                              requiredfield: true,
                                                                            ),
                                                                          ),
                                                                        )),
                                                                      ],
                                                                      selected: provider
                                                                          .cancelScrap
                                                                          .contains(
                                                                              provider.scrapDetails[index]),
                                                                      onSelectChanged:
                                                                          (value) {
                                                                        final acceptedQty =
                                                                            double.tryParse(provider.scrapDetails[index].totalQty.toString()) ??
                                                                                0.0;
                                                                        if (acceptedQty ==
                                                                            0) {
                                                                          // Show message and prevent selection
                                                                          provider.showMessagePopUp(
                                                                              MSG_TYPE.ERROR,
                                                                              "Accepted Qty cannot be empty or 0");
                                                                          return; // stop here, don’t select/deselect
                                                                        }
                                                                        // // 2️⃣ Check locationId
                                                                        // if (scrap.locationId ==
                                                                        //         null ||
                                                                        //     scrap.locationId!.isEmpty) {
                                                                        //   provider.showMessagePopUp(
                                                                        //       MSG_TYPE.ERROR,
                                                                        //       "Please select a location");
                                                                        //   return; // Stop selection
                                                                        // }
                                                                        if (value ==
                                                                            true) {
                                                                          provider
                                                                              .selectScrap(provider.scrapDetails[index]);
                                                                        } else {
                                                                          provider
                                                                              .deselectScrap(provider.scrapDetails[index]);
                                                                        }
                                                                      },
                                                                    );
                                                                  }))),
                                                    ),
                                                  )),
                                                ]),
                                          ),
                                        )
                                      : const SizedBox(),
                                  const SizedBox(height: 20.0),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      XmpButton(
                                          onPressed: () async {
                                            if (provider.cancelScrap.isEmpty) {
                                              provider.showMessagePopUp(
                                                  MSG_TYPE.ERROR,
                                                  "Please select atleast one product");
                                            } else {
                                              Navigator.pop(context);
                                            }
                                          },
                                          textarea: editPage == false
                                              ? "  ${CommonString.add}  "
                                              : "  ${CommonString.update}  ",
                                          color: mainColor,
                                          fontColor: whiteColor),
                                      editPage == false
                                          ? const SizedBox()
                                          : const SizedBox(width: 20.0),
                                      editPage == false
                                          ? const SizedBox()
                                          : XmpButton(
                                              onPressed: () {
                                                setState(() {
                                                  Navigator.pop(context);
                                                });
                                              },
                                              textarea:
                                                  " ${CommonString.cancel} ",
                                              color: xmpCancelButton,
                                              fontColor: xmpDefaultFont,
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )),
                ),
              ),
            ));
          });
        });
  }

// POP-UP for Bom - Addtional - Scrap Item
  bomAddtionalScrapLumbsDetails(BuildContext context, String valueName,
      bool editPage, bool scrap, productId, productName) {
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          late ScrollController scrollController;
          bool isAtTop = true;
          scrollController = ScrollController();
          scrollController.addListener(() {
            if (scrollController.offset >=
                scrollController.position.maxScrollExtent) {
              // Reached the bottom of the list
              isAtTop = false;
            } else if (scrollController.offset <=
                scrollController.position.minScrollExtent) {
              // Reached the top of the list
              isAtTop = true;
            }
          });
          void scrollToPositionSheet() {
            if (isAtTop) {
              scrollController.animateTo(
                scrollController.position.maxScrollExtent,
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
              );
            } else {
              scrollController.animateTo(
                0.0,
                duration: const Duration(seconds: 1),
                curve: Curves.easeInOut,
              );
            }
            isAtTop = !isAtTop;
          }

          return Consumer<ProductionReportingProvider>(
              builder: (context, provider, _) {
            return Center(
                child: SizedBox(
              width: XmpResponsive.isDesktop(context) ||
                      XmpResponsive.isTablet(context)
                  ? 1200
                  : 600,
              height: XmpResponsive.isDesktop(context) ||
                      XmpResponsive.isTablet(context)
                  ? provider.showMsgInPopUp
                      ? 500
                      : 450
                  : 450,
              child: Dialog(
                child: Shortcuts(
                  shortcuts: <LogicalKeySet, Intent>{
                    LogicalKeySet(LogicalKeyboardKey.escape):
                        const ActivateIntent(),
                  },
                  child: Actions(
                      actions: <Type, Action<Intent>>{
                        ActivateIntent: CallbackAction<Intent>(
                          onInvoke: (Intent intent) {
                            Navigator.of(context).pop();
                            return null;
                          },
                        ),
                      },
                      child: Focus(
                        autofocus: true,
                        child: Scaffold(
                          floatingActionButtonLocation:
                              FloatingActionButtonLocation.endFloat,
                          floatingActionButton: FloatingActionButton(
                            backgroundColor: greyDividerColor,
                            focusColor: greyDividerColor,
                            onPressed: () {
                              scrollToPositionSheet();
                            },
                            child: Icon(
                              isAtTop
                                  ? Icons.keyboard_arrow_down_outlined
                                  : Icons.keyboard_arrow_up_outlined,
                              color: blackColor,
                            ),
                          ),
                          body: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: SizedBox(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        border: Border.all(color: mainColor),
                                        borderRadius:
                                            BorderRadius.circular(5.0),
                                        color: greydividerColor),
                                    height: 40,
                                    child: Row(
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 20),
                                          child: Text(
                                              scrap == false
                                                  ? editPage == false
                                                      ? "$valueName : ${provider.consumptionproductNameDesc}"
                                                          .toUpperCase()
                                                      : "$valueName : $productName"
                                                          .toUpperCase()
                                                  : CommonString.addScrap
                                                      .toUpperCase(),
                                              style:
                                                  CommonStyle.MainText16w600()),
                                        ),
                                        const Spacer(),
                                        InkWell(
                                            onTap: () {
                                              Navigator.pop(context);
                                            },
                                            child: const Icon(
                                              Icons.cancel,
                                              color: mainColor,
                                            )),
                                        const SizedBox(width: 5.0)
                                      ],
                                    ),
                                  ),
                                  provider.showMsgInPopUp
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                              top: 10.0,
                                              left: 10.0,
                                              right: 10.0),
                                          child: Visibility(
                                            visible: provider.showMsgInPopUp,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: provider.msgType ==
                                                        MSG_TYPE.ERROR
                                                    ? xmpFailureArea
                                                    : xmpSuccessArea,
                                                borderRadius:
                                                    const BorderRadius.all(
                                                  Radius.circular(5.0),
                                                ),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 1.0,
                                                        horizontal: 16.0),
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        provider.msgText!,
                                                        style: TextStyle(
                                                          color: provider
                                                                      .msgType ==
                                                                  MSG_TYPE.ERROR
                                                              ? xmpfailureMessage
                                                              : xmpSuccessMessage,
                                                          fontSize: 12.0,
                                                        ),
                                                      ),
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .start,
                                                      children: [
                                                        IconButton(
                                                          icon: Icon(
                                                            Icons.close,
                                                            color: provider
                                                                        .msgType ==
                                                                    MSG_TYPE
                                                                        .ERROR
                                                                ? xmpfailureMessage
                                                                : xmpSuccessMessage,
                                                            size: 15.0,
                                                          ),
                                                          onPressed: () {
                                                            provider
                                                                .removeMessagePopUp();
                                                          },
                                                        ),
                                                      ],
                                                    )
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                  provider.getBomProductDetailsList.isNotEmpty
                                      ? Expanded(
                                          child: Container(
                                            margin: XmpResponsive.isDesktop(
                                                        context) ||
                                                    XmpResponsive.isTablet(
                                                        context)
                                                ? const EdgeInsets.all(10)
                                                : const EdgeInsets.all(0),
                                            color: XmpResponsive.isDesktop(
                                                        context) ||
                                                    XmpResponsive.isTablet(
                                                        context)
                                                ? xmpPrimeColor
                                                : xmpTableAreaColor,
                                            width: MediaQuery.of(context)
                                                .size
                                                .width,
                                            child: ListView(
                                                controller: scrollController,
                                                scrollDirection: Axis.vertical,
                                                children: [
                                                  Center(
                                                      child: Container(
                                                    width:
                                                        MediaQuery.of(context)
                                                            .size
                                                            .width,
                                                    decoration:
                                                        const BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  8)),
                                                      boxShadow: <BoxShadow>[
                                                        BoxShadow(
                                                          color: Color.fromRGBO(
                                                              0, 0, 0, 0.2),
                                                          blurRadius: 3.0,
                                                          offset:
                                                              Offset(0.0, 0.75),
                                                        ),
                                                      ],
                                                      color: whiteColor,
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
                                                      child:
                                                          SingleChildScrollView(
                                                              child: DataTable(
                                                                  horizontalMargin:
                                                                      0,
                                                                  headingRowHeight:
                                                                      40,
                                                                  columnSpacing:
                                                                      55.0,
                                                                  dataRowHeight:
                                                                      50,
                                                                  border: TableBorder(
                                                                      verticalInside: BorderSide(
                                                                          color:
                                                                              xmpBorder,
                                                                          width:
                                                                              0.5)),
                                                                  onSelectAll:
                                                                      (val) {
                                                                    provider
                                                                        .checkAll(
                                                                            val);
                                                                  },
                                                                  decoration:
                                                                      const BoxDecoration(
                                                                    border:
                                                                        Border(
                                                                      top: BorderSide(
                                                                          width:
                                                                              1.0,
                                                                          color: Color.fromRGBO(
                                                                              211,
                                                                              211,
                                                                              211,
                                                                              0.5)),
                                                                      bottom: BorderSide(
                                                                          width:
                                                                              1.0,
                                                                          color:
                                                                              Color(0x7ED3D3D3)),
                                                                    ),
                                                                  ),
                                                                  headingRowColor: MaterialStateColor.resolveWith((states) =>
                                                                      const Color
                                                                              .fromRGBO(
                                                                          248,
                                                                          248,
                                                                          249,
                                                                          1)),
                                                                  columns: <
                                                                      DataColumn>[
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .serialNo,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .machineNo,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            CommonString
                                                                                .productIdName,
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),
                                                                    if (editPage ==
                                                                        true)
                                                                      DataColumn(
                                                                          label:
                                                                              Flexible(
                                                                        flex: 1,
                                                                        child:
                                                                            Align(
                                                                          alignment:
                                                                              Alignment.center,
                                                                          child: Text(
                                                                              "${CommonString.actualQty} ${CommonString.allocated}",
                                                                              textAlign: TextAlign.center,
                                                                              style: CommonStyle.BlackText14w600()),
                                                                        ),
                                                                      )),

                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child:
                                                                          Align(
                                                                        alignment:
                                                                            Alignment.center,
                                                                        child: Text(
                                                                            "${CommonString.produced} ${CommonString.qty}",
                                                                            textAlign:
                                                                                TextAlign.center,
                                                                            style: CommonStyle.BlackText14w600()),
                                                                      ),
                                                                    )),

                                                                    DataColumn(
                                                                        label:
                                                                            Flexible(
                                                                      flex: 1,
                                                                      child: Text(
                                                                          CommonString
                                                                              .uom,
                                                                          textAlign: TextAlign
                                                                              .left,
                                                                          style:
                                                                              CommonStyle.BlackText14w600()),
                                                                    )),
                                                                    //  Individual Scrap qty
                                                                    if (scrap ==
                                                                        true)
                                                                      DataColumn(
                                                                          label:
                                                                              Flexible(
                                                                        flex: 1,
                                                                        child:
                                                                            Align(
                                                                          alignment:
                                                                              Alignment.center,
                                                                          child: Text(
                                                                              "Scrap Qty (Gram)",
                                                                              textAlign: TextAlign.center,
                                                                              style: CommonStyle.BlackText14w600()),
                                                                        ),
                                                                      )),
                                                                  ],
                                                                  rows: List.generate(
                                                                      provider.getBomProductDetailsList
                                                                              .isEmpty
                                                                          ? 0
                                                                          : provider
                                                                              .getBomProductDetailsList
                                                                              .length,
                                                                      (index) {
                                                                    double producedQty = double.parse(provider
                                                                        .getBomProductDetailsList[
                                                                            index]
                                                                        .quantityToProduce
                                                                        .toString());
                                                                    if (editPage) {
                                                                      provider
                                                                          .cancelButton
                                                                          .clear();
                                                                      provider.cancelButton =
                                                                          [];
                                                                      for (int i =
                                                                              0;
                                                                          i < provider.consumptionReportingLocal.length;
                                                                          i++) {
                                                                        if (provider.consumptionReportingLocal[i].productId ==
                                                                            productId) {
                                                                          for (int j = 0;
                                                                              j < provider.consumptionReportingLocal[i].reportingLocal!.length;
                                                                              j++) {
                                                                            if (provider.consumptionReportingLocal[i].reportingLocal![j].productId ==
                                                                                provider.getBomProductDetailsList[i].productId) {
                                                                              provider.selectProdRun(provider.getBomProductDetailsList[j]);
                                                                            }
                                                                          }
                                                                        }
                                                                      }
                                                                    }
                                                                    return DataRow(
                                                                      cells: [
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                "${index + 1}",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                provider.getBomProductDetailsList[index].machineNumber.toString(),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.centerLeft,
                                                                            child: Text(
                                                                                textAlign: TextAlign.left,
                                                                                "${provider.getBomProductDetailsList[index].productName.toString()} [${provider.getBomProductDetailsList[index].productId.toString()}]",
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        if (editPage ==
                                                                            true)
                                                                          DataCell(
                                                                            SizedBox(
                                                                                height: 40,
                                                                                child: XmpTextField(controller: provider.getBomProductDetailsList[index].actualQtyAllowed, textInputType: const TextInputType.numberWithOptions(decimal: true), inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}(\.\d{0,4})?'))], style: CommonStyle.BlackText14w500())),
                                                                          ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              child: Align(
                                                                            alignment:
                                                                                Alignment.center,
                                                                            child: Text(
                                                                                textAlign: TextAlign.center,
                                                                                producedQty.toStringAsFixed(4),
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                        ),
                                                                        DataCell(
                                                                          SizedBox(
                                                                              width: 35,
                                                                              child: Align(
                                                                                alignment: Alignment.center,
                                                                                child: Text(textAlign: TextAlign.left, provider.getBomProductDetailsList[index].uom.toString(), style: CommonStyle.BlackText14w500()),
                                                                              )),
                                                                        ),
                                                                        if (scrap ==
                                                                            true)
                                                                          DataCell(
                                                                              SizedBox(
                                                                            height:
                                                                                40,
                                                                            child: XmpTextField(
                                                                                controller: provider
                                                                                    .getBomProductDetailsList[
                                                                                        index]
                                                                                    .scrapFactorTextField,
                                                                                textInputType: const TextInputType.numberWithOptions(
                                                                                    decimal:
                                                                                        true),
                                                                                inputFormatters: [
                                                                                  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}(\.\d{0,4})?'))
                                                                                ],
                                                                                style: CommonStyle.BlackText14w500()),
                                                                          )),
                                                                      ],
                                                                      selected: provider
                                                                          .cancelButton
                                                                          .contains(
                                                                              provider.getBomProductDetailsList[index]),
                                                                      onSelectChanged:
                                                                          (value) {
                                                                        if (value!) {
                                                                          provider
                                                                              .selectProdRun((provider.getBomProductDetailsList[index]));
                                                                        } else {
                                                                          provider
                                                                              .deselectProdRun((provider.getBomProductDetailsList[index]));
                                                                        }
                                                                      },
                                                                    );
                                                                  }))),
                                                    ),
                                                  )),
                                                ]),
                                          ),
                                        )
                                      : const SizedBox(),
                                  const SizedBox(height: 20.0),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      XmpButton(
                                          onPressed: () async {
                                            if (provider.reGrindedMaterial !=
                                                "YES") {
                                              if (valueName !=
                                                  CommonString.addScrap) {
                                                if (provider
                                                    .cancelButton.isNotEmpty) {
                                                  // This is for Bom and Addtional Item Adding Item
                                                  setState(() {
                                                    addBomlumbsCalculation(
                                                        context,
                                                        provider,
                                                        valueName);
                                                  });
                                                  Navigator.pop(context);
                                                } else {
                                                  provider.showMessagePopUp(
                                                      MSG_TYPE.ERROR,
                                                      "Please select any one item");
                                                }
                                              } else {
                                                if (provider
                                                    .cancelButton.isEmpty) {
                                                  provider.showMessagePopUp(
                                                    MSG_TYPE.ERROR,
                                                    "Please select any one item",
                                                  );
                                                } else if (provider.cancelButton
                                                    .any((element) =>
                                                        element.scrapFactorTextField
                                                                .text ==
                                                            null ||
                                                        element
                                                            .scrapFactorTextField
                                                            .text
                                                            .isEmpty)) {
                                                  provider.showMessagePopUp(
                                                    MSG_TYPE.ERROR,
                                                    "Please enter Qty for selected Scrap",
                                                  );
                                                } else {
                                                  // This is for the scrap factor calculations
                                                  scrapCalculation(
                                                      context, provider);
                                                }
                                              }
                                            } else {
                                              if (provider
                                                  .cancelButton.isNotEmpty) {
                                                setState(() {
                                                  double qty = double.tryParse(
                                                          provider
                                                              .consumptionquatityController
                                                              .text) ??
                                                      0;
                                                  // Calculate the standard quantity for the products
                                                  calculateStandardQuantity(
                                                      qty, provider);
                                                  // Calculate the final sum and results based on the standard quantity
                                                  calculateFinalSumAndResults(
                                                      qty, provider);
                                                  // Update the product details with the new calculations
                                                  updateProductDetails(
                                                      valueName, provider);
                                                  // Reset provider state to initial values
                                                  provider.resetProviderState();
                                                  // Close the current screen or dialog
                                                  Navigator.pop(context);
                                                });
                                              } else {
                                                // Show error message if no item is selected
                                                provider.showMessagePopUp(
                                                    MSG_TYPE.ERROR,
                                                    "Please select any one item");
                                              }
                                            }
                                          },
                                          textarea: editPage == false
                                              ? "  ${CommonString.add}  "
                                              : "  ${CommonString.update}  ",
                                          color: mainColor,
                                          fontColor: whiteColor),
                                      editPage == false
                                          ? const SizedBox()
                                          : const SizedBox(width: 20.0),
                                      editPage == false
                                          ? const SizedBox()
                                          : XmpButton(
                                              onPressed: () {
                                                setState(() {
                                                  Navigator.pop(context);
                                                });
                                              },
                                              textarea:
                                                  " ${CommonString.cancel} ",
                                              color: xmpCancelButton,
                                              fontColor: xmpDefaultFont,
                                            ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )),
                ),
              ),
            ));
          });
        });
  }
}
