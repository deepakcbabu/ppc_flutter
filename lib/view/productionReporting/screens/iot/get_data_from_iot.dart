// ignore_for_file: library_private_types_in_public_api, sort_child_properties_last, unused_local_variable, use_build_context_synchronously

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_model/ApiError.dart';
import 'package:suja_flutter/view/productionReporting/utilis/common_utils.dart';
import 'package:intl/intl.dart';
import '../../../../common_constants/api_keys.dart';
import '../../../../common_constants/endpoints.dart';
import '../../../../common_constants/txn_ids.dart';
import '../../../../common_network/api_service.dart';
import '../../../../common_themes/xmp_dialog_box.dart';
import '/common_config/enum.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/common_themes/xmp_textfield.dart';
import '/common_widgets/xmp_dropdown.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/productionReporting/api_provider/reporting_api_provider.dart';
import 'package:provider/provider.dart';
import '/utils/common_function.dart';

class GetDataFromIot extends StatefulWidget {
  const GetDataFromIot({Key? key}) : super(key: key);

  @override
  _GetDataFromIotState createState() => _GetDataFromIotState();
}

class _GetDataFromIotState extends State<GetDataFromIot> {
  String? totalProducedWtKg = '0.0';
  String? totalRejectedWtKg = '0.0';

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProductionReportingProvider>();
    Timer.run(() {
      provider.allClearField();
      provider.facilityDropdownApi(context, false, false);
      provider.shiftDropdownApi(context, false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionReportingProvider>(
      builder: (context, provider, child) {
        return Scaffold(
            backgroundColor: homepagecolor,
            body: ListView(
              children: [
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
                                            color: provider.msgType ==
                                                    MSG_TYPE.ERROR
                                                ? xmpfailureMessage
                                                : xmpSuccessMessage,
                                            fontSize: 12.0,
                                          ),
                                        ),
                                      ),
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          IconButton(
                                            icon: Icon(
                                              Icons.close,
                                              color: provider.msgType ==
                                                      MSG_TYPE.ERROR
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
                      child: Row(
                        children: [
                          IconButton(
                              onPressed: () {
                                Navigator.pushNamed(context,
                                    "suja/productionreporting/search");
                              },
                              icon: const Icon(Icons.arrow_back_ios, size: 16)),
                          Text(
                            CommonString.getDataFromIot,
                            style: CommonStyle.BlackText16w600(),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 20.0, left: 20.0),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.only(
                              right: 20.0, left: 20.0, top: 20.0, bottom: 10.0),
                          child: Column(
                            children: [
                              GridView(
                                shrinkWrap: true,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: XmpResponsive.isDesktop(
                                                context)
                                            ? 5
                                            : XmpResponsive.isTablet(context)
                                                ? 4
                                                : 1,
                                        mainAxisExtent: 80,
                                        crossAxisSpacing: 20,
                                        mainAxisSpacing: 0),
                                children: [
                                  // Facility Dropdown
                                  XmpDropDown(
                                    items: [
                                      CommonString.select,
                                      ...List.generate(
                                        provider.facilityList.length,
                                        (index) {
                                          return provider
                                              .facilityList[index].facilityName
                                              .toString();
                                        },
                                      )
                                    ],
                                    onChange: (val) {
                                      if (provider.facilityList.isNotEmpty) {
                                        if (val != CommonString.select) {
                                          provider.iotWorkCenterDesc =
                                              CommonString.select;
                                          provider.iotWorkCenterId = "";
                                          provider.iotMachineDesc =
                                              CommonString.select;
                                          provider.iotMachineId = "";
                                          provider.machineNumberList = [];

                                          for (int i = 0;
                                              i < provider.facilityList.length;
                                              i++) {
                                            if (val ==
                                                provider.facilityList[i]
                                                    .facilityName) {
                                              setState(() {
                                                provider.iotFacilityDesc =
                                                    provider.facilityList[i]
                                                        .facilityName;
                                                provider.iotFacilityId =
                                                    provider.facilityList[i]
                                                        .facilityId;
                                                provider.workcenterDropdownApi(
                                                    context,
                                                    provider.iotFacilityId
                                                        .toString(),
                                                    false,
                                                    false);
                                              });
                                            }
                                          }
                                        } else if (val == CommonString.select) {
                                          setState(() {
                                            provider.iotFacilityDesc =
                                                CommonString.select;
                                            provider.iotFacilityId = "";
                                            provider.iotWorkCenterDesc =
                                                CommonString.select;
                                            provider.iotWorkCenterId = "";
                                            provider.iotMachineDesc =
                                                CommonString.select;
                                            provider.iotMachineId = "";
                                            provider.machineNumberList = [];
                                            provider.workCenterList = [];
                                          });
                                        }
                                      }
                                    },
                                    selectedItem: provider.iotFacilityDesc,
                                    labeltext: CommonString.facility,
                                    requiredfield: true,
                                  ),
                                  // Work Center Dropdown
                                  XmpDropDown(
                                    items: [
                                      CommonString.select,
                                      ...List.generate(
                                        provider.workCenterList.length,
                                        (index) {
                                          return provider.workCenterList[index]
                                              .workCenterDescription
                                              .toString();
                                        },
                                      )
                                    ],
                                    onChange: (val) {
                                      if (provider.workCenterList.isNotEmpty) {
                                        if (val != CommonString.select) {
                                          provider.iotMachineDesc =
                                              CommonString.select;
                                          provider.iotMachineId = "";
                                          provider.machineNumberList = [];

                                          for (int i = 0;
                                              i <
                                                  provider
                                                      .workCenterList.length;
                                              i++) {
                                            if (val ==
                                                provider.workCenterList[i]
                                                    .workCenterDescription) {
                                              setState(() {
                                                provider.iotWorkCenterDesc =
                                                    provider.workCenterList[i]
                                                        .workCenterDescription;
                                                provider.iotWorkCenterId =
                                                    provider.workCenterList[i]
                                                        .workCenterId;
                                                // provider.machineDropdownApi(
                                                //     context, provider.iotFacilityId.toString(), provider.iotWorkCenterId.toString());
                                              });
                                            }
                                          }
                                        } else if (val == CommonString.select) {
                                          setState(() {
                                            provider.iotWorkCenterDesc =
                                                CommonString.select;
                                            provider.iotWorkCenterId = "";
                                            // provider.iotMachineDesc = CommonString.select;
                                            // provider.iotMachineId = "";
                                            // provider.machineNumberList = [];
                                          });
                                        }
                                      }
                                    },
                                    selectedItem: provider.iotWorkCenterDesc,
                                    labeltext: CommonString.workCenter,
                                    requiredfield: true,
                                  ),
                                  // Machine Dropdown
                                  // XmpDropDown(
                                  //   items: [
                                  //     CommonString.select,
                                  //     ...List.generate(
                                  //       provider.machineNumberList.length,
                                  //       (index) {
                                  //         return provider.machineNumberList[index].description.toString();
                                  //       },
                                  //     )
                                  //   ],
                                  //   onChange: (val) {
                                  //     if (provider.machineNumberList.isNotEmpty) {
                                  //       if (val != CommonString.select) {
                                  //         for (int i = 0; i < provider.machineNumberList.length; i++) {
                                  //           if (val == provider.machineNumberList[i].description) {
                                  //             setState(() {
                                  //               provider.iotMachineDesc = provider.machineNumberList[i].description;
                                  //               provider.iotMachineId = provider.machineNumberList[i].workEffortId;
                                  //             });
                                  //           }
                                  //         }
                                  //       } else if (val == CommonString.select) {
                                  //         setState(() {
                                  //           provider.iotMachineDesc = CommonString.select;
                                  //           provider.iotMachineId = "";
                                  //         });
                                  //       }
                                  //     }
                                  //   },
                                  //   selectedItem: provider.iotMachineDesc,
                                  //   labeltext: CommonString.machine,
                                  // ),
                                  // Shift Dropdown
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
                                                provider
                                                    .shiftList[i].description) {
                                              setState(() {
                                                provider.iotShiftDesc = provider
                                                    .shiftList[i].description;
                                                provider.iotShiftId = provider
                                                    .shiftList[i].shiftId;
                                              });
                                            }
                                          }
                                        } else if (val == CommonString.select) {
                                          setState(() {
                                            provider.iotShiftDesc =
                                                CommonString.select;
                                            provider.iotShiftId = "";
                                          });
                                        }
                                      }
                                    },
                                    selectedItem: provider.iotShiftDesc,
                                    labeltext: CommonString.shift,
                                    requiredfield: true,
                                  ),
                                  // Date & Time Selector
                                  Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          10.0, 0.0, 10.0, 0.0),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                RichText(
                                                  text: TextSpan(
                                                    text:
                                                        "${CommonString.date} & ${CommonString.time} *",
                                                    style: CommonStyle
                                                        .MainText14w400(),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 5),
                                            XmpTextField(
                                              readOnly: true,
                                              filledColor: readOnlyFieldColor,
                                              suffixicon: provider
                                                      .iotDateController
                                                      .text
                                                      .isEmpty
                                                  ? const Icon(
                                                      Icons.calendar_month,
                                                      color: mainColor,
                                                    )
                                                  : IconButton(
                                                      onPressed: () {
                                                        setState(() {
                                                          provider.iotDateController =
                                                              TextEditingController();
                                                          provider.iotDateApiController =
                                                              TextEditingController();
                                                        });
                                                      },
                                                      icon: const Icon(
                                                        Icons.close,
                                                        color: mainColor,
                                                      )),
                                              press: () async {
                                                DateTime dateTime =
                                                    await getDateTime(context);
                                                setState(() {
                                                  provider.iotDateController
                                                          .text =
                                                      "${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
                                                  provider.iotDateApiController
                                                          .text =
                                                      "${dateTime.year.toString().padLeft(4, '0')}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:00";
                                                });
                                              },
                                              controller:
                                                  provider.iotDateController,
                                            ),
                                          ])),
                                  ],
                              ),
                              const SizedBox(height: 20),
                              // Buttons Row
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  XmpButton(
                                    onPressed: () async {
                                      // Validate inputs
                                      List<String> errorMessages = [];
                                      if (provider.iotFacilityId == null ||
                                          provider.iotFacilityId!.isEmpty) {
                                        errorMessages
                                            .add(CommonString.facilityRequired);
                                      }

                                      if (provider.iotWorkCenterId == null ||
                                          provider.iotWorkCenterId!.isEmpty) {
                                        errorMessages.add(
                                            CommonString.workCenterRequired);
                                      }

                                      if (provider.iotShiftId == null ||
                                          provider.iotShiftId!.isEmpty) {
                                        errorMessages
                                            .add(CommonString.shiftIdRequired);
                                      }
                                      if (provider
                                          .iotDateController.text.isEmpty) {
                                        errorMessages.add(CommonString
                                            .leadAcquiredDateRequired);
                                      }

                                      if (errorMessages.isNotEmpty) {
                                        provider.showMessage(MSG_TYPE.ERROR,
                                            errorMessages.join('\n'));
                                        return;
                                      }
                                      // Call IoT API
                                      showProgress(context);
                                      try {
                                        final res = await ApiService().get(
                                            apiEndpoint: Endpoints.init,
                                            tx: TxnID.getIotData,
                                            mandParams: {
                                              ApiKeys.facilityId: provider
                                                  .iotFacilityId
                                                  .toString(),
                                              ApiKeys.workCenterId: provider
                                                  .iotWorkCenterId
                                                  .toString(),
                                              ApiKeys.shiftId: provider
                                                  .iotShiftId
                                                  .toString(),
                                              ApiKeys.thruDate: provider
                                                  .iotDateApiController.text
                                                  .toString()
                                            },
                                            addParams: {});
                                        closeProgress(context);

                                        if (res['iotProductionData'] == null) {
                                          provider.showMessage(MSG_TYPE.ERROR,
                                              "No IoT data found");
                                          return;
                                        }
                                        provider.populateIotData(res);
                                      } on ApiError catch (e) {
                                        provider.createReportingLocalTable
                                            .clear();
                                        closeProgress(context);
                                        provider.showMessage(MSG_TYPE.ERROR,
                                            e.details.toString());
                                      } on Exception catch (e) {
                                        provider.createReportingLocalTable
                                            .clear();
                                        closeProgress(context);
                                        provider.showMessage(
                                            MSG_TYPE.ERROR, e.toString());
                                      }
                                    },
                                    textarea: CommonString.getDetails,
                                    color: mainColor,
                                    fontColor: whiteColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Production Run Name Field
                    provider.createReportingLocalTable.isNotEmpty
                        ? Row(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    30.0, 20.0, 0.0, 12.0),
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
                                padding:
                                    const EdgeInsets.fromLTRB(10, 10, 10, 10),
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
                                                // SL NO
                                                DataColumn(
                                                    label: Flexible(
                                                  flex: 1,
                                                  child: Align(
                                                    alignment: Alignment.center,
                                                    child: Text(
                                                        CommonString.serialNo,
                                                        textAlign:
                                                            TextAlign.center,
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
                                                        textAlign:
                                                            TextAlign.center,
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
                                                    child: Text(
                                                        CommonString.tool,
                                                        textAlign:
                                                            TextAlign.center,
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
                                                        CommonString
                                                            .productIdName,
                                                        textAlign:
                                                            TextAlign.center,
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
                                                        textAlign:
                                                            TextAlign.center,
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
                                                    child: Text(
                                                        CommonString.endTime,
                                                        textAlign:
                                                            TextAlign.center,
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
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Text(
                                                            CommonString
                                                                .accepted,
                                                            textAlign: TextAlign
                                                                .center,
                                                            style: CommonStyle
                                                                .BlackText14w600()),
                                                        Text(CommonString.qty,
                                                            textAlign: TextAlign
                                                                .center,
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
                                                            alignment: Alignment
                                                                .center,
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
                                                                Text(
                                                                    CommonString
                                                                        .qty,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: CommonStyle
                                                                        .BlackText14w600()),
                                                              ],
                                                            )))),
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
                                                      double
                                                          totalProducedAmount =
                                                          provider
                                                              .createReportingLocalTable
                                                              .map((product) {
                                                        if (product.producedWtKg ==
                                                                null ||
                                                            product
                                                                .producedWtKg!
                                                                .isEmpty) {
                                                          return 0.0;
                                                        }
                                                        return double.tryParse(
                                                                product
                                                                    .producedWtKg!
                                                                    .toString()) ??
                                                            0.0;
                                                      }).reduce((a, b) =>
                                                                  a + b);
                                                      try {
                                                        totalProducedWtKg =
                                                            NumberFormat
                                                                .currency(
                                                          locale: "",
                                                          decimalDigits: 4,
                                                        ).format(double.parse(
                                                                totalProducedAmount
                                                                    .toStringAsFixed(
                                                                        4)));
                                                      } catch (e) {
                                                        totalProducedWtKg =
                                                            totalProducedAmount
                                                                .toStringAsFixed(
                                                                    4);
                                                      }
                                                      double
                                                          totalrejectedAmount =
                                                          provider
                                                              .createReportingLocalTable
                                                              .map((product) {
                                                        if (product.rejectedWtKg
                                                            .text.isEmpty) {
                                                          return 0.0;
                                                        }
                                                        return double.tryParse(
                                                                product
                                                                    .rejectedWtKg
                                                                    .text
                                                                    .toString()) ??
                                                            0.0;
                                                      }).reduce((a, b) =>
                                                                  a + b);
                                                      try {
                                                        totalRejectedWtKg =
                                                            NumberFormat
                                                                .currency(
                                                          locale: "",
                                                          decimalDigits: 4,
                                                        ).format(double.parse(
                                                                totalrejectedAmount
                                                                    .toStringAsFixed(
                                                                        4)));
                                                      } catch (e) {
                                                        totalRejectedWtKg =
                                                            totalrejectedAmount
                                                                .toStringAsFixed(
                                                                    4);
                                                      }
                                                    } else {
                                                      try {
                                                        totalProducedWtKg =
                                                            NumberFormat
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
                                                        totalRejectedWtKg =
                                                            NumberFormat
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
                                                        alignment:
                                                            Alignment.center,
                                                        child: Text(
                                                            textAlign: TextAlign
                                                                .center,
                                                            "${index + 1}",
                                                            style: CommonStyle
                                                                .BlackText14w500()),
                                                      )),
                                                    ),
                                                    // Machine Number
                                                    DataCell(
                                                      SizedBox(
                                                          child: Align(
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                            textAlign:
                                                                TextAlign.left,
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

                                                    // Tool Name
                                                    DataCell(
                                                      SizedBox(
                                                        child: Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Tooltip(
                                                            message: provider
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
                                                            decoration:
                                                                BoxDecoration(
                                                              color: Colors.grey
                                                                  .shade800,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          6),
                                                            ),
                                                            textStyle:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontSize: 12,
                                                            ),
                                                            child: Text(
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
                                                                      .join(
                                                                          ", ")
                                                                  : "",
                                                              overflow:
                                                                  TextOverflow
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
                                                          child: Align(
                                                        alignment: Alignment
                                                            .centerLeft,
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
                                                    // Accepeted Qty
                                                    DataCell(
                                                      SizedBox(
                                                          height: 40,
                                                          child: XmpTextField(
                                                              readOnly: true,
                                                              filledColor:
                                                                  readOnlyFieldColor,
                                                              controller: provider
                                                                  .createReportingLocalTable[
                                                                      index]
                                                                  .acceptedQty,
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
                                                                  .BlackText14w500())),
                                                    ),
                                                    // Rejected Qty
                                                    DataCell(
                                                      SizedBox(
                                                          height: 40,
                                                          child: XmpTextField(
                                                              press: () async {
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  XmpButton(
                                      onPressed: () {
                                        checkAndShowDialog(context);
                                      },
                                      textarea: CommonString.save,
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
                  ],
                ),
              ],
            ),
          );
      },
    );
  }

  final _formKey = GlobalKey<FormState>();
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
              title: CommonString.save,
              description: CommonString.saveConfirm,
              onPress: () async {
                Navigator.pop(context);
                showProgress(context);
                // Build productionRun list
                List<Map<String, dynamic>> productionRun = [];
                for (var item in provider.createReportingLocalTable) {
                  List<Map<String, dynamic>> rejectionReasonsList =
                      item.rejectedPopup.rejectedDataTable
                          .map((rej) => {
                                "rejectionReasonDesc":
                                    rej.rejectedReasDesc ?? "",
                                "rejectionQuantity": rej.qty ?? "",
                                "rejectionLocation": rej.rejectLocationId ?? "",
                                "rejectionReasonId": rej.rejectedReasId ?? "",
                              })
                          .toList();

                  productionRun.add({
                    "rejectedQuantity": item.rejectedQty.text,
                    "routingId": item.machineNumberId ?? "",
                    "productId": item.productId ?? "",
                    "acceptedQuantity": item.acceptedQty.text,
                    "endDate": item.endTimeApi.text,
                    "toolList": item.toolList
                        .map((tool) => {
                              "toolId": tool.toolId ?? "",
                              "cavities": "1",
                              "toolName": tool.toolId ?? "",
                            })
                        .toList(),
                    "rejectionReasonsList": rejectionReasonsList,
                    "productName": item.productIdName ?? "",
                    "startDate": item.startTimeApi.text,
                    "operator": item.operatorId ?? "",
                  });
                }

                try {
                  final res = await ApiService().get(
                    apiEndpoint: Endpoints.init,
                    tx: TxnID.createIotData,
                    mandParams: {
                      "shiftId": provider.iotShiftId.toString(),
                      "facilityId": provider.iotFacilityId.toString(),
                      "workCenterId": provider.iotWorkCenterId.toString(),
                      "to": provider.iotDateApiController.text.toString(),
                      "productionRun": productionRun,
                    },
                    addParams: {},
                  );
                  closeProgress(context);

                  if (res['productionRunGroupId'] != null) {
                    String productionGroupId =
                        res['productionRunGroupId'].toString();
                    Navigator.pushNamed(context,
                        "/suja/productionreporting/edit/$productionGroupId");
                  } else {
                    provider.showMessage(
                        MSG_TYPE.ERROR, "Failed to create production run");
                  }
                } on ApiError catch (e) {
                  closeProgress(context);
                  provider.showMessage(MSG_TYPE.ERROR, e.details.toString());
                } on Exception catch (e) {
                  closeProgress(context);
                  provider.showMessage(MSG_TYPE.ERROR, e.toString());
                }
              },
              onCancel: () {
                Navigator.pop(context);
              }));
    }
  }
}
