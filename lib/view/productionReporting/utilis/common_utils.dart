// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suja_flutter/common_config/enum.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_responsive/responsive.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import 'package:suja_flutter/utils/common_function.dart';
import 'package:suja_flutter/utils/common_text_style.dart';
import 'package:suja_flutter/utils/constrants.dart';
import 'package:suja_flutter/view/productionReporting/api_provider/reporting_api_provider.dart';
import 'package:suja_flutter/view/productionReporting/response_model/inbuilt_model.dart';
import 'package:provider/provider.dart';

class CommonUtils {
  static double parseToDouble(String? value) =>
      value != null ? double.parse(value) : 0.0;
}

Future<DateTime> getDateTime(BuildContext context) async {
  // First show date picker
  DateTime? pickedDate = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime.now(),
    builder: (BuildContext context, Widget? child) {
      return Theme(
        data: ThemeData.light().copyWith(
          primaryColor: mainColor,
          colorScheme: const ColorScheme.light(
            primary: mainColor,
            onPrimary: whiteColor,
            onSurface: blackColor,
          ),
          buttonTheme: const ButtonThemeData(
            textTheme: ButtonTextTheme.primary,
          ),
        ),
        child: child!,
      );
    },
  );

  if (pickedDate == null) return DateTime.now();

  // Then show time picker
  TimeOfDay? pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.now(),
    builder: (BuildContext context, Widget? child) {
      return MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      );
    },
  );

  if (pickedTime == null) return pickedDate;

  return DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );
}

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
            final totalRejectedQty = rejectedPopup.rejectedDataTable.fold<int>(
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
                                                          BorderRadius.circular(
                                                              5.0),
                                                      color: greydividerColor),
                                                  height: 40,
                                                  child: Row(
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(left: 20),
                                                        child: Text(
                                                            "${CommonString.rejected} ${CommonString.reason}"
                                                                .toUpperCase(),
                                                            style: CommonStyle
                                                                .MainText16w600()),
                                                      ),
                                                      const Spacer(),
                                                      InkWell(
                                                          onTap: () {
                                                            setState1(() {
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
                                                                Radius.circular(
                                                                    5.0),
                                                              ),
                                                            ),
                                                            child: Padding(
                                                              padding: const EdgeInsets
                                                                      .symmetric(
                                                                  vertical: 1.0,
                                                                  horizontal:
                                                                      16.0),
                                                              child: Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  Expanded(
                                                                    child: Text(
                                                                      provider
                                                                          .msgText!,
                                                                      style:
                                                                          TextStyle(
                                                                        color: provider.msgType ==
                                                                                MSG_TYPE.ERROR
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
                                                                          Icons
                                                                              .close,
                                                                          color: provider.msgType == MSG_TYPE.ERROR
                                                                              ? xmpfailureMessage
                                                                              : xmpSuccessMessage,
                                                                          size:
                                                                              15.0,
                                                                        ),
                                                                        onPressed:
                                                                            () {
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
                                                const SizedBox(height: 5.0),
                                                rejectedPopup.rejectedDataTable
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
                                                          width: MediaQuery.of(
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
                                                                          Radius.circular(
                                                                              8)),
                                                                  boxShadow: <
                                                                      BoxShadow>[
                                                                    BoxShadow(
                                                                      color: Color
                                                                          .fromRGBO(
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
                                                                          verticalInside: BorderSide(
                                                                              color: xmpBorder,
                                                                              width: 0.5)),
                                                                      decoration:
                                                                          const BoxDecoration(
                                                                        border:
                                                                            Border(
                                                                          top: BorderSide(
                                                                              width: 1.0,
                                                                              color: Color.fromRGBO(211, 211, 211, 0.5)),
                                                                          bottom: BorderSide(
                                                                              width: 1.0,
                                                                              color: Color.fromRGBO(211, 211, 211, 0.5)),
                                                                        ),
                                                                      ),
                                                                      headingRowColor: MaterialStateColor.resolveWith((states) => const Color
                                                                              .fromRGBO(
                                                                          248,
                                                                          248,
                                                                          249,
                                                                          1)),
                                                                      columns: const [
                                                                        DataColumn(
                                                                            label:
                                                                                Text("Sl. No")),
                                                                        DataColumn(
                                                                            label:
                                                                                Text("Reason")),
                                                                        DataColumn(
                                                                            label:
                                                                                Text("Qty")),
                                                                      ],
                                                                      rows: List
                                                                          .generate(
                                                                        rejectedPopup
                                                                            .rejectedDataTable
                                                                            .length,
                                                                        (index) {
                                                                          final item =
                                                                              rejectedPopup.rejectedDataTable[index];
                                                                          return DataRow(
                                                                              cells: [
                                                                                DataCell(Text((index + 1).toString())),
                                                                                DataCell(Text(item.rejectedReasDesc ?? "")),
                                                                                DataCell(Text(item.qty.toString())),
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
