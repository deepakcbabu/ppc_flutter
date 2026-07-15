// ignore_for_file: list_remove_unrelated_type, unused_local_variable, duplicate_ignore, unnecessary_null_comparison, use_build_context_synchronously, avoid_print, prefer_interpolation_to_compose_strings

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suja_flutter/common_widgets/common_text_tip_widget.dart';
import 'package:suja_flutter/view/productionReporting/response_model/tool_list_response.dart';
import 'package:intl/intl.dart';
import 'package:suja_flutter/view/productionReporting/utilis/create_Reporting_utilis.dart';
import '/common_constants/constants.dart';
import '/common_model/ApiError.dart';
import '/common_network/service.dart';
import '/common_widgets/XmpTextArea.dart';
import '/utils/shared_prefs.dart';
import '/view/loginScreen/screens/login_page.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/common_themes/xmp_dialog_box.dart';
import '/common_themes/xmp_textfield.dart';
import '/common_widgets/xmp_dropdown.dart';
import '/utils/common_function.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/productionReporting/api_provider/reporting_api_provider.dart';
import '/view/productionReporting/response_model/inbuilt_model.dart';
import 'package:provider/provider.dart';

class CreateAndViewProductionReporting extends StatefulWidget {
  final String? id;
  const CreateAndViewProductionReporting({Key? key, this.id}) : super(key: key);

  @override
  State<CreateAndViewProductionReporting> createState() =>
      _CreateAndViewProductionReportingState();
}

class _CreateAndViewProductionReportingState
    extends State<CreateAndViewProductionReporting> {
  // Extra Paramter for Adding Calculation
  String? totalProducedWtKg = '0.0';
  String? totalRejectedWtKg = '0.0';
  late ScrollController _scrollController;
  bool _isAtTop = true;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.primaryFocus?.unfocus();
    ProductionReportingProvider provider =
        context.read<ProductionReportingProvider>();
    sharedPrefsData();
    Timer.run(() {
      provider.clearConsumption();
      if (widget.id == null && productionGroupRunid == "") {
        provider.allClearField();
        provider.facilityDropdownApi(context, false, false);
      } else {
        provider.editReportingApi(context);
      }
      provider.shiftDropdownApi(context, false);
      getTodayDate();
    });

    _scrollController = ScrollController();
    _scrollController.addListener(() {
      if (_scrollController.offset >=
          _scrollController.position.maxScrollExtent) {
        _isAtTop = false;
      } else if (_scrollController.offset <=
          _scrollController.position.minScrollExtent) {
        _isAtTop = true;
      }
    });
  }

  sharedPrefsData() async {
    productionGroupRunid = await SharedPrefs.getProductionRunId;
    facilityId = await SharedPrefs.getFacility;
    completeReporting = SharedPrefs.getmenuPRCOMPLETE;
    cancelReporting = SharedPrefs.getmenuPRCANCEL;
    submitReporting = SharedPrefs.getmenuPRSUBMIT;
    createReporting = SharedPrefs.getmenuPRCREATE;
  }

  getTodayDate() async {
    ProductionReportingProvider provider =
        context.read<ProductionReportingProvider>();
    setState(() {
      provider.createDateController.text =
          DateFormat('dd/MM/yyyy').format(DateTime.now());
      provider.createApiDateController.text =
          DateFormat('yyyy-MM-dd 00:00:00.000').format(DateTime.now());
      provider.getTodayDateParameter =
          DateFormat('yyyy-MM-dd').format(DateTime.now());
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void scrollToPosition() {
    if (_isAtTop) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
    } else {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(seconds: 1),
        curve: Curves.easeInOut,
      );
    }
    _isAtTop = !_isAtTop;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionReportingProvider>(
        builder: (context, provider, _) {
      return Scaffold(
        backgroundColor: homepagecolor,
        body: ListView(
          controller: _scrollController,
          children: [
            Column(children: [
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
                                      color: provider.msgType == MSG_TYPE.ERROR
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
                        Navigator.pushNamed(
                            context, "suja/productionreporting/search");
                      },
                      icon: const Icon(Icons.arrow_back_ios, size: 16)),
                  Text(
                      widget.id != null && completeReporting == true
                          ? "${CommonString.viewProductionReporting} [${widget.id.toString()}]"
                          : CommonString.createProductionReporting,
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
                      : Padding(
                          padding:
                              const EdgeInsets.only(right: 20.0, left: 20.0),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  right: 20.0,
                                  left: 20.0,
                                  top: 20.0,
                                  bottom: 10.0),
                              child: Column(
                                children: [
                                  GridView(
                                    shrinkWrap: true,
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount:
                                                XmpResponsive.isDesktop(context)
                                                    ? 5
                                                    : XmpResponsive.isTablet(
                                                            context)
                                                        ? 4
                                                        : 1,
                                            mainAxisExtent: 80,
                                            crossAxisSpacing: 20,
                                            mainAxisSpacing: 0),
                                    children: [
                                      // Date Filed
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              RichText(
                                                text: TextSpan(
                                                  text: CommonString.date,
                                                  style: CommonStyle
                                                      .MainText14w400(),
                                                  children: [
                                                    TextSpan(
                                                        text: " *",
                                                        style: TextStyle(
                                                            color:
                                                                xmpfailureMessage))
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4.0),
                                          XmpTextField(
                                            readOnly: true,
                                            filledColor: readOnlyFieldColor,
                                            suffixicon: const Icon(
                                              Icons.calendar_month,
                                              color: mainColor,
                                            ),
                                            controller:
                                                provider.createDateController,
                                          ),
                                        ],
                                      ),
                                      // Facility Field
                                      XmpDropDown(
                                        items: [
                                          CommonString.select,
                                          ...List.generate(
                                            provider.facilityList.length,
                                            (index) {
                                              return provider
                                                  .facilityList[index]
                                                  .facilityName
                                                  .toString();
                                            },
                                          )
                                        ],
                                        onChange: (val) {
                                          if (provider
                                              .facilityList.isNotEmpty) {
                                            if (val != CommonString.select) {
                                              provider.createWorkCenterDesc =
                                                  CommonString.select;
                                              provider.createWorkCenterId = "";
                                              provider.createShiftDesc =
                                                  CommonString.select;
                                              provider.createShiftId = "";
                                              provider.createShiftStartTimeApi =
                                                  "";
                                              provider.createShiftEndTimeApi =
                                                  "";
                                              provider.createShiftStartTimeUI =
                                                  "";
                                              provider.createShiftEndTimeUI =
                                                  "";
                                              provider.createMachineNumberDesc =
                                                  CommonString.select;
                                              provider.createMachineNumberId =
                                                  "";
                                              provider.createProductDesc =
                                                  CommonString.select;
                                              provider.createProductId = "";

                                              provider.operatorDesc =
                                                  CommonString.select;
                                              provider.operatorId = "";
                                              provider.inspectedDesc =
                                                  CommonString.select;
                                              provider.inspectedId = "";
                                              provider.toolList = [];
                                              provider.selectedTools = [];
                                              provider.qaList = [];
                                              provider.workerList = [];
                                              provider.createaccepetedUOM = "";
                                              provider.createrejectedUOM = "";
                                              provider.createUnitWeight = "";
                                              provider.createaccepetedController
                                                  .text = "";
                                              provider.createPlanController
                                                  .text = "";
                                              provider
                                                  .createdRejectedQtyController
                                                  .text = "";
                                              provider.workCenterList = [];
                                              provider.machineNumberList = [];
                                              provider.productDetailsList = [];
                                              for (int i = 0;
                                                  i <
                                                      provider
                                                          .facilityList.length;
                                                  i++) {
                                                if (val ==
                                                    provider.facilityList[i]
                                                        .facilityName) {
                                                  setState(() {
                                                    provider.createFacilityDesc =
                                                        provider.facilityList[i]
                                                            .facilityName;
                                                    provider.createFacilityId =
                                                        provider.facilityList[i]
                                                            .facilityId;
                                                    provider
                                                        .workcenterDropdownApi(
                                                            context,
                                                            provider
                                                                .createFacilityId
                                                                .toString(),
                                                            false,
                                                            false);
                                                  });
                                                }
                                              }
                                            } else if (val ==
                                                CommonString.select) {
                                              setState(() {
                                                provider.createFacilityDesc =
                                                    CommonString.select;
                                                provider.createFacilityId = "";
                                                provider.createWorkCenterDesc =
                                                    CommonString.select;
                                                provider.createWorkCenterId =
                                                    "";
                                                provider.createShiftDesc =
                                                    CommonString.select;
                                                provider.createShiftId = "";
                                                provider.createMachineNumberDesc =
                                                    CommonString.select;
                                                provider.createMachineNumberId =
                                                    "";
                                                provider.createShiftStartTimeApi =
                                                    "";
                                                provider.createShiftEndTimeApi =
                                                    "";
                                                provider.createShiftStartTimeUI =
                                                    "";
                                                provider.createShiftEndTimeUI =
                                                    "";
                                                provider.createProductDesc =
                                                    CommonString.select;
                                                provider.createProductId = "";
                                                provider.createaccepetedUOM =
                                                    "";

                                                provider.operatorDesc =
                                                    CommonString.select;
                                                provider.operatorId = "";
                                                provider.inspectedDesc =
                                                    CommonString.select;
                                                provider.inspectedId = "";
                                                provider.toolList = [];
                                                provider.selectedTools = [];
                                                provider.qaList = [];
                                                provider.workerList = [];
                                                provider.createrejectedUOM = "";
                                                provider.createUnitWeight = "";
                                                provider
                                                    .createaccepetedController
                                                    .text = "";
                                                provider.createPlanController
                                                    .text = "";
                                                provider
                                                    .createdRejectedQtyController
                                                    .text = "";
                                                provider.workCenterList = [];

                                                provider.machineNumberList = [];
                                                provider.productDetailsList =
                                                    [];
                                              });
                                            }
                                          }
                                        },
                                        selectedItem:
                                            provider.createFacilityDesc,
                                        readOnly: provider
                                                .createReportingLocalTable
                                                .isEmpty
                                            ? false
                                            : true,
                                        labeltext: CommonString.facility,
                                        requiredfield: true,
                                      ),
                                      // Work Center Field
                                      XmpDropDown(
                                        items: [
                                          CommonString.select,
                                          ...List.generate(
                                            provider.workCenterList.length,
                                            (index) {
                                              return provider
                                                  .workCenterList[index]
                                                  .workCenterDescription
                                                  .toString();
                                            },
                                          )
                                        ],
                                        onChange: (val) {
                                          if (provider
                                              .workCenterList.isNotEmpty) {
                                            provider.operatorDesc =
                                                CommonString.select;
                                            provider.operatorId = "";
                                            provider.inspectedDesc =
                                                CommonString.select;
                                            provider.inspectedId = "";

                                            provider.qaList = [];
                                            provider.workerList = [];
                                            if (val != CommonString.select) {
                                              for (int i = 0;
                                                  i <
                                                      provider.workCenterList
                                                          .length;
                                                  i++) {
                                                if (val ==
                                                    provider.workCenterList[i]
                                                        .workCenterDescription) {
                                                  setState(() {
                                                    provider.createWorkCenterDesc =
                                                        provider
                                                            .workCenterList[i]
                                                            .workCenterDescription
                                                            .toString();
                                                    provider.createWorkCenterId =
                                                        provider
                                                            .workCenterList[i]
                                                            .workCenterId
                                                            .toString();

                                                    provider.machineDropdownApi(
                                                        context,
                                                        provider
                                                            .createFacilityId
                                                            .toString(),
                                                        provider
                                                            .createWorkCenterId
                                                            .toString());
                                                    provider
                                                        .operatorInspectedByApi(
                                                            context,
                                                            provider
                                                                .createWorkCenterId
                                                                .toString());
                                                  });
                                                }
                                              }
                                            } else if (val ==
                                                CommonString.select) {
                                              setState(() {
                                                provider.createWorkCenterDesc =
                                                    CommonString.select;
                                                provider.createWorkCenterId =
                                                    "";

                                                provider.operatorDesc =
                                                    CommonString.select;
                                                provider.operatorId = "";
                                                provider.qaList = [];
                                                provider.workerList = [];
                                                provider.inspectedDesc =
                                                    CommonString.select;
                                                provider.inspectedId = "";
                                              });
                                            }
                                          }
                                        },
                                        selectedItem:
                                            provider.createWorkCenterDesc,
                                        readOnly: provider
                                                .createReportingLocalTable
                                                .isEmpty
                                            ? false
                                            : true,
                                        labeltext: CommonString.workCenter,
                                        requiredfield: true,
                                      ),
                                      // Shift Field
                                      XmpDropDown(
                                        items: [
                                          CommonString.select,
                                          ...List.generate(
                                            provider.shiftList.length,
                                            (index) {
                                              return provider
                                                  .shiftList[index].description
                                                  .toString();
                                            },
                                          )
                                        ],
                                        onChange: (val) {
                                          if (provider.shiftList.isNotEmpty) {
                                            if (val != CommonString.select) {
                                              for (int i = 0;
                                                  i < provider.shiftList.length;
                                                  i++) {
                                                if (val ==
                                                    provider.shiftList[i]
                                                        .description) {
                                                  setState(() {
                                                    provider.getNextDayDateParameter =
                                                        DateFormat('yyyy-MM-dd')
                                                            .format(DateTime
                                                                    .now()
                                                                .add(const Duration(
                                                                    days: 1)));
                                                    provider.createShiftDesc =
                                                        provider.shiftList[i]
                                                            .description;
                                                    provider.createShiftId =
                                                        provider.shiftList[i]
                                                            .shiftId;
                                                    provider.createShiftStartTimeUI =
                                                        provider.shiftList[i]
                                                            .startTime
                                                            .toString()
                                                            .substring(0, 5);
                                                    if (val == "Night Shift") {
                                                      // Declare the boolean variable for night shift condition
                                                      bool
                                                          nightShiftWithin12am =
                                                          false;
                                                      final DateTime now =
                                                          DateTime.now();
                                                      final int currentHour =
                                                          now.hour;
                                                      // Check if the current time is between 7:00 PM and 11:59 PM
                                                      if (currentHour >= 19 &&
                                                          currentHour <= 23) {
                                                        nightShiftWithin12am =
                                                            true;
                                                      } else {
                                                        nightShiftWithin12am =
                                                            false;
                                                      }
                                                      // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                                      if (nightShiftWithin12am) {
                                                        provider.createShiftStartTimeApi =
                                                            "${provider.getTodayDateParameter} ${provider.createShiftStartTimeUI}:00";

                                                        provider.createShiftEndTimeUI =
                                                            provider
                                                                .shiftList[i]
                                                                .endTime
                                                                .toString()
                                                                .substring(
                                                                    0, 5);
                                                        provider.createShiftEndTimeApi =
                                                            "${provider.tomorrowDateParameter} ${provider.createShiftEndTimeUI!}:00";
                                                      } else {
                                                        provider.createShiftStartTimeApi =
                                                            "${provider.yesterdayDateParameter} ${provider.createShiftStartTimeUI}:00";

                                                        provider.createShiftEndTimeUI =
                                                            provider
                                                                .shiftList[i]
                                                                .endTime
                                                                .toString()
                                                                .substring(
                                                                    0, 5);
                                                        provider.createShiftEndTimeApi =
                                                            "${provider.getTodayDateParameter} ${provider.createShiftEndTimeUI!}:00";
                                                      }
                                                    } else {
                                                      provider.createShiftStartTimeApi =
                                                          "${provider.getTodayDateParameter} ${provider.createShiftStartTimeUI!}:00";

                                                      provider.createShiftEndTimeUI =
                                                          provider.shiftList[i]
                                                              .endTime
                                                              .toString()
                                                              .substring(0, 5);
                                                      provider.createShiftEndTimeApi =
                                                          "${provider.getTodayDateParameter} ${provider.createShiftEndTimeUI!}:00";
                                                    }
                                                    final startApiTimeString =
                                                        provider
                                                            .createShiftStartTimeUI
                                                            .toString();
                                                    final endApiTimeString =
                                                        provider
                                                            .createShiftEndTimeUI
                                                            .toString();
                                                    provider.minDayTime =
                                                        provider.parseTimeOfDay(
                                                            startApiTimeString);
                                                    provider.maxDayTime =
                                                        provider.parseTimeOfDay(
                                                            endApiTimeString);
                                                  });
                                                }
                                              }
                                            } else if (val ==
                                                CommonString.select) {
                                              setState(() {
                                                provider.createShiftDesc =
                                                    CommonString.select;
                                                provider.createShiftId = "";
                                                provider.createShiftStartTimeApi =
                                                    "";
                                                provider.createShiftEndTimeApi =
                                                    "";
                                                provider.createShiftStartTimeUI =
                                                    "";
                                                provider.createShiftEndTimeUI =
                                                    "";
                                              });
                                            }
                                          }
                                        },
                                        selectedItem: provider.createShiftDesc,
                                        readOnly: provider
                                                .createReportingLocalTable
                                                .isEmpty
                                            ? false
                                            : true,
                                        labeltext: CommonString.shift,
                                        requiredfield: true,
                                      ),
                                      // Machine Number Field
                                      XmpDropDown(
                                        items: [
                                          CommonString.select,
                                          ...List.generate(
                                            provider.machineNumberList.length,
                                            (index) {
                                              return provider
                                                  .machineNumberList[index]
                                                  .description
                                                  .toString();
                                            },
                                          )
                                        ],
                                        onChange: (val) {
                                          if (provider
                                              .machineNumberList.isNotEmpty) {
                                            if (val != CommonString.select) {
                                              provider.createProductDesc =
                                                  CommonString.select;

                                              provider.selectedTools = [];
                                              provider.toolList = [];
                                              provider.createProductId = "";
                                              provider.createaccepetedUOM = "";
                                              provider.createrejectedUOM = "";
                                              provider.createUnitWeight = "";
                                              provider.createaccepetedController
                                                  .text = "";
                                              provider.createPlanController
                                                  .text = "";
                                              provider
                                                  .createdRejectedQtyController
                                                  .text = "";
                                              provider.productDetailsList = [];
                                              for (int i = 0;
                                                  i <
                                                      provider.machineNumberList
                                                          .length;
                                                  i++) {
                                                if (val ==
                                                    provider
                                                        .machineNumberList[i]
                                                        .description) {
                                                  setState(() {
                                                    provider.createMachineNumberDesc =
                                                        provider
                                                            .machineNumberList[
                                                                i]
                                                            .description;
                                                    provider.createMachineNumberId =
                                                        provider
                                                            .machineNumberList[
                                                                i]
                                                            .workEffortId;
                                                    provider.productDetailDropdownApi(
                                                        context,
                                                        provider
                                                            .createMachineNumberId
                                                            .toString());
                                                  });
                                                }
                                              }
                                            } else if (val ==
                                                CommonString.select) {
                                              setState(() {
                                                provider.createMachineNumberDesc =
                                                    CommonString.select;
                                                provider.createMachineNumberId =
                                                    "";
                                                provider.createProductDesc =
                                                    CommonString.select;
                                                provider.createProductId = "";

                                                provider.toolList = [];
                                                provider.selectedTools = [];
                                                provider.createaccepetedUOM =
                                                    "";
                                                provider.createrejectedUOM = "";
                                                provider.createUnitWeight = "";
                                                provider
                                                    .createaccepetedController
                                                    .text = "";
                                                provider.createPlanController
                                                    .text = "";
                                                provider
                                                    .createdRejectedQtyController
                                                    .text = "";
                                                provider.productDetailsList =
                                                    [];
                                              });
                                            }
                                          }
                                        },
                                        selectedItem:
                                            provider.createMachineNumberDesc,
                                        labeltext: CommonString.machineNumber,
                                        requiredfield: true,
                                      ),
                                      // Product Id Field
                                      XmpDropDown(
                                        items: [
                                          CommonString.select,
                                          ...List.generate(
                                            provider.productDetailsList.length,
                                            (index) {
                                              return "${provider.productDetailsList[index].productName.toString()} [${provider.productDetailsList[index].productId.toString()}]";
                                            },
                                          )
                                        ],
                                        onChange: (val) {
                                          if (provider
                                              .productDetailsList.isNotEmpty) {
                                            if (val != CommonString.select) {
                                              for (int i = 0;
                                                  i <
                                                      provider
                                                          .productDetailsList
                                                          .length;
                                                  i++) {
                                                if (val ==
                                                    "${provider.productDetailsList[i].productName} [${provider.productDetailsList[i].productId}]") {
                                                  setState(() {
                                                    provider.toolList = [];
                                                    provider.selectedTools = [];
                                                    provider.createProductDesc =
                                                        val;
                                                    provider.createProductId =
                                                        provider
                                                            .productDetailsList[
                                                                i]
                                                            .productId;
                                                    provider.createaccepetedUOM =
                                                        provider
                                                            .productDetailsList[
                                                                i]
                                                            .acceptedUom
                                                            .toString();
                                                    provider.createrejectedUOM =
                                                        provider
                                                            .productDetailsList[
                                                                i]
                                                            .acceptedUom
                                                            .toString();
                                                    provider.createUnitWeight =
                                                        provider
                                                            .productDetailsList[
                                                                i]
                                                            .unitWeight
                                                            .toString();
                                                    provider.grossWt = provider
                                                        .productDetailsList[i]
                                                        .grossWt
                                                        .toString();
                                                    provider.netWt = provider
                                                        .productDetailsList[i]
                                                        .netWt
                                                        .toString();
                                                    provider.toolListApi(
                                                        context,
                                                        provider
                                                            .productDetailsList[
                                                                i]
                                                            .productId
                                                            .toString());
                                                  });
                                                }
                                              }
                                            } else if (val ==
                                                CommonString.select) {
                                              setState(() {
                                                provider.createProductDesc =
                                                    CommonString.select;
                                                provider.createProductId = "";
                                                provider.createaccepetedUOM =
                                                    "";
                                                provider.createrejectedUOM = "";
                                                provider.createUnitWeight = "";

                                                provider.toolList = [];
                                                provider.selectedTools = [];
                                                provider.grossWt = "";
                                                provider.netWt = "";
                                              });
                                            }
                                          }
                                        },
                                        selectedItem:
                                            provider.createProductDesc,
                                        labeltext: CommonString.productNameId,
                                        requiredfield: true,
                                      ),

                                      // Operator Id Field
                                      XmpDropDown(
                                        items: [
                                          CommonString.select,
                                          ...List.generate(
                                            provider.workerList.length,
                                            (index) {
                                              return provider
                                                  .workerList[index].partyName
                                                  .toString();
                                            },
                                          )
                                        ],
                                        onChange: (val) {
                                          provider.operatorDesc = val;
                                          if (provider.workerList.isNotEmpty) {
                                            if (val != CommonString.select) {
                                              for (int i = 0;
                                                  i <
                                                      provider
                                                          .workerList.length;
                                                  i++) {
                                                if (val ==
                                                    provider.workerList[i]
                                                        .partyName) {
                                                  setState(() {
                                                    provider.operatorDesc =
                                                        provider.workerList[i]
                                                            .partyName;
                                                    provider.operatorId =
                                                        provider.workerList[i]
                                                            .partyId;
                                                  });
                                                }
                                              }
                                            } else if (val ==
                                                CommonString.select) {
                                              setState(() {
                                                provider.operatorDesc =
                                                    CommonString.select;
                                                provider.operatorId = '';
                                              });
                                            }
                                          }
                                        },
                                        selectedItem: provider.operatorDesc,
                                        labeltext: CommonString.operator,
                                        requiredfield: true,
                                      ),
                                      // Inspected By Id Field
                                      XmpDropDown(
                                        items: [
                                          CommonString.select,
                                          ...List.generate(
                                            provider.qaList.length,
                                            (index) {
                                              return provider
                                                  .qaList[index].partyName
                                                  .toString();
                                            },
                                          )
                                        ],
                                        onChange: (val) {
                                          provider.inspectedDesc = val;
                                          if (provider.qaList.isNotEmpty) {
                                            if (val != CommonString.select) {
                                              for (int i = 0;
                                                  i < provider.qaList.length;
                                                  i++) {
                                                if (val ==
                                                    provider
                                                        .qaList[i].partyName) {
                                                  setState(() {
                                                    provider.inspectedDesc =
                                                        provider.qaList[i]
                                                            .partyName;
                                                    provider.inspectedId =
                                                        provider
                                                            .qaList[i].partyId;
                                                  });
                                                }
                                              }
                                            } else if (val ==
                                                CommonString.select) {
                                              setState(() {
                                                provider.inspectedDesc =
                                                    CommonString.select;
                                                provider.inspectedId = '';
                                              });
                                            }
                                          }
                                        },
                                        selectedItem: provider.inspectedDesc,
                                        labeltext: CommonString.inspectedBy,
                                      ),
                                      // Qty Produced Field
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              RichText(
                                                text: TextSpan(
                                                  text:
                                                      CommonString.acceptedQty,
                                                  style: CommonStyle
                                                      .MainText14w400(),
                                                  children: [
                                                    TextSpan(
                                                        text: " *",
                                                        style: TextStyle(
                                                            color:
                                                                xmpfailureMessage))
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4.0),
                                          XmpTextField(
                                              controller: provider
                                                  .createaccepetedController,
                                              suffixText:
                                                  provider.createaccepetedUOM,
                                              textInputType: const TextInputType
                                                      .numberWithOptions(
                                                  decimal: true),
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .allow(RegExp(
                                                        r'^\d{0,6}(\.\d{0,2})?'))
                                              ]),
                                        ],
                                      ),
                                      //Plan Qty  Field
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              RichText(
                                                text: TextSpan(
                                                  text: CommonString.planQty,
                                                  style: CommonStyle
                                                      .MainText14w400(),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4.0),
                                          XmpTextField(
                                              controller:
                                                  provider.createPlanController,
                                              textInputType: const TextInputType
                                                      .numberWithOptions(
                                                  decimal: true),
                                              inputFormatters: [
                                                FilteringTextInputFormatter
                                                    .allow(RegExp(
                                                        r'^\d{0,6}(\.\d{0,2})?'))
                                              ]),
                                        ],
                                      ),
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                RichText(
                                                  text: TextSpan(
                                                    text: CommonString
                                                        .internalBatchNo,
                                                    style: CommonStyle
                                                        .MainText14w400(),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4.0),
                                            XmpTextField(
                                                controller: provider
                                                    .internalbatchNoController,
                                                textInputType:
                                                    const TextInputType
                                                            .numberWithOptions(
                                                        decimal: true),
                                                inputFormatters: [
                                                  FilteringTextInputFormatter
                                                      .allow(RegExp(
                                                          r'^\d{0,20}(\.\d{0,2})?'))
                                                ]),
                                          ]),
                                      // Tool Id Field
                                      XmpMultiSelectDropdown<ToolList>(
                                        labelText: "Select Tool",
                                        requiredField: true,
                                        items: provider.toolList,
                                        selectedItems: provider.selectedTools,
                                        itemAsString: (tool) =>
                                            tool.toolId.toString(),
                                        onChange: (selected) {
                                          provider.setSelectedTools(selected);
                                        },
                                      ),
                                    ],
                                  ),
                                  // Add Button
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      XmpButton(
                                          onPressed: () {
                                            if (widget.id != null &&
                                                provider.createShiftDesc ==
                                                    "Night Shift") {
                                              // Declare the boolean variable for night shift condition
                                              bool nightShiftWithin12am = false;
                                              final DateTime now =
                                                  DateTime.now();
                                              final int currentHour = now.hour;
                                              // Check if the current time is between 7:00 PM and 11:59 PM
                                              if (currentHour >= 19 &&
                                                  currentHour <= 23) {
                                                nightShiftWithin12am = true;
                                              } else {
                                                nightShiftWithin12am = false;
                                              }
                                              // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                              if (nightShiftWithin12am) {
                                                provider.createShiftStartTimeApi =
                                                    "${provider.getTodayDateParameter} ${provider.createShiftStartTimeUI}:00";
                                              } else {
                                                provider.createShiftStartTimeApi =
                                                    "${provider.yesterdayDateParameter} ${provider.createShiftStartTimeUI}:00";
                                              }
                                            }
                                            print(provider
                                                    .createShiftStartTimeApi
                                                    .toString() +
                                                "Yessss");
                                            if (provider
                                                    .createReportingLocalTable
                                                    .length <
                                                25) {
                                              FocusManager.instance.primaryFocus
                                                  ?.unfocus();
                                              setState(() {
                                                if (provider
                                                    .createApiDateController
                                                    .text
                                                    .isEmpty) {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      CommonString
                                                          .leadAcquiredDateRequired);
                                                } else if (provider
                                                        .createFacilityId
                                                        .toString() ==
                                                    "") {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      CommonString
                                                          .facilityRequired);
                                                } else if (provider
                                                        .createWorkCenterId
                                                        .toString() ==
                                                    "") {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      CommonString
                                                          .workCenterRequired);
                                                } else if (provider
                                                        .createShiftId
                                                        .toString() ==
                                                    "") {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      "${CommonString.shift} ${CommonString.isRequired}");
                                                } else if (provider
                                                        .createMachineNumberId
                                                        .toString() ==
                                                    "") {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      "${CommonString.machineNumber} ${CommonString.isRequired}");
                                                } else if (provider
                                                        .createProductId
                                                        .toString() ==
                                                    "") {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      "${CommonString.productNameId} ${CommonString.isRequired}");
                                                } else if (provider.operatorId
                                                        .toString() ==
                                                    "") {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      "${CommonString.operator} ${CommonString.isRequired}");
                                                } else if (provider
                                                    .createaccepetedController
                                                    .text
                                                    .isEmpty) {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      "${CommonString.qtyProduced} ${CommonString.isRequired}");
                                                } else if (provider
                                                    .selectedTools.isEmpty) {
                                                  provider.showMessage(
                                                      MSG_TYPE.ERROR,
                                                      "${CommonString.tool} ${CommonString.isRequired}");
                                                } else {
                                                  double producedwtQty = 0.0;
                                                  if (provider
                                                          .createUnitWeight !=
                                                      null) {
                                                    producedwtQty = double
                                                            .parse(provider
                                                                .createaccepetedController
                                                                .text
                                                                .toString()) *
                                                        double.parse(provider
                                                            .createUnitWeight
                                                            .toString());
                                                  }
                                                  double rejectedWtQty = 0.0;
                                                  if (provider.createUnitWeight !=
                                                          null &&
                                                      provider
                                                          .createdRejectedQtyController
                                                          .text
                                                          .isNotEmpty) {
                                                    rejectedWtQty = double
                                                            .parse(provider
                                                                .createdRejectedQtyController
                                                                .text
                                                                .toString()) *
                                                        double.parse(provider
                                                            .createUnitWeight
                                                            .toString());
                                                  }
                                                  provider.createReportingLocalTable.add(
                                                      CreateProductionReportingLocal(
                                                          planQuantity: provider
                                                              .createPlanController
                                                              .text
                                                              .toString(),
                                                          internalBatchNo: provider
                                                              .internalbatchNoController
                                                              .text
                                                              .toString(),
                                                          inspectedById:
                                                              provider
                                                                  .inspectedId
                                                                  .toString(),
                                                          operatorId: provider
                                                              .operatorId
                                                              .toString(),
                                                          netWt: provider.netWt
                                                              .toString(),
                                                          grossWt: provider
                                                              .grossWt
                                                              .toString(),
                                                          toolList: provider
                                                              .selectedTools
                                                              .map((rew) => ToolListItem(toolId: rew.toolId))
                                                              .toList(),

                                                          //  List.from(provider
                                                          //     .selectedTools),
                                                          workEffortId: "",
                                                          machineNumberId: provider.createMachineNumberId.toString(),
                                                          productId: provider.createProductId.toString(),
                                                          checkBox: false,
                                                          machineNumber: provider.createMachineNumberDesc.toString(),
                                                          productIdName: provider.createProductDesc.toString(),
                                                          startTimeUI: TextEditingController(text: provider.createShiftStartTimeUI.toString()),
                                                          startTimeApi: TextEditingController(text: provider.createShiftStartTimeApi.toString()),
                                                          endTimeUI: TextEditingController(text: provider.createShiftEndTimeUI.toString()),
                                                          endTimeApi: TextEditingController(text: provider.createShiftEndTimeApi.toString()),
                                                          unitWt: TextEditingController(text: provider.createUnitWeight.toString()),
                                                          acceptedQty: TextEditingController(text: provider.createaccepetedController.text),
                                                          uom: provider.createaccepetedUOM.toString(),
                                                          rejectedQty: TextEditingController(text: "0"),
                                                          rejectedUom: provider.createrejectedUOM.toString(),
                                                          producedWtKg: producedwtQty.toStringAsFixed(4),
                                                          rejectedWtKg: TextEditingController(text: rejectedWtQty.toStringAsFixed(4)),
                                                          downTime: TextEditingController(text: "hh:mm"),
                                                          downTimeList: DownTimeList(downTimeTimeUI: TextEditingController(), downTimeTimeApi: TextEditingController(), downTimeReasonDesc: CommonString.select, downTimeReasonId: "", downTimeComments: TextEditingController(text: ""), downTimeSeqId: ""),
                                                          rejectedPopup: RejectedPopup(machineName: provider.createMachineNumberDesc.toString(), product: provider.createProductDesc.toString(), totalRejectedQty: "0", rejectedReasonId: "", rejectedReasonDesc: "", rejectedQty: TextEditingController(), rejectedLocationDesc: "", rejectedLocationId: "", rejectedDataTable: []),
                                                          reworkPopup: ReworkPopup(reworkReasonDesc: "", reworkReasonId: "", machineName: provider.createMachineNumberDesc.toString(), product: provider.createProductDesc.toString(), totalReworkQty: "0", reworkQty: TextEditingController(), reworkLocationDesc: "", reworkLocationId: "", reworkDataTable: []),
                                                          reworkQty: TextEditingController(text: "0")));
                                                  setState(() {
                                                    provider.createMachineNumberDesc =
                                                        CommonString.select;
                                                    provider.createMachineNumberId =
                                                        "";
                                                    provider.createProductDesc =
                                                        CommonString.select;
                                                    provider.createProductId =
                                                        "";
                                                    provider.createaccepetedUOM =
                                                        "";
                                                    provider.createrejectedUOM =
                                                        "";
                                                    provider.createUnitWeight =
                                                        "";
                                                    provider
                                                        .createaccepetedController
                                                        .text = "";
                                                    provider
                                                        .createPlanController
                                                        .text = "";
                                                    provider
                                                        .createdRejectedQtyController
                                                        .text = "";
                                                    provider.internalbatchNoController =
                                                        TextEditingController();
                                                    if (provider
                                                            .qaList.length !=
                                                        1) {
                                                      provider.inspectedDesc =
                                                          CommonString.select;
                                                      provider.inspectedId = "";
                                                    }
                                                    if (provider.workerList
                                                            .length !=
                                                        1) {
                                                      provider.operatorDesc =
                                                          CommonString.select;
                                                      provider.operatorId = "";
                                                    }

                                                    provider.grossWt = "";
                                                    provider.netWt = "";
                                                    provider.selectedTools = [];
                                                  });
                                                }
                                              });
                                            } else {
                                              provider.showMessage(
                                                  MSG_TYPE.ERROR,
                                                  "You can't add more than 25 products.");
                                            }
                                            return;
                                          },
                                          textarea: "  ${CommonString.add}  ",
                                          color: mainColor,
                                          fontColor: whiteColor),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          )),
              // Production Run Name Field
              provider.createReportingLocalTable.isNotEmpty
                  ? Row(
                      children: [
                        Padding(
                          padding:
                              const EdgeInsets.fromLTRB(30.0, 20.0, 0.0, 12.0),
                          child: Text(
                            CommonString.productionRun,
                            style: CommonStyle.BlackText16w600(),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox(),
              // Create Production  Table
              provider.createReportingLocalTable.isNotEmpty
                  ? Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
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
  physics: const BouncingScrollPhysics(),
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
                                          // SL NO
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
                                          // Machine Number
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(
                                                  CommonString.machineNo,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                          // Internal batch Number Name
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(
                                                  CommonString.internalBatchNo,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                         
                                          // Tool Name
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(CommonString.tool,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                          // Production Name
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
                                          // Start Date
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(
                                                  CommonString.startTime,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                          // END Date
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(CommonString.endTime,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                          // Unit Wt
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(CommonString.grossWt,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: CommonStyle
                                                          .BlackText14w600()),
                                                ],
                                              ),
                                            ),
                                          )),
                                          // Net Wt
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(CommonString.netWt,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: CommonStyle
                                                          .BlackText14w600()),
                                                ],
                                              ),
                                            ),
                                          )),
                                           // Plan Qty batch Number Name
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(CommonString.planQty,
                                                  textAlign: TextAlign.center,
                                                  style: CommonStyle
                                                      .BlackText14w600()),
                                            ),
                                          )),
                                          // Accepeted Qty
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(CommonString.accepted,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: CommonStyle
                                                          .BlackText14w600()),
                                                  Text(CommonString.qty,
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: CommonStyle
                                                          .BlackText14w600()),
                                                ],
                                              ),
                                            ),
                                          )),
                                          // Rejected Qty
                                          DataColumn(
                                              label: Flexible(
                                                  flex: 1,
                                                  child: Align(
                                                      alignment:
                                                          Alignment.center,
                                                      child: Column(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                              CommonString
                                                                  .rejected,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: CommonStyle
                                                                  .BlackText14w600()),
                                                          Text(CommonString.qty,
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              style: CommonStyle
                                                                  .BlackText14w600()),
                                                        ],
                                                      )))),
// Rework Qty
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                                alignment: Alignment.center,
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Text(CommonString.rework,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: CommonStyle
                                                            .BlackText14w600()),
                                                    Text(CommonString.qty,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: CommonStyle
                                                            .BlackText14w600()),
                                                  ],
                                                )),
                                          )),
// Down Time
                                          DataColumn(
                                              label: Flexible(
                                            flex: 1,
                                            child: Align(
                                                alignment: Alignment.center,
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Text(CommonString.downTime,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: CommonStyle
                                                            .BlackText14w600()),
                                                    Text(CommonString.hhmm,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: CommonStyle
                                                            .BlackText14w600()),
                                                  ],
                                                )),
                                          )),
                                          if (provider.deleteIconShow)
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
                                            )),
                                        ],
                                        rows: List.generate(
                                          provider.createReportingLocalTable
                                                  .isEmpty
                                              ? 0
                                              : provider
                                                  .createReportingLocalTable
                                                  .length,
                                          (index) {
                                            for (int i = 0;
                                                i <
                                                    provider
                                                        .createReportingLocalTable
                                                        .length;
                                                i++) {
                                              if (provider
                                                      .createReportingLocalTable
                                                      .length !=
                                                  1) {
                                                double totalProducedAmount =
                                                    provider
                                                        .createReportingLocalTable
                                                        .map((product) {
                                                  if (product.producedWtKg ==
                                                          null ||
                                                      product.producedWtKg!
                                                          .isEmpty) {
                                                    return 0.0;
                                                  }
                                                  return double.tryParse(product
                                                          .producedWtKg!
                                                          .toString()) ??
                                                      0.0;
                                                }).reduce((a, b) => a + b);
                                                try {
                                                  totalProducedWtKg =
                                                      NumberFormat.currency(
                                                    locale: "",
                                                    decimalDigits: 4,
                                                  ).format(double.parse(
                                                          totalProducedAmount
                                                              .toStringAsFixed(
                                                                  4)));
                                                } catch (e) {
                                                  totalProducedWtKg =
                                                      totalProducedAmount
                                                          .toStringAsFixed(4);
                                                }
                                                double totalrejectedAmount =
                                                    provider
                                                        .createReportingLocalTable
                                                        .map((product) {
                                                  if (product.rejectedWtKg.text
                                                      .isEmpty) {
                                                    return 0.0;
                                                  }
                                                  return double.tryParse(product
                                                          .rejectedWtKg.text
                                                          .toString()) ??
                                                      0.0;
                                                }).reduce((a, b) => a + b);
                                                try {
                                                  totalRejectedWtKg =
                                                      NumberFormat.currency(
                                                    locale: "",
                                                    decimalDigits: 4,
                                                  ).format(double.parse(
                                                          totalrejectedAmount
                                                              .toStringAsFixed(
                                                                  4)));
                                                } catch (e) {
                                                  totalRejectedWtKg =
                                                      totalrejectedAmount
                                                          .toStringAsFixed(4);
                                                }
                                              } else {
                                                try {
                                                  totalProducedWtKg = NumberFormat
                                                      .currency(
                                                    locale: "",
                                                    decimalDigits: 4,
                                                  ).format(double.parse(provider
                                                      .createReportingLocalTable[
                                                          i]
                                                      .producedWtKg
                                                      .toString()));
                                                } catch (e) {
                                                  totalProducedWtKg = provider
                                                      .createReportingLocalTable[
                                                          i]
                                                      .producedWtKg
                                                      .toString();
                                                }
                                                try {
                                                  totalRejectedWtKg = NumberFormat
                                                      .currency(
                                                    locale: "",
                                                    decimalDigits: 4,
                                                  ).format(double.parse(provider
                                                      .createReportingLocalTable[
                                                          i]
                                                      .rejectedWtKg
                                                      .text
                                                      .toString()));
                                                } catch (e) {
                                                  totalRejectedWtKg = provider
                                                      .createReportingLocalTable[
                                                          i]
                                                      .rejectedWtKg
                                                      .text
                                                      .toString();
                                                }
                                              }
                                            }
                                            return DataRow(cells: [
                                              // SL.NO
                                              DataCell(
                                                SizedBox(
                                                    child: Align(
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                      textAlign:
                                                          TextAlign.center,
                                                      "${index + 1}",
                                                      style: CommonStyle
                                                          .BlackText14w500()),
                                                )),
                                              ),
                                              // Machine Number
                                              DataCell(
                                                SizedBox(
                                                    child: Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                      textAlign: TextAlign.left,
                                                      provider
                                                                  .createReportingLocalTable[
                                                                      index]
                                                                  .machineNumber !=
                                                              null
                                                          ? provider
                                                              .createReportingLocalTable[
                                                                  index]
                                                              .machineNumber
                                                              .toString()
                                                          : "",
                                                      style: CommonStyle
                                                          .BlackText14w500()),
                                                )),
                                              ),
                                              // Internal Batch Number
                                              DataCell(
                                                SizedBox(
                                                    child: Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                      textAlign: TextAlign.left,
                                                      provider
                                                                  .createReportingLocalTable[
                                                                      index]
                                                                  .internalBatchNo !=
                                                              null
                                                          ? provider
                                                              .createReportingLocalTable[
                                                                  index]
                                                              .internalBatchNo
                                                              .toString()
                                                          : "",
                                                      style: CommonStyle
                                                          .BlackText14w500()),
                                                )),
                                              ),
                                             
                                              // Tool Name
                                              DataCell(
                                                SizedBox(
                                                  width: 80,
                                                  child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Tooltip(
                                                      message: provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .toolList !=
                                                                  null &&
                                                              provider
                                                                  .createReportingLocalTable[
                                                                      index]
                                                                  .toolList
                                                                  .isNotEmpty
                                                          ? provider
                                                              .createReportingLocalTable[
                                                                  index]
                                                              .toolList
                                                              .map((e) =>
                                                                  e.toolId ??
                                                                  "")
                                                              .join(", ")
                                                          : "",
                                                      waitDuration:
                                                          const Duration(
                                                              milliseconds:
                                                                  300),
                                                      showDuration:
                                                          const Duration(
                                                              seconds: 3),
                                                      preferBelow: false,
                                                      decoration: BoxDecoration(
                                                        color: Colors
                                                            .grey.shade800,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      textStyle:
                                                          const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12,
                                                      ),
                                                      child: Text(
                                                        provider
                                                                        .createReportingLocalTable[
                                                                            index]
                                                                        .toolList !=
                                                                    null &&
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .toolList
                                                                    .isNotEmpty
                                                            ? provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .toolList
                                                                .map((e) =>
                                                                    e.toolId ??
                                                                    "")
                                                                .join(", ")
                                                            : "",
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxLines: 1,
                                                        style: CommonStyle
                                                            .BlackText14w500(),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              // Production Name
                                              DataCell(
                                                SizedBox(
                                                    width: 220,
                                                    child: Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: Text(
                                                          textAlign:
                                                              TextAlign.left,
                                                          provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .productIdName !=
                                                                  null
                                                              ? provider
                                                                  .createReportingLocalTable[
                                                                      index]
                                                                  .productIdName
                                                                  .toString()
                                                              : "",
                                                          style: CommonStyle
                                                              .BlackText14w500()),
                                                    )),
                                              ),
                                              // Start Date
                                              DataCell(
                                                SizedBox(
                                                  height: 40,
                                                  child: XmpTextField(
                                                    readOnly: true,
                                                    press: () async {
                                                      if (widget.id != null &&
                                                          completeReporting ==
                                                              true &&
                                                          provider.statusId !=
                                                              "PROD_GROUP_CREATED") {
                                                        const SizedBox();
                                                      } else {
                                                        bool isNightShift =
                                                            provider.createShiftDesc ==
                                                                    "Night Shift"
                                                                ? true
                                                                : false;
                                                        print(
                                                            "Is it a Night Shift? $isNightShift");
                                                        TimeOfDay?
                                                            selectedTime =
                                                            await getStartTimeforDayShift(
                                                                context,
                                                                minTime: provider
                                                                    .minDayTime,
                                                                maxTime: provider
                                                                    .maxDayTime,
                                                                isNightShift:
                                                                    isNightShift);

                                                        if (selectedTime !=
                                                            null) {
                                                          setState(() {
                                                            if (isNightShift &&
                                                                (selectedTime
                                                                            .hour >=
                                                                        24 ||
                                                                    selectedTime
                                                                            .hour <
                                                                        6)) {
                                                              // If night shift and the selected time is after midnight or before 6 AM, use next day's date
                                                              // Declare the boolean variable for night shift condition
                                                              bool
                                                                  nightShiftWithin12am =
                                                                  false;
                                                              // Get the current device time
                                                              final DateTime
                                                                  now = DateTime
                                                                      .now();
                                                              final int
                                                                  currentHour =
                                                                  now.hour;
                                                              // Check if the current time is between 7:00 PM and 11:59 PM
                                                              if (currentHour >=
                                                                      19 &&
                                                                  currentHour <=
                                                                      23) {
                                                                nightShiftWithin12am =
                                                                    true;
                                                              } else {
                                                                nightShiftWithin12am =
                                                                    false;
                                                              }
                                                              print(
                                                                  "Night Shift within 12 AM? $nightShiftWithin12am");
                                                              // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                                              if (nightShiftWithin12am) {
                                                                print(
                                                                    "Setting start time for Night Shift (next day)");
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeUI
                                                                    .text = "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeApi
                                                                    .text = "${provider.tomorrowDateParameter} ${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00";
                                                              } else {
                                                                print(
                                                                    "Setting start time for Night Shift (today)");
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeUI
                                                                    .text = "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeApi
                                                                    .text = "${provider.getTodayDateParameter} ${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00";
                                                              }
                                                            } else {
                                                              if (provider
                                                                      .createShiftDesc ==
                                                                  "Night Shift") {
                                                                // Declare the boolean variable for night shift condition
                                                                bool
                                                                    nightShiftWithin12am =
                                                                    false;
                                                                // Get the current device time
                                                                final DateTime
                                                                    now =
                                                                    DateTime
                                                                        .now();
                                                                final int
                                                                    currentHour =
                                                                    now.hour;
                                                                // Check if the current time is between 7:00 PM and 11:59 PM
                                                                if (currentHour >=
                                                                        19 &&
                                                                    currentHour <=
                                                                        23) {
                                                                  nightShiftWithin12am =
                                                                      true;
                                                                } else {
                                                                  nightShiftWithin12am =
                                                                      false;
                                                                }
                                                                print(
                                                                    "2Night Shift within 12 AM? $nightShiftWithin12am");
                                                                // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                                                if (nightShiftWithin12am) {
                                                                  print(
                                                                      "2Setting start time for Night Shift (today)");
                                                                  provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .startTimeUI
                                                                      .text = "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                                  provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .startTimeApi
                                                                      .text = "${provider.getTodayDateParameter} ${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00";
                                                                } else {
                                                                  print(
                                                                      "2Setting start time for Night Shift (yesterday)");
                                                                  provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .startTimeUI
                                                                      .text = "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                                  provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .startTimeApi
                                                                      .text = "${provider.yesterdayDateParameter} ${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00";
                                                                  print(provider
                                                                          .createReportingLocalTable[
                                                                              index]
                                                                          .startTimeApi
                                                                          .text
                                                                          .toString() +
                                                                      "Start Time Set");
                                                                }
                                                              } else {
                                                                print(
                                                                    "2Setting start time for Day Shift");
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeUI
                                                                    .text = "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeApi
                                                                    .text = "${provider.getTodayDateParameter} ${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00";
                                                              }
                                                            }
                                                            DateTime
                                                                maxDateTime =
                                                                DateTime(
                                                              DateTime.now()
                                                                  .year,
                                                              DateTime.now()
                                                                  .month,
                                                              DateTime.now()
                                                                  .day,
                                                              provider
                                                                  .maxDayTime!
                                                                  .hour,
                                                              provider
                                                                  .maxDayTime!
                                                                  .minute,
                                                            );
                                                            String
                                                                maxDayTimeFormatted =
                                                                DateFormat(
                                                                        'HH:mm')
                                                                    .format(
                                                                        maxDateTime);
                                                            print(
                                                                "Max Day Time: $maxDayTimeFormatted");
                                                            if (isNightShift) {
                                                              bool
                                                                  nightShiftWithin12am =
                                                                  false;
                                                              final DateTime
                                                                  now = DateTime
                                                                      .now();
                                                              final int
                                                                  currentHour =
                                                                  now.hour;
                                                              if (currentHour >=
                                                                      19 &&
                                                                  currentHour <=
                                                                      23) {
                                                                nightShiftWithin12am =
                                                                    true;
                                                              } else {
                                                                nightShiftWithin12am =
                                                                    false;
                                                              }
                                                              print(
                                                                  "3Night Shift within 12 AM for end time? $nightShiftWithin12am");
                                                              // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                                              if (nightShiftWithin12am) {
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .endTimeApi
                                                                    .text = "${provider.tomorrowDateParameter} $maxDayTimeFormatted:00";
                                                              } else {
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .endTimeApi
                                                                    .text = "${provider.getTodayDateParameter} $maxDayTimeFormatted:00";
                                                              }
                                                            } else {
                                                              if (provider
                                                                      .createShiftDesc ==
                                                                  "Night Shift") {
                                                                bool
                                                                    nightShiftWithin12am =
                                                                    false;
                                                                final DateTime
                                                                    now =
                                                                    DateTime
                                                                        .now();
                                                                final int
                                                                    currentHour =
                                                                    now.hour;
                                                                if (currentHour >=
                                                                        19 &&
                                                                    currentHour <=
                                                                        23) {
                                                                  nightShiftWithin12am =
                                                                      true;
                                                                } else {
                                                                  nightShiftWithin12am =
                                                                      false;
                                                                }
                                                                print(
                                                                    "3Night Shift within 12 AM for end time? $nightShiftWithin12am");
                                                                // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                                                if (nightShiftWithin12am) {
                                                                  print("4");
                                                                  provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .endTimeApi
                                                                      .text = "${provider.tomorrowDateParameter} $maxDayTimeFormatted:00";
                                                                } else {
                                                                  print("5");
                                                                  provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .endTimeApi
                                                                      .text = "${provider.yesterdayDateParameter} $maxDayTimeFormatted:00";
                                                                }
                                                              } else {
                                                                print("6");
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .endTimeApi
                                                                    .text = "${provider.getTodayDateParameter} $maxDayTimeFormatted:00";
                                                              }
                                                            }
                                                            provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .endTimeUI
                                                                    .text =
                                                                maxDayTimeFormatted;
                                                            provider.createReportingLocalTable[index].downTimeList = DownTimeList(
                                                                downTimeSeqId:
                                                                    "",
                                                                downTimeTimeUI:
                                                                    TextEditingController(),
                                                                downTimeTimeApi:
                                                                    TextEditingController(),
                                                                downTimeReasonDesc:
                                                                    CommonString
                                                                        .select,
                                                                downTimeReasonId:
                                                                    "",
                                                                downTimeComments:
                                                                    TextEditingController());
                                                          });
                                                        }
                                                      }
                                                    },
                                                    filledColor:
                                                        readOnlyFieldColor,
                                                    controller: provider
                                                        .createReportingLocalTable[
                                                            index]
                                                        .startTimeUI,
                                                    style: CommonStyle
                                                        .BlackText14w500(),
                                                  ),
                                                ),
                                              ),
                                              // END Date
                                              DataCell(
                                                SizedBox(
                                                  height: 40,
                                                  child: XmpTextField(
                                                    readOnly: true,
                                                    press: () async {
                                                      if (widget.id != null &&
                                                          completeReporting ==
                                                              true &&
                                                          provider.statusId !=
                                                              "PROD_GROUP_CREATED") {
                                                        const SizedBox();
                                                      } else {
                                                        bool isNightShift =
                                                            provider.createShiftDesc ==
                                                                "Night Shift";
                                                        TimeOfDay? startTime =
                                                            provider.parseTimeOfDay(
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeUI
                                                                    .text);
                                                        String startTimeApi =
                                                            provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .startTimeApi
                                                                .text;
                                                        DateTime startDateTime =
                                                            DateTime.parse(
                                                                startTimeApi);
                                                        TimeOfDay?
                                                            selectedTime =
                                                            await getEndTimeforDayShift(
                                                                context,
                                                                startDateTime:
                                                                    startDateTime,
                                                                maxTime: provider
                                                                    .maxDayTime,
                                                                minTime: provider
                                                                    .minDayTime,
                                                                isNightShift:
                                                                    isNightShift);
                                                        if (selectedTime !=
                                                            null) {
                                                          setState(() {
                                                            // Format the selected time
                                                            String
                                                                formattedTime =
                                                                "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                            // Update the end time UI text
                                                            provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .endTimeUI
                                                                    .text =
                                                                formattedTime;

                                                            // Get the start time from the UI
                                                            String
                                                                startTimeString =
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .startTimeUI
                                                                    .text;
                                                            List<String>
                                                                startParts =
                                                                startTimeString
                                                                    .split(':');
                                                            TimeOfDay
                                                                startTime =
                                                                TimeOfDay(
                                                              hour: int.parse(
                                                                  startParts[
                                                                      0]),
                                                              minute: int.parse(
                                                                  startParts[
                                                                      1]),
                                                            );
                                                            // Determine the end date
                                                            DateTime today =
                                                                DateTime.now();
                                                            DateTime endDate =
                                                                DateTime(
                                                              today.year,
                                                              today.month,
                                                              today.day,
                                                              selectedTime.hour,
                                                              selectedTime
                                                                  .minute,
                                                            );

                                                            // If end time is before start time, adjust the date
                                                            if (selectedTime
                                                                        .hour <
                                                                    startTime
                                                                        .hour ||
                                                                (selectedTime
                                                                            .hour ==
                                                                        startTime
                                                                            .hour &&
                                                                    selectedTime
                                                                            .minute <
                                                                        startTime
                                                                            .minute)) {
                                                              bool
                                                                  nightShiftWithin12am =
                                                                  false;
                                                              // Get the current device time
                                                              final DateTime
                                                                  now = DateTime
                                                                      .now();
                                                              final int
                                                                  currentHour =
                                                                  now.hour;
                                                              // Check if the current time is between 7:00 PM and 11:59 PM
                                                              if (currentHour >=
                                                                      19 &&
                                                                  currentHour <=
                                                                      23) {
                                                                nightShiftWithin12am =
                                                                    true;
                                                              } else {
                                                                nightShiftWithin12am =
                                                                    false;
                                                              }
                                                              // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                                              if (nightShiftWithin12am) {
                                                                endDate = endDate.add(
                                                                    const Duration(
                                                                        days:
                                                                            1));
                                                              } else {
                                                                endDate =
                                                                    endDate;
                                                              }
                                                            } else if (selectedTime
                                                                        .hour >=
                                                                    19 &&
                                                                selectedTime
                                                                        .hour <
                                                                    24) {
                                                              if (provider
                                                                      .createShiftDesc ==
                                                                  "Night Shift") {
                                                                bool
                                                                    nightShiftWithin12am =
                                                                    false;
                                                                // Get the current device time
                                                                final DateTime
                                                                    now =
                                                                    DateTime
                                                                        .now();
                                                                final int
                                                                    currentHour =
                                                                    now.hour;
                                                                // Check if the current time is between 7:00 PM and 11:59 PM
                                                                if (currentHour >=
                                                                        19 &&
                                                                    currentHour <=
                                                                        23) {
                                                                  nightShiftWithin12am =
                                                                      true;
                                                                } else {
                                                                  nightShiftWithin12am =
                                                                      false;
                                                                }
                                                                // Use the `nightShiftWithin12am` condition elsewhere in your logic as needed
                                                                if (nightShiftWithin12am) {
                                                                  endDate =
                                                                      endDate;
                                                                } else {
                                                                  endDate = endDate.subtract(
                                                                      const Duration(
                                                                          days:
                                                                              1)); // Decrement the end date by 1 day
                                                                }
                                                              } else {
                                                                endDate =
                                                                    endDate;
                                                              }
                                                            }
                                                            // Format the end date
                                                            String
                                                                endDateParameter =
                                                                "${endDate.year.toString().padLeft(4, '0')}-${endDate.month.toString().padLeft(2, '0')}-${endDate.day.toString().padLeft(2, '0')}";
                                                            // Set the end time API text
                                                            provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .endTimeApi
                                                                    .text =
                                                                "$endDateParameter $formattedTime:00";
                                                            // Update the downtime list if needed
                                                            provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .downTimeList =
                                                                DownTimeList(
                                                              downTimeSeqId: "",
                                                              downTimeTimeUI:
                                                                  TextEditingController(),
                                                              downTimeTimeApi:
                                                                  TextEditingController(),
                                                              downTimeReasonDesc:
                                                                  CommonString
                                                                      .select,
                                                              downTimeReasonId:
                                                                  "",
                                                              downTimeComments:
                                                                  TextEditingController(),
                                                            );
                                                          });
                                                        }
                                                      }
                                                    },
                                                    filledColor:
                                                        readOnlyFieldColor,
                                                    controller: provider
                                                        .createReportingLocalTable[
                                                            index]
                                                        .endTimeUI,
                                                    style: CommonStyle
                                                        .BlackText14w500(),
                                                  ),
                                                ),
                                              ),
                                              // Unit Wt
                                              DataCell(
                                                SizedBox(
                                                    height: 40,
                                                    child: XmpTextField(
                                                        readOnly: true,
                                                        filledColor:
                                                            readOnlyFieldColor,
                                                        controller:
                                                            TextEditingController(
                                                                text: provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .grossWt),
                                                        style: CommonStyle
                                                            .BlackText14w500())),
                                              ),
                                              // Net Wt
                                              DataCell(
                                                SizedBox(
                                                    height: 40,
                                                    child: XmpTextField(
                                                        readOnly: true,
                                                        filledColor:
                                                            readOnlyFieldColor,
                                                        controller:
                                                            TextEditingController(
                                                                text: provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .netWt),
                                                        style: CommonStyle
                                                            .BlackText14w500())),
                                              ),
                                               // Plan Qty Number
                                              DataCell(
                                                SizedBox(
                                                    child: Align(
                                                  alignment:
                                                      Alignment.centerLeft,
                                                  child: Text(
                                                      textAlign: TextAlign.left,
                                                      provider
                                                                  .createReportingLocalTable[
                                                                      index]
                                                                  .planQuantity !=
                                                              null
                                                          ? provider
                                                              .createReportingLocalTable[
                                                                  index]
                                                              .planQuantity
                                                              .toString()
                                                          : "",
                                                      style: CommonStyle
                                                          .BlackText14w500()),
                                                )),
                                              ),
                                              // Accepeted Qty
                                              DataCell(
                                                SizedBox(
                                                    height: 40,
                                                    child: XmpTextField(
                                                        readOnly: widget.id !=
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
                                                        controller: provider
                                                            .createReportingLocalTable[
                                                                index]
                                                            .acceptedQty,
                                                        textInputType:
                                                            const TextInputType
                                                                    .numberWithOptions(
                                                                decimal: true),
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .allow(RegExp(
                                                                  r'^\d{0,6}(\.\d{0,2})?'))
                                                        ],
                                                        onChanged: (val) {
                                                          setState(() {
                                                            if (val.isNotEmpty &&
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .unitWt
                                                                    .text
                                                                    .isNotEmpty) {
                                                              double
                                                                  producedwtQty =
                                                                  0.0;
                                                              producedwtQty = double.parse(provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .unitWt
                                                                      .text
                                                                      .toString()) *
                                                                  double.parse(val
                                                                      .toString());
                                                              provider
                                                                      .createReportingLocalTable[
                                                                          index]
                                                                      .producedWtKg =
                                                                  producedwtQty
                                                                      .toStringAsFixed(
                                                                          4);
                                                            } else {
                                                              provider
                                                                  .createReportingLocalTable[
                                                                      index]
                                                                  .producedWtKg = "0.0";
                                                            }
                                                          });
                                                        },
                                                        style: CommonStyle
                                                            .BlackText14w500())),
                                              ),
                                              // Rejected Qty
                                              DataCell(
                                                SizedBox(
                                                    height: 40,
                                                    child: XmpTextField(
                                                        press: () async {
                                                          if (widget.id !=
                                                                  null &&
                                                              completeReporting ==
                                                                  true &&
                                                              provider.statusId !=
                                                                  "PROD_GROUP_CREATED") {
                                                            const SizedBox();
                                                          } else {
                                                            provider
                                                                .rejectedLocationDropDownAPI(
                                                                    context);
                                                            await rejectedDialogueBox(
                                                                context,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .rejectedPopup,
                                                                index,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .machineNumber,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .productIdName,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .rejectedQty
                                                                    .text);
                                                          }
                                                        },
                                                        readOnly: true,
                                                        filledColor:
                                                            readOnlyFieldColor,
                                                        controller: provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .rejectedQty
                                                                .text
                                                                .isNotEmpty
                                                            ? provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .rejectedQty
                                                            : TextEditingController(
                                                                text: ""),
                                                        style: CommonStyle
                                                            .MainText14w500())),
                                              ),
                                              // Rework Qty
                                              DataCell(
                                                SizedBox(
                                                    height: 40,
                                                    child: XmpTextField(
                                                        press: () async {
                                                          if (widget.id !=
                                                                  null &&
                                                              completeReporting ==
                                                                  true &&
                                                              provider.statusId !=
                                                                  "PROD_GROUP_CREATED") {
                                                            const SizedBox();
                                                          } else {
                                                            provider
                                                                .reWorkLocationDropDownAPI(
                                                                    context);
                                                            await reWorkDialogueBox(
                                                                context,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .reworkPopup,
                                                                index,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .machineNumber,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .productIdName,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .reworkQty
                                                                    .text);
                                                          }
                                                        },
                                                        readOnly: true,
                                                        filledColor:
                                                            readOnlyFieldColor,
                                                        controller: provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .reworkQty
                                                                .text
                                                                .isNotEmpty
                                                            ? provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .reworkQty
                                                            : TextEditingController(
                                                                text: ""),
                                                        style: CommonStyle
                                                            .MainText14w500())),
                                              ),
                                              // DownTime
                                              DataCell(
                                                SizedBox(
                                                    height: 40,
                                                    child: XmpTextField(
                                                        press: () async {
                                                          if (widget.id !=
                                                                  null &&
                                                              completeReporting ==
                                                                  true &&
                                                              provider.statusId !=
                                                                  "PROD_GROUP_CREATED") {
                                                            const SizedBox();
                                                          } else {
                                                            provider
                                                                .downTimeReasonDropDownAPI(
                                                                    context);
                                                            await downTimeDialogueBox(
                                                                context,
                                                                provider
                                                                    .createReportingLocalTable[
                                                                        index]
                                                                    .downTimeList,
                                                                index);
                                                          }
                                                        },
                                                        readOnly: true,
                                                        filledColor:
                                                            readOnlyFieldColor,
                                                        controller: provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .downTime
                                                                .text
                                                                .isNotEmpty
                                                            ? provider
                                                                .createReportingLocalTable[
                                                                    index]
                                                                .downTime
                                                            : TextEditingController(
                                                                text: ""),
                                                        style: CommonStyle
                                                            .MainText14w500())),
                                              ),
                                              // Action Button
                                              if (provider.deleteIconShow)
                                                DataCell(InkWell(
                                                  onTap: () {
                                                    showDialog(
                                                        barrierDismissible:
                                                            false,
                                                        context: context,
                                                        builder: (_) =>
                                                            XmpDialogBox(
                                                                title:
                                                                    CommonString
                                                                        .delete,
                                                                description:
                                                                    CommonString
                                                                        .deleteConfirm,
                                                                onPress:
                                                                    () async {
                                                                  if (provider
                                                                          .createReportingLocalTable[
                                                                              index]
                                                                          .workEffortId ==
                                                                      "") {
                                                                    setState(
                                                                        () {
                                                                      provider
                                                                          .createReportingLocalTable
                                                                          .removeAt(
                                                                              index);
                                                                      Navigator.pop(
                                                                          context);
                                                                    });
                                                                  } else {
                                                                    try {
                                                                      final res =
                                                                          await ApiService()
                                                                              .get(
                                                                        apiEndpoint:
                                                                            Endpoints.init,
                                                                        tx: TxnID
                                                                            .removeTableAPI,
                                                                        mandParams: {
                                                                          ApiKeys.productionRunGroupId:
                                                                              productionGroupRunid,
                                                                          "workEffortParentId": provider
                                                                              .createReportingLocalTable[index]
                                                                              .workEffortId
                                                                              .toString(),
                                                                          ApiKeys.statusId:
                                                                              "PRUN_CANCELLED"
                                                                        },
                                                                        addParams: {},
                                                                      );
                                                                      setState(
                                                                          () {
                                                                        provider
                                                                            .createReportingLocalTable
                                                                            .removeAt(index);
                                                                        Navigator.pop(
                                                                            context);
                                                                      });
                                                                    } on ApiError catch (e) {
                                                                      provider.showMessage(
                                                                          MSG_TYPE
                                                                              .ERROR,
                                                                          e.details
                                                                              .toString());
                                                                    }
                                                                  }
                                                                },
                                                                onCancel: () {
                                                                  Navigator.pop(
                                                                      context);
                                                                }));
                                                  },
                                                  child: Align(
                                                    alignment: Alignment.center,
                                                    child: Icon(Icons.delete,
                                                        size: 20,
                                                        color: Colors
                                                            .red.shade300),
                                                  ),
                                                ))
                                            ]);
                                          },
                                        )),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        widget.id != null &&
                                completeReporting == true &&
                                submitReporting == false
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  XmpButton(
                                      onPressed: () {
                                        Navigator.pushNamed(context,
                                            'suja/productionreporting/edit/consumptionreporting/${widget.id}');
                                      },
                                      textarea: CommonString.next,
                                      color: mainColor,
                                      fontColor: whiteColor),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  XmpButton(
                                      onPressed: () {
                                        if (widget.id == null &&
                                            productionGroupRunid == "" &&
                                            provider.editReportingResponseData ==
                                                null) {
                                          checkAndShowDialog(context);
                                        } else if (provider.statusId ==
                                            "PROD_GROUP_CREATED") {
                                          checkAndShowDialog(context);
                                        } else {
                                          Navigator.pushNamed(
                                            context,
                                            'suja/productionreporting/edit/consumptionreporting/${widget.id}',
                                          );
                                        }
                                      },
                                      textarea: widget.id == null &&
                                              productionGroupRunid == "" &&
                                              provider.editReportingResponseData ==
                                                  null
                                          ? CommonString.saveandContinue
                                          : provider.statusId ==
                                                  "PROD_GROUP_CREATED"
                                              ? CommonString.confirm
                                              : CommonString.next,
                                      color: mainColor,
                                      fontColor: whiteColor),
                                ],
                              ),
                        const SizedBox(height: 30.0),
                      ],
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 50.0),
                        nodataFounddata(),
                      ],
                    )
            ])
          ],
        ),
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
      );
    });
  }

  void checkAndShowDialog(BuildContext context) {
    ProductionReportingProvider provider =
        context.read<ProductionReportingProvider>();
    bool hasEmptyOrZeroAcceptedQty = false;
    // Check if any item has empty or zero acceptedQty
    for (int i = 0; i < provider.createReportingLocalTable.length; i++) {
      double acceptedQty = double.tryParse(
              provider.createReportingLocalTable[i].acceptedQty.text) ??
          0.0;
      if (acceptedQty == 0.0) {
        hasEmptyOrZeroAcceptedQty = true;
        break;
      }
    }
    if (hasEmptyOrZeroAcceptedQty) {
      // Show error message
      provider.showMessage(MSG_TYPE.ERROR, CommonString.nonZeroMessage);
    } else {
      // Proceed with showing the dialog and calling the API
      showDialog(
          barrierDismissible: false,
          context: context,
          builder: (_) => XmpDialogBox(
              onPresstext: CommonString.yes,
              onCanceltext: CommonString.no,
              title: widget.id == null && productionGroupRunid == ""
                  ? CommonString.save
                  : CommonString.confirm,
              description: widget.id == null && productionGroupRunid == ""
                  ? CommonString.saveConfirm
                  : CommonString.confirmationMessage,
              onPress: () {
                Navigator.pop(context);
                showProgress(context);
                setState(() {
                  if (widget.id == null && productionGroupRunid == "") {
                    provider.createReportingApi(
                        context, true, false, false, "");
                  } else {
                    widget.id != null
                        ? provider.createReportingApi(
                            context, false, true, false, widget.id)
                        : provider.createReportingApi(
                            context, false, true, true, "");
                  }
                });
              },
              onCancel: () {
                Navigator.pop(context);
              }));
    }
  }

  // POPUp for DownTime Widget
  final _formKey = GlobalKey<FormState>();
  Future downTimeDialogueBox(
      BuildContext context, DownTimeList downTimeList, int index) {
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          return Consumer<ProductionReportingProvider>(
              builder: (context, provider, _) {
            if (provider.reasondownTimeList.isNotEmpty &&
                downTimeList.downTimeReasonId != null &&
                downTimeList.downTimeReasonId != "") {
              if (provider.reasondownTimeList.length == 1) {
                downTimeList.downTimeReasonDesc =
                    provider.reasondownTimeList[0].description.toString();
                downTimeList.downTimeReasonId =
                    provider.reasondownTimeList[0].enumId.toString();
              }
            } else {
              downTimeList.downTimeReasonDesc = CommonString.select;
              downTimeList.downTimeReasonId = "";
            }
            return Center(
              child: Form(
                key: _formKey,
                child: SizedBox(
                    width: XmpResponsive.isDesktop(context) ||
                            XmpResponsive.isTablet(context)
                        ? 800
                        : 550,
                    height: XmpResponsive.isDesktop(context) ||
                            XmpResponsive.isTablet(context)
                        ? provider.showMsgInPopUp
                            ? 410
                            : 360
                        : provider.showMsgInPopUp
                            ? 470
                            : 430,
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
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: SizedBox(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                              border:
                                                  Border.all(color: mainColor),
                                              borderRadius:
                                                  BorderRadius.circular(5.0),
                                              color: greydividerColor),
                                          height: 40,
                                          child: Row(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    left: 20),
                                                child: Text(
                                                    "${CommonString.downTime} ${CommonString.hhmm}"
                                                        .toUpperCase(),
                                                    style: CommonStyle
                                                        .MainText16w600()),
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
                                              const SizedBox(width: 5)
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
                                                  visible:
                                                      provider.showMsgInPopUp,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: provider.msgType ==
                                                              MSG_TYPE.ERROR
                                                          ? xmpFailureArea
                                                          : xmpSuccessArea,
                                                      borderRadius:
                                                          const BorderRadius
                                                              .all(
                                                        Radius.circular(5.0),
                                                      ),
                                                    ),
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                              .symmetric(
                                                          vertical: 1.0,
                                                          horizontal: 16.0),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          Expanded(
                                                            child: Text(
                                                              provider.msgText!,
                                                              style: TextStyle(
                                                                color: provider
                                                                            .msgType ==
                                                                        MSG_TYPE
                                                                            .ERROR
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
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20.0, 10.0, 20.0, 0.0),
                                          child: GridView(
                                            shrinkWrap: true,
                                            gridDelegate:
                                                SliverGridDelegateWithFixedCrossAxisCount(
                                                    crossAxisCount:
                                                        XmpResponsive.isDesktop(
                                                                    context) ||
                                                                XmpResponsive
                                                                    .isTablet(
                                                                        context)
                                                            ? 2
                                                            : 1,
                                                    mainAxisExtent: 65.0,
                                                    crossAxisSpacing: 20,
                                                    mainAxisSpacing: 0.0),
                                            children: [
                                              Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        RichText(
                                                          text: TextSpan(
                                                            text: CommonString
                                                                .time,
                                                            style: CommonStyle
                                                                .MainText14w400(),
                                                            children: [
                                                              TextSpan(
                                                                  text: " *",
                                                                  style: TextStyle(
                                                                      color:
                                                                          xmpfailureMessage))
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 4.0),
                                                    SizedBox(
                                                      height: 38,
                                                      width: double.infinity,
                                                      child: TextFormField(
                                                        controller: downTimeList
                                                            .downTimeTimeUI,
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                        decoration:
                                                            InputDecoration(
                                                          hintText: 'hh:mm',
                                                          hintStyle:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                          ),
                                                          errorStyle:
                                                              const TextStyle(
                                                            color:
                                                                redColor, // Error message color
                                                          ),
                                                          border:
                                                              OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5.0),
                                                          ),
                                                          focusedBorder:
                                                              const OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                              color:
                                                                  blueColor, // Border color when focused
                                                              width:
                                                                  1.0, // Border width when focused
                                                            ),
                                                          ),
                                                          enabledBorder:
                                                              const OutlineInputBorder(
                                                            borderSide:
                                                                BorderSide(
                                                                    color:
                                                                        greyDividerColor, // Border color when enabled (not focused)
                                                                    width: 0.7),
                                                          ),
                                                        ),
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter
                                                              .digitsOnly,
                                                          TimeTextInputFormatter(),
                                                        ],
                                                      ),
                                                    ),
                                                  ]),
                                              XmpDropDown(
                                                items: [
                                                  CommonString.select,
                                                  ...List.generate(
                                                    provider.reasondownTimeList
                                                        .length,
                                                    (index) {
                                                      return provider
                                                          .reasondownTimeList[
                                                              index]
                                                          .description
                                                          .toString();
                                                    },
                                                  )
                                                ],
                                                onChange: (val) {
                                                  if (provider
                                                      .reasondownTimeList
                                                      .isNotEmpty) {
                                                    downTimeList
                                                            .downTimeReasonDesc =
                                                        CommonString.select;
                                                    downTimeList
                                                        .downTimeReasonId = "";
                                                    if (val !=
                                                        CommonString.select) {
                                                      for (int i = 0;
                                                          i <
                                                              provider
                                                                  .reasondownTimeList
                                                                  .length;
                                                          i++) {
                                                        if (val ==
                                                            provider
                                                                .reasondownTimeList[
                                                                    i]
                                                                .description) {
                                                          setState(() {
                                                            downTimeList
                                                                    .downTimeReasonDesc =
                                                                provider
                                                                    .reasondownTimeList[
                                                                        i]
                                                                    .description;
                                                            downTimeList
                                                                    .downTimeReasonId =
                                                                provider
                                                                    .reasondownTimeList[
                                                                        i]
                                                                    .enumId;
                                                          });
                                                        }
                                                      }
                                                    } else if (val ==
                                                        CommonString.select) {
                                                      setState(() {
                                                        downTimeList
                                                                .downTimeReasonDesc =
                                                            CommonString.select;
                                                        downTimeList
                                                            .downTimeReasonId = "";
                                                      });
                                                    }
                                                  }
                                                },
                                                selectedItem: downTimeList
                                                    .downTimeReasonDesc,
                                                requiredfield: true,
                                                labeltext: CommonString.reason,
                                              ),
                                            ],
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              20.0, 10.0, 20.0, 0.0),
                                          child: Column(
                                            children: [
                                              Row(
                                                children: [
                                                  RichText(
                                                    text: TextSpan(
                                                      text:
                                                          CommonString.comments,
                                                      style: CommonStyle
                                                          .MainText14w400(),
                                                      children: [
                                                        TextSpan(
                                                            text: " *",
                                                            style: TextStyle(
                                                                color:
                                                                    xmpfailureMessage))
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4.0),
                                              XmpTextArea(
                                                controller: downTimeList
                                                    .downTimeComments,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            XmpButton(
                                              onPressed: () {
                                                setState(() {
                                                  if (_formKey.currentState!
                                                      .validate()) {
                                                    final downtime =
                                                        downTimeList
                                                            .downTimeTimeUI
                                                            .text;
                                                    final parsedDowntime =
                                                        parseTimeDownTime(
                                                            downtime);

                                                    if (parsedDowntime ==
                                                        null) {
                                                      provider.showMessagePopUp(
                                                          MSG_TYPE.ERROR,
                                                          'Invalid downtime');
                                                    } else {
                                                      final startTime =
                                                          parseTimeDownTime(provider
                                                              .createReportingLocalTable[
                                                                  index]
                                                              .startTimeUI
                                                              .text
                                                              .toString());
                                                      final endTime =
                                                          parseTimeDownTime(provider
                                                              .createReportingLocalTable[
                                                                  index]
                                                              .endTimeUI
                                                              .text
                                                              .toString());

                                                      if (startTime == null) {
                                                        provider.showMessagePopUp(
                                                            MSG_TYPE.ERROR,
                                                            'Invalid start time');
                                                      } else if (endTime ==
                                                          null) {
                                                        provider.showMessagePopUp(
                                                            MSG_TYPE.ERROR,
                                                            'Invalid end time');
                                                      } else {
                                                        // Convert start time and end time to DateTime
                                                        final startDateTime =
                                                            DateTime(
                                                                0,
                                                                1,
                                                                1,
                                                                startTime.hour,
                                                                startTime
                                                                    .minute);
                                                        var endDateTime =
                                                            DateTime(
                                                                0,
                                                                1,
                                                                1,
                                                                endTime.hour,
                                                                endTime.minute);

                                                        // Handle the case where end time is on the next day
                                                        if (endDateTime.isBefore(
                                                            startDateTime)) {
                                                          endDateTime =
                                                              endDateTime.add(
                                                                  const Duration(
                                                                      days: 1));
                                                        }

                                                        // Calculate the total duration in minutes
                                                        final durationInMinutes =
                                                            endDateTime
                                                                .difference(
                                                                    startDateTime)
                                                                .inMinutes;
                                                        final durationHours =
                                                            durationInMinutes ~/
                                                                60;
                                                        final durationMinutes =
                                                            durationInMinutes %
                                                                60;

                                                        // Calculate the downtime in minutes
                                                        final downtimeDuration =
                                                            (parsedDowntime
                                                                        .hour *
                                                                    60) +
                                                                parsedDowntime
                                                                    .minute;

                                                        if (downtimeDuration >
                                                            durationInMinutes) {
                                                          provider.showMessagePopUp(
                                                              MSG_TYPE.ERROR,
                                                              'Downtime must be within the total duration of $durationHours hours and $durationMinutes minutes between start time and end time');
                                                        } else if (downTimeList
                                                            .downTimeTimeUI
                                                            .text
                                                            .isEmpty) {
                                                          provider.showMessagePopUp(
                                                              MSG_TYPE.ERROR,
                                                              "${CommonString.time} ${CommonString.isRequired}");
                                                        } else if (downTimeList
                                                                .downTimeTimeUI
                                                                .text
                                                                .length !=
                                                            5) {
                                                          provider.showMessagePopUp(
                                                              MSG_TYPE.ERROR,
                                                              CommonString
                                                                  .pleaseEntertheCorrectTime);
                                                        } else if (downTimeList
                                                                .downTimeReasonId
                                                                .toString() ==
                                                            "") {
                                                          provider.showMessagePopUp(
                                                              MSG_TYPE.ERROR,
                                                              "${CommonString.reason} ${CommonString.isRequired}");
                                                        } else if (downTimeList
                                                            .downTimeComments
                                                            .text
                                                            .isEmpty) {
                                                          provider.showMessagePopUp(
                                                              MSG_TYPE.ERROR,
                                                              "${CommonString.comments} ${CommonString.isRequired}");
                                                        } else {
                                                          downTimeList
                                                                  .downTimeTimeApi
                                                                  .text =
                                                              convertTimeToMinutes(
                                                                  downtime);

                                                          provider
                                                              .createReportingLocalTable[
                                                                  index]
                                                              .downTime
                                                              .text = downtime;
                                                          Navigator.pop(
                                                              context);
                                                        }
                                                      }
                                                    }
                                                  }
                                                });
                                              },
                                              textarea:
                                                  "  ${CommonString.save}  ",
                                              color: mainColor,
                                              fontColor: whiteColor,
                                            )
                                          ],
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            )))),
              ),
            );
          });
        });
  }

  // POPUp for DownTime Widget
  Future rejectedDialogueBox(BuildContext context, RejectedPopup rejectedPopup,
      int index, machineName, productName, totalRejectedQty) {
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState1) =>
                Consumer<ProductionReportingProvider>(
                    builder: (context, provider, _) {
              // Calculate totalRejectedQty
              final totalRejectedQty =
                  rejectedPopup.rejectedDataTable.fold<int>(
                0,
                (previousValue, element) =>
                    previousValue + (int.tryParse(element.qty.toString()) ?? 0),
              );

              // 🔹 Auto-select rejectionLocation if only one option is available
              if (provider.rejectionLocation.isNotEmpty &&
                  provider.rejectionLocation.length == 1) {
                final onlyLocation = provider.rejectionLocation.first;
                rejectedPopup.rejectedLocationDesc =
                    onlyLocation.areaId; // for UI display
                rejectedPopup.rejectedLocationId =
                    onlyLocation.locationSeqId; // for API call
              }
              return Center(
                  child: Form(
                      key: _formKey,
                      child: SizedBox(
                          width: XmpResponsive.isDesktop(context) ||
                                  XmpResponsive.isTablet(context)
                              ? 1000
                              : 750,
                          height: XmpResponsive.isDesktop(context) ||
                                  XmpResponsive.isTablet(context)
                              ? provider.showMsgInPopUp
                                  ? 610
                                  : 560
                              : provider.showMsgInPopUp
                                  ? 670
                                  : 630,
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
                                      child: Padding(
                                          padding: const EdgeInsets.all(10.0),
                                          child: SizedBox(
                                            child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                        border: Border.all(
                                                            color: mainColor),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5.0),
                                                        color:
                                                            greydividerColor),
                                                    height: 40,
                                                    child: Row(
                                                      children: [
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20),
                                                          child: Text(
                                                              "${CommonString.rejected} ${CommonString.reason}"
                                                                  .toUpperCase(),
                                                              style: CommonStyle
                                                                  .MainText16w600()),
                                                        ),
                                                        const Spacer(),
                                                        InkWell(
                                                            onTap: () {
                                                              setState(() {
                                                                Navigator.pop(
                                                                    context);
                                                                // Calculate totalRejectedQty
                                                                provider
                                                                        .createReportingLocalTable[
                                                                            index]
                                                                        .rejectedQty
                                                                        .text =
                                                                    totalRejectedQty
                                                                        .toString();
                                                              });
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: mainColor,
                                                            )),
                                                        const SizedBox(width: 5)
                                                      ],
                                                    ),
                                                  ),
                                                  provider.showMsgInPopUp
                                                      ? Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  top: 10.0,
                                                                  left: 10.0,
                                                                  right: 10.0),
                                                          child: Visibility(
                                                            visible: provider
                                                                .showMsgInPopUp,
                                                            child: Container(
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: provider
                                                                            .msgType ==
                                                                        MSG_TYPE
                                                                            .ERROR
                                                                    ? xmpFailureArea
                                                                    : xmpSuccessArea,
                                                                borderRadius:
                                                                    const BorderRadius
                                                                        .all(
                                                                  Radius
                                                                      .circular(
                                                                          5.0),
                                                                ),
                                                              ),
                                                              child: Padding(
                                                                padding: const EdgeInsets
                                                                        .symmetric(
                                                                    vertical:
                                                                        1.0,
                                                                    horizontal:
                                                                        16.0),
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Text(
                                                                        provider
                                                                            .msgText!,
                                                                        style:
                                                                            TextStyle(
                                                                          color: provider.msgType == MSG_TYPE.ERROR
                                                                              ? xmpfailureMessage
                                                                              : xmpSuccessMessage,
                                                                          fontSize:
                                                                              12.0,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Column(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        IconButton(
                                                                          icon:
                                                                              Icon(
                                                                            Icons.close,
                                                                            color: provider.msgType == MSG_TYPE.ERROR
                                                                                ? xmpfailureMessage
                                                                                : xmpSuccessMessage,
                                                                            size:
                                                                                15.0,
                                                                          ),
                                                                          onPressed:
                                                                              () {
                                                                            provider.removeMessagePopUp();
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
                                                    padding: const EdgeInsets
                                                            .fromLTRB(
                                                        20.0, 10.0, 20.0, 0.0),
                                                    child: GridView(
                                                      shrinkWrap: true,
                                                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisCount: XmpResponsive
                                                                      .isDesktop(
                                                                          context) ||
                                                                  XmpResponsive
                                                                      .isTablet(
                                                                          context)
                                                              ? 3
                                                              : 2,
                                                          mainAxisExtent: 60.0,
                                                          crossAxisSpacing:
                                                              30.0,
                                                          mainAxisSpacing: 0.0),
                                                      children: [
                                                        Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      text: CommonString
                                                                          .machine,
                                                                      style: CommonStyle
                                                                          .MainText14w400(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 4.0),
                                                              XmpTextField(
                                                                  readOnly:
                                                                      true,
                                                                  controller: TextEditingController(
                                                                      text: machineName
                                                                          .toString()),
                                                                  style: CommonStyle
                                                                      .MainText14w400())
                                                            ]),
                                                        Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      text: CommonString
                                                                          .product,
                                                                      style: CommonStyle
                                                                          .MainText14w400(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 4.0),
                                                              XmpTextField(
                                                                  readOnly:
                                                                      true,
                                                                  controller: TextEditingController(
                                                                      text: productName
                                                                          .toString()),
                                                                  style: CommonStyle
                                                                      .MainText14w400())
                                                            ]),
                                                        Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      text: CommonString
                                                                          .totalRejectionQty,
                                                                      style: CommonStyle
                                                                          .MainText14w400(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 4.0),
                                                              XmpTextField(
                                                                  readOnly:
                                                                      true,
                                                                  controller: TextEditingController(
                                                                      text: totalRejectedQty
                                                                          .toString()),
                                                                  style: CommonStyle
                                                                      .MainText14w400())
                                                            ]),
                                                      ],
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding: const EdgeInsets
                                                            .fromLTRB(
                                                        20.0, 10.0, 20.0, 0.0),
                                                    child: GridView(
                                                      shrinkWrap: true,
                                                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisCount: XmpResponsive
                                                                      .isDesktop(
                                                                          context) ||
                                                                  XmpResponsive
                                                                      .isTablet(
                                                                          context)
                                                              ? 3
                                                              : 1,
                                                          mainAxisExtent: 60.0,
                                                          crossAxisSpacing:
                                                              30.0,
                                                          mainAxisSpacing: 0.0),
                                                      children: [
                                                        // Sized Box
                                                        XmpDropDown(
                                                          items: [
                                                            CommonString.select,
                                                            ...List.generate(
                                                              provider
                                                                  .rejectionLocation
                                                                  .length,
                                                              (index) {
                                                                return provider
                                                                    .rejectionLocation[
                                                                        index]
                                                                    .areaId
                                                                    .toString();
                                                              },
                                                            )
                                                          ],
                                                          onChange: (val) {
                                                            if (provider
                                                                .rejectionLocation
                                                                .isNotEmpty) {
                                                              rejectedPopup
                                                                      .rejectedLocationDesc =
                                                                  CommonString
                                                                      .select;
                                                              rejectedPopup
                                                                  .rejectedLocationId = "";
                                                              if (val !=
                                                                  CommonString
                                                                      .select) {
                                                                for (int i = 0;
                                                                    i <
                                                                        provider
                                                                            .rejectionLocation
                                                                            .length;
                                                                    i++) {
                                                                  if (val ==
                                                                      provider
                                                                          .rejectionLocation[
                                                                              i]
                                                                          .areaId) {
                                                                    setState(
                                                                        () {
                                                                      rejectedPopup.rejectedLocationDesc = provider
                                                                          .rejectionLocation[
                                                                              i]
                                                                          .areaId;
                                                                      rejectedPopup.rejectedLocationId = provider
                                                                          .rejectionLocation[
                                                                              i]
                                                                          .locationSeqId;
                                                                    });
                                                                  }
                                                                }
                                                              } else if (val ==
                                                                  CommonString
                                                                      .select) {
                                                                setState(() {
                                                                  rejectedPopup
                                                                          .rejectedLocationDesc =
                                                                      CommonString
                                                                          .select;
                                                                  rejectedPopup
                                                                      .rejectedLocationId = "";
                                                                });
                                                              }
                                                            }
                                                          },
                                                          selectedItem:
                                                              rejectedPopup
                                                                  .rejectedLocationDesc,
                                                          requiredfield: true,
                                                          labeltext:
                                                              CommonString
                                                                  .location,
                                                        ),
                                                        // Rejected Reason
                                                        XmpDropDown(
                                                          items: [
                                                            CommonString.select,
                                                            ...List.generate(
                                                              provider
                                                                  .rejectionReason
                                                                  .length,
                                                              (index) {
                                                                return provider
                                                                    .rejectionReason[
                                                                        index]
                                                                    .description
                                                                    .toString();
                                                              },
                                                            )
                                                          ],
                                                          onChange: (val) {
                                                            if (provider
                                                                .rejectionReason
                                                                .isNotEmpty) {
                                                              rejectedPopup
                                                                      .rejectedReasonDesc =
                                                                  CommonString
                                                                      .select;
                                                              rejectedPopup
                                                                  .rejectedReasonId = "";
                                                              if (val !=
                                                                  CommonString
                                                                      .select) {
                                                                for (int i = 0;
                                                                    i <
                                                                        provider
                                                                            .rejectionReason
                                                                            .length;
                                                                    i++) {
                                                                  if (val ==
                                                                      provider
                                                                          .rejectionReason[
                                                                              i]
                                                                          .description) {
                                                                    setState(
                                                                        () {
                                                                      rejectedPopup.rejectedReasonDesc = provider
                                                                          .rejectionReason[
                                                                              i]
                                                                          .description;
                                                                      rejectedPopup.rejectedReasonId = provider
                                                                          .rejectionReason[
                                                                              i]
                                                                          .enumId;
                                                                    });
                                                                  }
                                                                }
                                                              } else if (val ==
                                                                  CommonString
                                                                      .select) {
                                                                setState(() {
                                                                  rejectedPopup
                                                                          .rejectedReasonDesc =
                                                                      CommonString
                                                                          .select;
                                                                  rejectedPopup
                                                                      .rejectedReasonId = "";
                                                                });
                                                              }
                                                            }
                                                          },
                                                          selectedItem:
                                                              rejectedPopup
                                                                  .rejectedReasonDesc,
                                                          requiredfield: true,
                                                          labeltext:
                                                              CommonString
                                                                  .reason,
                                                        ),
                                                        // Rejected Qty
                                                        Column(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                RichText(
                                                                  text:
                                                                      TextSpan(
                                                                    text:
                                                                        CommonString
                                                                            .qty,
                                                                    style: CommonStyle
                                                                        .MainText14w400(),
                                                                    children: [
                                                                      TextSpan(
                                                                          text:
                                                                              " *",
                                                                          style:
                                                                              TextStyle(color: xmpfailureMessage))
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(
                                                                height: 4.0),
                                                            XmpTextField(
                                                              controller:
                                                                  rejectedPopup
                                                                      .rejectedQty,
                                                              textInputType:
                                                                  TextInputType
                                                                      .number,
                                                              maxLength: 8,
                                                              inputFormatters: [
                                                                FilteringTextInputFormatter
                                                                    .allow(RegExp(
                                                                        r'^\d*\.?\d*$')),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 5.0),
                                                  // Rejected Add Button
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Column(
                                                        children: [
                                                          const SizedBox(
                                                              height: 20.0),
                                                          XmpButton(
                                                            onPressed: () {
                                                              setState(() {
                                                                if (rejectedPopup
                                                                        .rejectedLocationId ==
                                                                    "") {
                                                                  provider.showMessagePopUp(
                                                                      MSG_TYPE
                                                                          .ERROR,
                                                                      'Please select the Location');
                                                                } else if (rejectedPopup
                                                                        .rejectedReasonId ==
                                                                    "") {
                                                                  provider.showMessagePopUp(
                                                                      MSG_TYPE
                                                                          .ERROR,
                                                                      'Please select the Reason');
                                                                } else if (rejectedPopup
                                                                        .rejectedQty
                                                                        .text
                                                                        .isEmpty ||
                                                                    rejectedPopup
                                                                            .rejectedQty
                                                                            .text ==
                                                                        "0") {
                                                                  provider.showMessagePopUp(
                                                                      MSG_TYPE
                                                                          .ERROR,
                                                                      'Please enter the qty');
                                                                } else {
                                                                  // 🔹 Check for duplicate reasonId
                                                                  bool
                                                                      isDuplicate =
                                                                      rejectedPopup
                                                                          .rejectedDataTable
                                                                          .any(
                                                                    (element) =>
                                                                        element.rejectedReasId ==
                                                                            rejectedPopup
                                                                                .rejectedReasonId &&
                                                                        element.rejectLocationId ==
                                                                            rejectedPopup.rejectedLocationId,
                                                                  );
                                                                  if (isDuplicate) {
                                                                    provider.showMessagePopUp(
                                                                        MSG_TYPE
                                                                            .ERROR,
                                                                        'This Reason is already selected for this Location');
                                                                  } else {
                                                                    setState1(
                                                                        () {
                                                                      rejectedPopup
                                                                          .rejectedDataTable
                                                                          .add(
                                                                        RejectedDataTable(
                                                                          rejectLocationId:
                                                                              rejectedPopup.rejectedLocationId,
                                                                          rejectedReasDesc:
                                                                              rejectedPopup.rejectedReasonDesc,
                                                                          rejectedReasId:
                                                                              rejectedPopup.rejectedReasonId,
                                                                          qty: rejectedPopup
                                                                              .rejectedQty
                                                                              .text,
                                                                        ),
                                                                      );
                                                                    });

                                                                    setState1(
                                                                        () {
                                                                      rejectedPopup
                                                                              .rejectedQty =
                                                                          TextEditingController();
                                                                    });
                                                                    setState(
                                                                        () {
                                                                      rejectedPopup
                                                                          .rejectedReasonId = "";
                                                                      rejectedPopup
                                                                              .rejectedReasonDesc =
                                                                          CommonString
                                                                              .select;
                                                                    });
                                                                  }
                                                                }
                                                              });
                                                            },
                                                            textarea:
                                                                "  ${CommonString.add}  ",
                                                            color: mainColor,
                                                            fontColor:
                                                                whiteColor,
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                  const SizedBox(height: 5.0),
                                                  rejectedPopup
                                                          .rejectedDataTable
                                                          .isEmpty
                                                      ? nodataFounddata()
                                                      : Expanded(
                                                          child: Container(
                                                            margin: XmpResponsive
                                                                    .isDesktop(
                                                                        context)
                                                                ? const EdgeInsets
                                                                    .all(10)
                                                                : const EdgeInsets
                                                                    .all(0),
                                                            color: XmpResponsive
                                                                    .isDesktop(
                                                                        context)
                                                                ? xmpPrimeColor
                                                                : xmpTableAreaColor,
                                                            width:
                                                                MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width,
                                                            child: ListView(
                                                              scrollDirection:
                                                                  Axis.vertical,
                                                              children: [
                                                                Center(
                                                                    child:
                                                                        Container(
                                                                  width: MediaQuery.of(
                                                                          context)
                                                                      .size
                                                                      .width,
                                                                  decoration:
                                                                      const BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius.all(
                                                                            Radius.circular(8)),
                                                                    boxShadow: <
                                                                        BoxShadow>[
                                                                      BoxShadow(
                                                                        color: Color.fromRGBO(
                                                                            0,
                                                                            0,
                                                                            0,
                                                                            0.2),
                                                                        blurRadius:
                                                                            3.0,
                                                                        offset: Offset(
                                                                            0.0,
                                                                            0.75),
                                                                      ),
                                                                    ],
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                  child: Theme(
                                                                    data:
                                                                        ThemeData(
                                                                      splashColor:
                                                                          Colors
                                                                              .transparent,
                                                                      highlightColor:
                                                                          Colors
                                                                              .transparent,
                                                                      hoverColor:
                                                                          Colors
                                                                              .transparent,
                                                                      focusColor:
                                                                          Colors
                                                                              .transparent,
                                                                    ),
                                                                    child:
                                                                        SingleChildScrollView(
                                                                      child:
                                                                          DataTable(
                                                                        headingRowHeight:
                                                                            35,
                                                                        sortColumnIndex:
                                                                            1,
                                                                        columnSpacing:
                                                                            32.0,
                                                                        dataRowHeight:
                                                                            35,
                                                                        border: TableBorder(
                                                                            verticalInside:
                                                                                BorderSide(color: xmpBorder, width: 0.5)),
                                                                        decoration:
                                                                            const BoxDecoration(
                                                                          border:
                                                                              Border(
                                                                            top:
                                                                                BorderSide(width: 1.0, color: Color.fromRGBO(211, 211, 211, 0.5)),
                                                                            bottom:
                                                                                BorderSide(width: 1.0, color: Color.fromRGBO(211, 211, 211, 0.5)),
                                                                          ),
                                                                        ),
                                                                        headingRowColor: MaterialStateColor.resolveWith((states) => const Color.fromRGBO(
                                                                            248,
                                                                            248,
                                                                            249,
                                                                            1)),
                                                                        columns: const [
                                                                          DataColumn(
                                                                              label: Text("Sl. No")),
                                                                          DataColumn(
                                                                              label: Text("Reason")),
                                                                          DataColumn(
                                                                              label: Text("Qty")),
                                                                          DataColumn(
                                                                              label: Text("Action")), // 👈 Added column
                                                                        ],
                                                                        rows: List
                                                                            .generate(
                                                                          rejectedPopup
                                                                              .rejectedDataTable
                                                                              .length,
                                                                          (index) {
                                                                            final item =
                                                                                rejectedPopup.rejectedDataTable[index];
                                                                            return DataRow(cells: [
                                                                              DataCell(Text((index + 1).toString())),
                                                                              DataCell(Text(item.rejectedReasDesc ?? "")),
                                                                              DataCell(Text(item.qty.toString())),
                                                                              DataCell(
                                                                                IconButton(
                                                                                  icon: const Icon(Icons.delete, color: Colors.red),
                                                                                  onPressed: () {
                                                                                    // 👇 Remove from list and refresh UI
                                                                                    setState1(() {
                                                                                      rejectedPopup.rejectedDataTable.removeAt(index);
                                                                                    });
                                                                                  },
                                                                                ),
                                                                              ),
                                                                            ]);
                                                                          },
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ))
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                ]),
                                          )))),
                            ),
                          ))));
            }),
          );
        });
  }

  // Rework
  // POPUp for DownTime Widget
  Future reWorkDialogueBox(BuildContext context, ReworkPopup reWorkPopup,
      int index, machineName, productName, totalReworkQty) {
    return showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState1) =>
                Consumer<ProductionReportingProvider>(
                    builder: (context, provider, _) {
              // Calculate totalRejectedQty
              final totalReworkQty = reWorkPopup.reworkDataTable.fold<int>(
                0,
                (previousValue, element) =>
                    previousValue + (int.tryParse(element.qty.toString()) ?? 0),
              );

              if (provider.reworkLocation.isNotEmpty &&
                  provider.reworkLocation.length == 1) {
                final onlyLocation = provider.reworkLocation.first;
                reWorkPopup.reworkLocationDesc =
                    onlyLocation.areaId; // for UI display
                reWorkPopup.reworkLocationId =
                    onlyLocation.locationSeqId; // for API call
              }
              return Center(
                  child: Form(
                      key: _formKey,
                      child: SizedBox(
                          width: XmpResponsive.isDesktop(context) ||
                                  XmpResponsive.isTablet(context)
                              ? 1000
                              : 750,
                          height: XmpResponsive.isDesktop(context) ||
                                  XmpResponsive.isTablet(context)
                              ? provider.showMsgInPopUp
                                  ? 610
                                  : 560
                              : provider.showMsgInPopUp
                                  ? 670
                                  : 630,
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
                                      child: Padding(
                                          padding: const EdgeInsets.all(10.0),
                                          child: SizedBox(
                                            child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                        border: Border.all(
                                                            color: mainColor),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5.0),
                                                        color:
                                                            greydividerColor),
                                                    height: 40,
                                                    child: Row(
                                                      children: [
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  left: 20),
                                                          child: Text(
                                                              "${CommonString.rework} ${CommonString.reason}"
                                                                  .toUpperCase(),
                                                              style: CommonStyle
                                                                  .MainText16w600()),
                                                        ),
                                                        const Spacer(),
                                                        InkWell(
                                                            onTap: () {
                                                              setState(() {
                                                                Navigator.pop(
                                                                    context);
                                                                provider
                                                                        .createReportingLocalTable[
                                                                            index]
                                                                        .reworkQty
                                                                        .text =
                                                                    totalReworkQty
                                                                        .toString();
                                                              });
                                                            },
                                                            child: const Icon(
                                                              Icons.cancel,
                                                              color: mainColor,
                                                            )),
                                                        const SizedBox(width: 5)
                                                      ],
                                                    ),
                                                  ),
                                                  provider.showMsgInPopUp
                                                      ? Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                      .only(
                                                                  top: 10.0,
                                                                  left: 10.0,
                                                                  right: 10.0),
                                                          child: Visibility(
                                                            visible: provider
                                                                .showMsgInPopUp,
                                                            child: Container(
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: provider
                                                                            .msgType ==
                                                                        MSG_TYPE
                                                                            .ERROR
                                                                    ? xmpFailureArea
                                                                    : xmpSuccessArea,
                                                                borderRadius:
                                                                    const BorderRadius
                                                                        .all(
                                                                  Radius
                                                                      .circular(
                                                                          5.0),
                                                                ),
                                                              ),
                                                              child: Padding(
                                                                padding: const EdgeInsets
                                                                        .symmetric(
                                                                    vertical:
                                                                        1.0,
                                                                    horizontal:
                                                                        16.0),
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Expanded(
                                                                      child:
                                                                          Text(
                                                                        provider
                                                                            .msgText!,
                                                                        style:
                                                                            TextStyle(
                                                                          color: provider.msgType == MSG_TYPE.ERROR
                                                                              ? xmpfailureMessage
                                                                              : xmpSuccessMessage,
                                                                          fontSize:
                                                                              12.0,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    Column(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        IconButton(
                                                                          icon:
                                                                              Icon(
                                                                            Icons.close,
                                                                            color: provider.msgType == MSG_TYPE.ERROR
                                                                                ? xmpfailureMessage
                                                                                : xmpSuccessMessage,
                                                                            size:
                                                                                15.0,
                                                                          ),
                                                                          onPressed:
                                                                              () {
                                                                            provider.removeMessagePopUp();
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
                                                    padding: const EdgeInsets
                                                            .fromLTRB(
                                                        20.0, 10.0, 20.0, 0.0),
                                                    child: GridView(
                                                      shrinkWrap: true,
                                                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisCount: XmpResponsive
                                                                      .isDesktop(
                                                                          context) ||
                                                                  XmpResponsive
                                                                      .isTablet(
                                                                          context)
                                                              ? 3
                                                              : 1,
                                                          mainAxisExtent: 60.0,
                                                          crossAxisSpacing:
                                                              30.0,
                                                          mainAxisSpacing: 0.0),
                                                      children: [
                                                        Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      text: CommonString
                                                                          .machine,
                                                                      style: CommonStyle
                                                                          .MainText14w400(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 4.0),
                                                              XmpTextField(
                                                                  readOnly:
                                                                      true,
                                                                  controller: TextEditingController(
                                                                      text: machineName
                                                                          .toString()),
                                                                  style: CommonStyle
                                                                      .MainText14w400())
                                                            ]),
                                                        Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      text: CommonString
                                                                          .product,
                                                                      style: CommonStyle
                                                                          .MainText14w400(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 4.0),
                                                              XmpTextField(
                                                                  readOnly:
                                                                      true,
                                                                  controller: TextEditingController(
                                                                      text: productName
                                                                          .toString()),
                                                                  style: CommonStyle
                                                                      .MainText14w400())
                                                            ]),
                                                        Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      text: CommonString
                                                                          .totalReworkQty,
                                                                      style: CommonStyle
                                                                          .MainText14w400(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 4.0),
                                                              XmpTextField(
                                                                  readOnly:
                                                                      true,
                                                                  controller: TextEditingController(
                                                                      text: totalReworkQty
                                                                          .toString()),
                                                                  style: CommonStyle
                                                                      .MainText14w400())
                                                            ]),
                                                      ],
                                                    ),
                                                  ),
                                                  Padding(
                                                      padding: const EdgeInsets
                                                              .fromLTRB(20.0,
                                                          10.0, 20.0, 0.0),
                                                      child: GridView(
                                                        shrinkWrap: true,
                                                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                            crossAxisCount: XmpResponsive
                                                                        .isDesktop(
                                                                            context) ||
                                                                    XmpResponsive
                                                                        .isTablet(
                                                                            context)
                                                                ? 3
                                                                : 1,
                                                            mainAxisExtent:
                                                                60.0,
                                                            crossAxisSpacing:
                                                                30.0,
                                                            mainAxisSpacing:
                                                                0.0),
                                                        children: [
                                                          // Sized Box
                                                          XmpDropDown(
                                                            items: [
                                                              CommonString
                                                                  .select,
                                                              ...List.generate(
                                                                provider
                                                                    .reworkLocation
                                                                    .length,
                                                                (index) {
                                                                  return provider
                                                                      .reworkLocation[
                                                                          index]
                                                                      .areaId
                                                                      .toString();
                                                                },
                                                              )
                                                            ],
                                                            onChange: (val) {
                                                              if (provider
                                                                  .reworkLocation
                                                                  .isNotEmpty) {
                                                                reWorkPopup
                                                                        .reworkLocationDesc =
                                                                    CommonString
                                                                        .select;
                                                                reWorkPopup
                                                                    .reworkLocationId = "";
                                                                if (val !=
                                                                    CommonString
                                                                        .select) {
                                                                  for (int i =
                                                                          0;
                                                                      i <
                                                                          provider
                                                                              .reworkLocation
                                                                              .length;
                                                                      i++) {
                                                                    if (val ==
                                                                        provider
                                                                            .reworkLocation[i]
                                                                            .areaId) {
                                                                      setState(
                                                                          () {
                                                                        reWorkPopup.reworkLocationDesc = provider
                                                                            .reworkLocation[i]
                                                                            .areaId;
                                                                        reWorkPopup.reworkLocationId = provider
                                                                            .reworkLocation[i]
                                                                            .locationSeqId;
                                                                      });
                                                                    }
                                                                  }
                                                                } else if (val ==
                                                                    CommonString
                                                                        .select) {
                                                                  setState(() {
                                                                    reWorkPopup
                                                                            .reworkLocationDesc =
                                                                        CommonString
                                                                            .select;
                                                                    reWorkPopup
                                                                        .reworkLocationId = "";
                                                                  });
                                                                }
                                                              }
                                                            },
                                                            selectedItem:
                                                                reWorkPopup
                                                                    .reworkLocationDesc,
                                                            requiredfield: true,
                                                            labeltext:
                                                                CommonString
                                                                    .location,
                                                          ),
                                                          // Rejected Reason
                                                          XmpDropDown(
                                                            items: [
                                                              CommonString
                                                                  .select,
                                                              ...List.generate(
                                                                provider
                                                                    .reworkReason
                                                                    .length,
                                                                (index) {
                                                                  return provider
                                                                      .reworkReason[
                                                                          index]
                                                                      .description
                                                                      .toString();
                                                                },
                                                              )
                                                            ],
                                                            onChange: (val) {
                                                              if (provider
                                                                  .reworkReason
                                                                  .isNotEmpty) {
                                                                reWorkPopup
                                                                        .reworkReasonDesc =
                                                                    CommonString
                                                                        .select;
                                                                reWorkPopup
                                                                    .reworkReasonId = "";
                                                                if (val !=
                                                                    CommonString
                                                                        .select) {
                                                                  for (int i =
                                                                          0;
                                                                      i <
                                                                          provider
                                                                              .reworkReason
                                                                              .length;
                                                                      i++) {
                                                                    if (val ==
                                                                        provider
                                                                            .reworkReason[i]
                                                                            .description) {
                                                                      setState(
                                                                          () {
                                                                        reWorkPopup.reworkReasonDesc = provider
                                                                            .reworkReason[i]
                                                                            .description;
                                                                        reWorkPopup.reworkReasonId = provider
                                                                            .reworkReason[i]
                                                                            .enumId;
                                                                      });
                                                                    }
                                                                  }
                                                                } else if (val ==
                                                                    CommonString
                                                                        .select) {
                                                                  setState(() {
                                                                    reWorkPopup
                                                                            .reworkReasonDesc =
                                                                        CommonString
                                                                            .select;
                                                                    reWorkPopup
                                                                        .reworkReasonId = "";
                                                                  });
                                                                }
                                                              }
                                                            },
                                                            selectedItem:
                                                                reWorkPopup
                                                                    .reworkReasonDesc,
                                                            requiredfield: true,
                                                            labeltext:
                                                                CommonString
                                                                    .reason,
                                                          ),
                                                          // Rejected Qty
                                                          Column(
                                                            children: [
                                                              Row(
                                                                children: [
                                                                  RichText(
                                                                    text:
                                                                        TextSpan(
                                                                      text: CommonString
                                                                          .qty,
                                                                      style: CommonStyle
                                                                          .MainText14w400(),
                                                                      children: [
                                                                        TextSpan(
                                                                            text:
                                                                                " *",
                                                                            style:
                                                                                TextStyle(color: xmpfailureMessage))
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                              const SizedBox(
                                                                  height: 4.0),
                                                              XmpTextField(
                                                                controller:
                                                                    reWorkPopup
                                                                        .reworkQty,
                                                                textInputType:
                                                                    TextInputType
                                                                        .number,
                                                                maxLength: 8,
                                                                inputFormatters: [
                                                                  FilteringTextInputFormatter
                                                                      .allow(RegExp(
                                                                          r'^\d*\.?\d*$')),
                                                                ],
                                                              ),
                                                            ],
                                                          ),
                                                          // Rejected Add Button
                                                        ],
                                                      )),
                                                  const SizedBox(height: 5.0),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      Column(
                                                        children: [
                                                          const SizedBox(
                                                              height: 20.0),
                                                          XmpButton(
                                                            onPressed: () {
                                                              setState(() {
                                                                if (reWorkPopup
                                                                        .reworkLocationId ==
                                                                    "") {
                                                                  provider.showMessagePopUp(
                                                                      MSG_TYPE
                                                                          .ERROR,
                                                                      'Please select the Location');
                                                                } else if (reWorkPopup
                                                                        .reworkReasonId ==
                                                                    "") {
                                                                  provider.showMessagePopUp(
                                                                      MSG_TYPE
                                                                          .ERROR,
                                                                      'Please select the Reason');
                                                                } else if (reWorkPopup
                                                                        .reworkQty
                                                                        .text
                                                                        .isEmpty ||
                                                                    reWorkPopup
                                                                            .reworkQty
                                                                            .text ==
                                                                        "0") {
                                                                  provider.showMessagePopUp(
                                                                      MSG_TYPE
                                                                          .ERROR,
                                                                      'Please enter the qty');
                                                                } else {
                                                                  // 🔹 Check for duplicate reasonId
                                                                  bool
                                                                      isDuplicate =
                                                                      reWorkPopup
                                                                          .reworkDataTable
                                                                          .any(
                                                                    (element) =>
                                                                        element.reWorkReasId ==
                                                                            reWorkPopup
                                                                                .reworkReasonId &&
                                                                        element.reWorkLocationId ==
                                                                            reWorkPopup.reworkLocationId,
                                                                  );
                                                                  if (isDuplicate) {
                                                                    provider.showMessagePopUp(
                                                                        MSG_TYPE
                                                                            .ERROR,
                                                                        'This Reason is already selected for this Location');
                                                                  } else {
                                                                    setState1(
                                                                        () {
                                                                      reWorkPopup.reworkDataTable.add(ReworkDataTable(
                                                                          reWorkLocationId: reWorkPopup
                                                                              .reworkLocationId,
                                                                          reWorkReasDesc: reWorkPopup
                                                                              .reworkReasonDesc,
                                                                          reWorkReasId: reWorkPopup
                                                                              .reworkReasonId,
                                                                          qty: reWorkPopup
                                                                              .reworkQty
                                                                              .text));
                                                                    });

                                                                    setState1(
                                                                        () {
                                                                      reWorkPopup
                                                                              .reworkQty =
                                                                          TextEditingController();
                                                                    });
                                                                    setState(
                                                                        () {
                                                                      reWorkPopup
                                                                          .reworkReasonId = "";
                                                                      reWorkPopup
                                                                              .reworkReasonDesc =
                                                                          CommonString
                                                                              .select;
                                                                    });
                                                                  }
                                                                }
                                                              });
                                                            },
                                                            textarea:
                                                                "  ${CommonString.add}  ",
                                                            color: mainColor,
                                                            fontColor:
                                                                whiteColor,
                                                          ),
                                                        ],
                                                      )
                                                    ],
                                                  ),
                                                  const SizedBox(height: 5.0),
                                                  reWorkPopup.reworkDataTable
                                                          .isEmpty
                                                      ? nodataFounddata()
                                                      : Expanded(
                                                          child: Container(
                                                            margin: XmpResponsive
                                                                    .isDesktop(
                                                                        context)
                                                                ? const EdgeInsets
                                                                    .all(10)
                                                                : const EdgeInsets
                                                                    .all(0),
                                                            color: XmpResponsive
                                                                    .isDesktop(
                                                                        context)
                                                                ? xmpPrimeColor
                                                                : xmpTableAreaColor,
                                                            width:
                                                                MediaQuery.of(
                                                                        context)
                                                                    .size
                                                                    .width,
                                                            child: ListView(
                                                              scrollDirection:
                                                                  Axis.vertical,
                                                              children: [
                                                                Center(
                                                                    child:
                                                                        Container(
                                                                  width: MediaQuery.of(
                                                                          context)
                                                                      .size
                                                                      .width,
                                                                  decoration:
                                                                      const BoxDecoration(
                                                                    borderRadius:
                                                                        BorderRadius.all(
                                                                            Radius.circular(8)),
                                                                    boxShadow: <
                                                                        BoxShadow>[
                                                                      BoxShadow(
                                                                        color: Color.fromRGBO(
                                                                            0,
                                                                            0,
                                                                            0,
                                                                            0.2),
                                                                        blurRadius:
                                                                            3.0,
                                                                        offset: Offset(
                                                                            0.0,
                                                                            0.75),
                                                                      ),
                                                                    ],
                                                                    color: Colors
                                                                        .white,
                                                                  ),
                                                                  child: Theme(
                                                                    data:
                                                                        ThemeData(
                                                                      splashColor:
                                                                          Colors
                                                                              .transparent,
                                                                      highlightColor:
                                                                          Colors
                                                                              .transparent,
                                                                      hoverColor:
                                                                          Colors
                                                                              .transparent,
                                                                      focusColor:
                                                                          Colors
                                                                              .transparent,
                                                                    ),
                                                                    child:
                                                                        SingleChildScrollView(
                                                                      child:
                                                                          DataTable(
                                                                        headingRowHeight:
                                                                            35,
                                                                        sortColumnIndex:
                                                                            1,
                                                                        columnSpacing:
                                                                            32.0,
                                                                        dataRowHeight:
                                                                            35,
                                                                        border: TableBorder(
                                                                            verticalInside:
                                                                                BorderSide(color: xmpBorder, width: 0.5)),
                                                                        decoration:
                                                                            const BoxDecoration(
                                                                          border:
                                                                              Border(
                                                                            top:
                                                                                BorderSide(width: 1.0, color: Color.fromRGBO(211, 211, 211, 0.5)),
                                                                            bottom:
                                                                                BorderSide(width: 1.0, color: Color.fromRGBO(211, 211, 211, 0.5)),
                                                                          ),
                                                                        ),
                                                                        headingRowColor: MaterialStateColor.resolveWith((states) => const Color.fromRGBO(
                                                                            248,
                                                                            248,
                                                                            249,
                                                                            1)),
                                                                        columns: const [
                                                                          DataColumn(
                                                                              label: Text("Sl. No")),
                                                                          DataColumn(
                                                                              label: Text("Reason")),
                                                                          DataColumn(
                                                                              label: Text("Qty")),
                                                                          DataColumn(
                                                                              label: Text("Action")), // 👈 Added column
                                                                        ],
                                                                        rows: List
                                                                            .generate(
                                                                          reWorkPopup
                                                                              .reworkDataTable
                                                                              .length,
                                                                          (index) {
                                                                            final item =
                                                                                reWorkPopup.reworkDataTable[index];
                                                                            return DataRow(cells: [
                                                                              DataCell(Text((index + 1).toString())),
                                                                              DataCell(Text(item.reWorkReasDesc ?? "")),
                                                                              DataCell(Text(item.qty.toString())),
                                                                              DataCell(
                                                                                IconButton(
                                                                                  icon: const Icon(Icons.delete, color: Colors.red),
                                                                                  onPressed: () {
                                                                                    // 👇 Remove from list and refresh UI
                                                                                    setState1(() {
                                                                                      reWorkPopup.reworkDataTable.removeAt(index);
                                                                                    });
                                                                                  },
                                                                                ),
                                                                              )
                                                                            ]);
                                                                          },
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ))
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                ]),
                                          )))),
                            ),
                          ))));
            }),
          );
        });
  }
}
