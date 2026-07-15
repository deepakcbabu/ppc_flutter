// ignore_for_file: use_build_context_synchronously, unnecessary_null_comparison, prefer_final_fields

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_themes/textstyles.dart';
import 'package:suja_flutter/common_themes/xmp_textfield.dart';
import 'package:suja_flutter/common_widgets/xmp_dropdown.dart';
import 'package:suja_flutter/utils/common_function.dart';
import 'package:suja_flutter/utils/common_text_style.dart';
import 'package:suja_flutter/utils/constrants.dart';
import 'package:suja_flutter/view/transferScreen/screens/transfer_table.dart';
import '/common_config/enum.dart';
import '/common_themes/app_colors.dart';

import '/view/transferScreen/api_provider/transfer_api_provider.dart';
import 'package:provider/provider.dart';

import '../../../common_constants/txn_ids.dart';

import '../../../common_responsive/responsive.dart';
import '../../../common_themes/XmpButton.dart';

class TransferSearch extends StatefulWidget {
  const TransferSearch({super.key});

  @override
  State<TransferSearch> createState() => _TransferSearchState();
}

class _TransferSearchState extends State<TransferSearch> {
  @override
  void initState() {
    super.initState();
    Timer.run(() {
      context.read<TransferScreenProvider>().getFromFacilityDropDown(context);
      context.read<TransferScreenProvider>().getToFacilityDropDown(context);
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransferScreenProvider>(builder: (context, provider, _) {
      return Scaffold(
          body: Column(
            children: [
              provider.showMsgInMain
                  ? Padding(
                      padding: const EdgeInsets.only(
                          top: 10.0, left: 10.0, right: 10.0, bottom: 10.0),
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
              Consumer<TransferScreenProvider>(builder: (context, provider, _) {
                return Padding(
                  padding: const EdgeInsets.only(
                    left: 30,
                    right: 30,
                  ),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0)),
                    child: Padding(
                      padding: const EdgeInsets.only(
                          right: 20.0, left: 20.0, top: 20.0, bottom: 10.0),
                      child: Column(
                        children: [
                          GridView(
                            shrinkWrap: true,
                            scrollDirection: Axis.vertical,
                            padding: const EdgeInsets.only(bottom: 20),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        XmpResponsive.isDesktop(context) ||
                                                XmpResponsive.isTablet(context)
                                            ? 4
                                            : 1,
                                    crossAxisSpacing: 0.0,
                                    mainAxisExtent: 60.0,
                                    mainAxisSpacing: 0.0),
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                          text: CommonString.fromFacility,
                                          style: headerTextSyle(),
                                          children: [
                                            TextSpan(
                                                text: "*",
                                                style: TextStyle(
                                                    color: xmpfailureMessage))
                                          ]),
                                    ),
                                    const SizedBox(height: 5),
                                    XmpDropDown(
                                      items: [
                                        ...List.generate(
                                            provider.fromFacilityList.length,
                                            (index) {
                                          return provider
                                              .fromFacilityList[index]
                                              .facilityName
                                              .toString();
                                        })
                                      ],
                                      onChange: (value) {
                                        provider.finalFromFacility = value!;
                                        setState(() {
                                          for (int i = 0;
                                              i <
                                                  provider
                                                      .fromFacilityList.length;
                                              i++) {
                                            if (value ==
                                                provider.fromFacilityList[i]
                                                    .facilityName) {
                                              provider.sendFacilityValue =
                                                  provider.fromFacilityList[i]
                                                      .facilityId
                                                      .toString();
                                            }
                                          }
                                          provider
                                              .getFromLocationDropDown(context);
                                        });
                                      },
                                      selectedItem: provider.finalFromFacility,
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                          text: CommonString.fromLocation,
                                          style: headerTextSyle(),
                                          children: [
                                            TextSpan(
                                                text: "*",
                                                style: TextStyle(
                                                    color: xmpfailureMessage))
                                          ]),
                                    ),
                                    const SizedBox(height: 5),
                                    XmpDropDown(
                                        items: provider.fromLocationDropdown,
                                        // dropdownBuilder: (context, selectedItem) {
                                        //   return provider
                                        //       .getDropDownBuilder(selectedItem);
                                        // },
                                        selectedItem:
                                            provider.finalFromLocation,
                                        onChange: (value) {
                                          provider.finalFromLocation = value;
                                        })
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: const TextSpan(
                                        text: CommonString.productNameId,
                                        style: mmrHeadingFonts,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    XmpTextField(
                                      readOnly: true,
                                      style: const TextStyle(fontSize: 13),
                                      controller:
                                          provider.productionIdMainController,
                                      suffixicon: provider
                                              .productionIdMainController
                                              .text
                                              .isEmpty
                                          ? IconButton(
                                              onPressed: () {
                                                setState(
                                                  () async {
                                                    await provider
                                                        .getProductNamepopupDropdown(
                                                            context);
                                                  },
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.pages,
                                                size: 20,
                                              ))
                                          : IconButton(
                                              onPressed: () {
                                                setState(() {
                                                  provider.productionIdMainController =
                                                      TextEditingController();
                                                });
                                              },
                                              icon: const Icon(
                                                Icons.cancel_sharp,
                                                size: 20,
                                              )),
                                    ),
                                    // onTap: () async {
                                    //   await provider
                                    //       .getProductNamepopupDropdown(context);
                                    // }
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Consumer<TransferScreenProvider>(
                              builder: (context, provider, _) {
                            return Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  // width: 80,
                                  width: XmpResponsive.isDesktop(context)
                                      ? 100.0
                                      : 100.0,
                                  height: XmpResponsive.isDesktop(context)
                                      ? 30.0
                                      : 36.0,
                                  child: XmpButton(
                                    color: mainColor,
                                    fontColor: whiteColor,
                                    onPressed: () {
                                      if (provider
                                          .fromLocationDropdown.isNotEmpty) {
                                        if (provider.sendFacilityValue != null &&
                                            provider.finalFromLocation !=
                                                null &&
                                            provider.finalFromLocation!
                                                .isNotEmpty) {
                                          provider.productionIdMainController
                                                  .text.isNotEmpty
                                              ? provider.productId = provider
                                                  .productionIdMainController
                                                  .text
                                                  .split(" -  ")[1]
                                                  .toString()
                                              : provider.productId = "";
                                          provider.getDetails(
                                            context,
                                            provider.sendFacilityValue,
                                            provider.finalFromLocation,
                                            provider.productId,
                                          );
                                        } else {
                                          provider.showMessage(MSG_TYPE.ERROR,
                                              CommonString.pleaseSelectMandatoryFields);
                                        }
                                      } else {
                                        if (provider.sendFacilityValue !=
                                            null) {
                                          provider.getDetails(
                                              context,
                                              provider.sendFacilityValue,
                                              // provider.finalFromFacility
                                              '',
                                              provider.productId);
                                        } else {
                                          provider.showMessage(MSG_TYPE.ERROR,
                                              CommonString.pleaseSelectMandatoryFields);
                                        }
                                      }
                                    },
                                    textarea: CommonString.getDetails,
                                  ),
                                )
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              // const SizedBox(
              //   height: 5,
              // ),
              Consumer<TransferScreenProvider>(builder: (context, provider, _) {
                return provider.transferProductList.isNotEmpty
                    ? const Expanded(child: TransferSearchScreenTable())
                    : const Expanded(
                        child: Center(child: Text(CommonString.noResultFound)));
              }),

              Consumer<TransferScreenProvider>(builder: (context, provider, _) {
                return Padding(
                  padding: const EdgeInsets.only(left: 30, right: 30, top: 0),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0)),
                    child: Padding(
                      padding: const EdgeInsets.only(
                          right: 20.0, left: 20.0, top: 20.0, bottom: 10.0),
                      child: Column(
                        children: [
                          GridView(
                            shrinkWrap: true,
                            scrollDirection: Axis.vertical,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        XmpResponsive.isDesktop(context) ||
                                                XmpResponsive.isTablet(context)
                                            ? 4
                                            : 1,
                                    crossAxisSpacing: 10.0,
                                    mainAxisExtent: 60.0,
                                    mainAxisSpacing: 0.0),
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                          text: CommonString.toFacility,
                                          style: mmrHeadingFonts,
                                          children: [
                                            TextSpan(
                                                text: "*",
                                                style: TextStyle(
                                                    color: xmpfailureMessage))
                                          ]),
                                    ),
                                    const SizedBox(height: 5),
                                    XmpDropDown(
                                      items: [
                                        ...List.generate(
                                            provider.toFacilityList.length,
                                            (index) {
                                          return provider.toFacilityList[index]
                                              .facilityName
                                              .toString();
                                        })
                                      ],
                                      onChange: (value) {
                                        provider.finalToFacility = value;
                                        setState(() {
                                          for (int i = 0;
                                              i <
                                                  provider
                                                      .toFacilityList.length;
                                              i++) {
                                            if (value ==
                                                provider.toFacilityList[i]
                                                    .facilityName) {
                                              provider.sendToFacilityValue =
                                                  provider.toFacilityList[i]
                                                      .facilityId
                                                      .toString();
                                            }
                                          }
                                          provider
                                              .getToLocationDropDown(context);
                                        });
                                      },
                                      selectedItem: provider.finalToFacility,
                                    )
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                                  text: CommonString.toLocation,
                                                  style: mmrHeadingFonts,
                                                  children: [
                                                    TextSpan(
                                                        text: "*",
                                                        style: TextStyle(
                                                            color:
                                                                xmpfailureMessage))
                                                  ]),
                                            ),
                                            const SizedBox(height: 5),
                                            XmpDropDown(
                                              items:
                                                  provider.toLocationDropdown,
                                              onChange: (value) {
                                                provider.finalToLocation =
                                                    value;
                                              },
                                              selectedItem:
                                                  provider.finalToLocation,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                children: [
                                  Column(
                                    children: [
                                      Padding(
                                        padding:
                                            const EdgeInsets.only(top: 20.0),
                                        child: Column(
                                          children: [
                                            Row(
                                              children: [
                                                SizedBox(
                                                    width:
                                                        XmpResponsive.isDesktop(
                                                                context)
                                                            ? 90.0
                                                            : 80.0,
                                                    height:
                                                        XmpResponsive.isDesktop(
                                                                context)
                                                            ? 35.0
                                                            : 36.0,
                                                    child: XmpButton(
                                                      fontsize: 14,
                                                      color: mainColor,
                                                      fontColor: whiteColor,
                                                      onPressed: () {
                                                        if (provider
                                                                .finalToFacility !=
                                                            null) {
                                                          // already selected to facility category
                                                          if (provider
                                                              .toLocationDropdown
                                                              .isEmpty) {
                                                            // empty
                                                            provider
                                                                .transferSubmit(
                                                                    context);
                                                          } else {
                                                            // not empty
                                                            if (provider
                                                                    .finalToLocation !=
                                                                null) {
                                                              // selected to location
                                                              provider
                                                                  .transferSubmit(
                                                                      context);
                                                            } else {
                                                              provider.showMessage(
                                                                  MSG_TYPE
                                                                      .ERROR,
                                                                  CommonString.pleaseSelectMandatoryFields);
                                                            }
                                                          }
                                                        } else {
                                                          provider.showMessage(
                                                              MSG_TYPE.ERROR,
                                                              CommonString.pleaseSelectMandatoryFields);
                                                        }
                                                        //   print(
                                                        //       "provider facility = ${provider.finalToFacility}");
                                                        //   print(
                                                        //       "provider to location = ${provider.finalToLocation}");
                                                        //   if (provider.finalToFacility != null &&
                                                        //       provider.finalToLocation !=
                                                        //           null &&
                                                        //       provider
                                                        //           .transferProductList
                                                        //           .isNotEmpty) {
                                                        //     provider.transferSubmit(
                                                        //         context);
                                                        //   } else {
                                                        //     provider.showMessage(
                                                        //         MSG_TYPE.ERROR,
                                                        //         "Please Select the Manadatory Fields.");
                                                        //   }
                                                      },
                                                      textarea: CommonString.submit,
                                                    )),
                                              ],
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              })
            ],
          ),
          bottomNavigationBar: Container(
            height: 50,
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Container(
                color: Colors.white,
                child: Consumer<TransferScreenProvider>(
                    builder: (context, provider, _) {
                  return Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                              "Showing ${(provider.viewIndex + 1)} - ${provider.viewSize} of ${provider.totalListSize}",
                              style: CommonStyle.BlackText10w400()),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Container(
                            height: 35,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(
                                Radius.circular(8.0),
                              ),
                              border: Border.all(
                                color: dividerColor,
                              ),
                            ),
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(CommonString.rowsPerPage,
                                      style: CommonStyle.BlackText10w400()),
                                  const SizedBox(
                                    width: 16.0,
                                  ),
                                  DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                        focusColor: primaryColor,
                                        items:
                                            TxnID.pageList.map((String value) {
                                          return DropdownMenuItem<String>(
                                            value: value,
                                            child: Text(value,
                                                style: CommonStyle
                                                    .BlackText10w400()),
                                          );
                                        }).toList(),
                                        hint: Text(provider.viewSize.toString(),
                                            style:
                                                CommonStyle.BlackText10w400()),
                                        elevation: 0,
                                        onChanged: ((value) {
                                          provider.setViewSize(value!, context);
                                        })),
                                  ),
                                  const SizedBox(
                                    width: 16.0,
                                  ),
                                  InkWell(
                                    onTap: () {
                                      provider.navigateToFirstPage(context);
                                    },
                                    customBorder: const CircleBorder(),
                                    child: const Icon(
                                      Icons.first_page,
                                      color: Colors.black,
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      provider.navigateToPreviousPage(context);
                                    },
                                    customBorder: const CircleBorder(),
                                    child: const Icon(
                                      Icons.keyboard_arrow_left,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 16.0,
                                  ),
                                  InkWell(
                                      onTap: () {
                                        provider.navigateToNextPage(context);
                                      },
                                      customBorder: const CircleBorder(),
                                      // splashColor: blackColor,
                                      child: const Icon(
                                        Icons.keyboard_arrow_right,
                                        color: Colors.black,
                                      )),
                                  InkWell(
                                    onTap: () {
                                      provider.navigateToLastPage(context);
                                    },
                                    customBorder: const CircleBorder(),
                                    child: const Icon(
                                      Icons.last_page,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ));
    });
  }
}
