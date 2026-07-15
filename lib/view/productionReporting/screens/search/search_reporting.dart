// ignore_for_file: unused_local_variable, prefer_final_fields, unnecessary_null_comparison
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '/common_config/enum.dart';
import '/common_constants/constants.dart';
import '/common_model/ApiError.dart';
import '/common_network/service.dart';
import '/utils/shared_prefs.dart';
import '/view/loginScreen/screens/login_page.dart';
import '/view/productionReporting/response_model/search_production_reporting_model.dart';
import '/common_constants/commonstring.dart';
import '/common_themes/XmpButton.dart';
import '/common_widgets/xmp_dropdown.dart';
import '/utils/common_function.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/productionReporting/api_provider/reporting_api_provider.dart';
import 'package:provider/provider.dart';
import '../../../../common_responsive/responsive.dart';
import '../../../../common_themes/app_colors.dart';
import '../../../../common_themes/textstyles.dart';
import '../../../../common_themes/xmp_textfield.dart';

class ProductionReportingSearch extends StatefulWidget {
  const ProductionReportingSearch({super.key});

  @override
  State<ProductionReportingSearch> createState() =>
      _ProductionReportingSearchState();
}

class _ProductionReportingSearchState extends State<ProductionReportingSearch> {
  late ScrollController _scrollController;
  bool _isAtTop = true;
  final List<Map<String, String>> _data = [];
  bool _isLoading = false;
  bool _hasMore = true;
  final int _rowsPerPage = 20;
  int _viewIndex = 0; // Initialize viewIndex for pagination
  final int _increment = 1; // Increment value for viewIndex

  @override
  void initState() {
    super.initState();
    _initialize();
    _scrollController = ScrollController();
    _scrollController.addListener(_scrollListener);
  }

  // Initialize data and load initial data
  void _initialize() async {
    final provider = context.read<ProductionReportingProvider>();
    await sharedPrefsData();
    Timer.run(() {
      provider.facilityDropdownApi(context, true, false);
      provider.shiftDropdownApi(context, true);
      provider.allClearField();
      provider.pending = true;
      if (completeReporting == true) {
        provider.submitted = true;
      }
    });
  }

  // SharedPerefences
  sharedPrefsData() async {
    completeReporting = SharedPrefs.getmenuPRCOMPLETE;
    cancelReporting = SharedPrefs.getmenuPRCANCEL;
    submitReporting = SharedPrefs.getmenuPRSUBMIT;
    createReporting = SharedPrefs.getmenuPRCREATE;
  }

  // Scroll listener for pagination
  void _scrollListener() {
    if (_scrollController.offset >=
        _scrollController.position.maxScrollExtent) {
      // Reached the bottom of the list
      _isAtTop = false;
      if (_hasMore) {
        loadMoreData(false);
      }
    } else if (_scrollController.offset <=
        _scrollController.position.minScrollExtent) {
      // Reached the top of the list
      _isAtTop = true;
    }
  }

  // Load more data with pagination and search functionality
  Future<void> loadMoreData(bool search) async {
    if (search == false) {
      if (_isLoading || !_hasMore) return; // Prevent multiple requests
      setState(() {
        _isLoading = true;
      });
    } else {
      // Reset for a new search
      setState(() {
        _viewIndex = 0;
        _data.clear();
        _isLoading = true;
        _hasMore = true;
      });
    }

    final provider = context.read<ProductionReportingProvider>();
    List<ProductionReportingList> searchProductionReportingList = [];
    try {
      final res = await ApiService().get(
        apiEndpoint: Endpoints.init,
        tx: TxnID.searchProductionReportingAPI,
        mandParams: {
          ApiKeys.workCenterId: provider.searchWorkCenterId.toString(),
          ApiKeys.facilityId: provider.searchFacilityId.toString(),
          ApiKeys.shiftId: provider.searchShiftId.toString(),
          ApiKeys.thruDate: provider.searchapiToDateController.text.toString(),
          ApiKeys.fromDate:
              provider.searchapiFromDateController.text.toString(),
          ApiKeys.statusId: "",
          ApiKeys.all: provider.all.toString(),
          ApiKeys.pending: provider.pending.toString(),
          ApiKeys.cancelled: provider.cancelled.toString(),
          ApiKeys.submitted: provider.submitted.toString(),
          ApiKeys.completed: provider.completed.toString(),
          ApiKeys.viewIndex:
              _viewIndex.toString(), // Send the current viewIndex
        },
        addParams: {},
      );
      final searchApiProductionResponseData =
          SearchApiProductionResponseData.fromJson(res);
      if (searchApiProductionResponseData != null) {
        if (searchApiProductionResponseData
            .productionReportingList!.isNotEmpty) {
          searchProductionReportingList
              .addAll(searchApiProductionResponseData.productionReportingList!);
          _viewIndex += _increment; // Increment viewIndex for the next call
          // Prepare new data for display
          List<Map<String, String>> newData =
              _prepareData(searchProductionReportingList);
          setState(() {
            _data.addAll(newData);
            _isLoading = false;
            _hasMore = newData.length ==
                _rowsPerPage; // If less than requested, no more data
          });
        } else {
          setState(() {
            _hasMore = false;
            _isLoading = false;
          });
        }
      }
    } on ApiError catch (e) {
      provider.showMessage(MSG_TYPE.ERROR, e.details.toString());
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Prepare data for display
  List<Map<String, String>> _prepareData(List<ProductionReportingList> list) {
    List<Map<String, String>> preparedData = [];
    int initialSerialNo = _data.length + 1; // Adjust starting serial number
    for (var i = 0; i < list.length; i++) {
      var item = list[i];
      preparedData.add({
        'serialNo': (initialSerialNo + i).toString(),
        'facilityId': item.facilityId.toString(),
        'groupProdRunId': item.productionRunGroupId.toString(),
        'date':
            "${item.date!.toString().substring(8, 10)}-${item.date.toString().substring(5, 7)}-${item.date!.toString().substring(0, 4)}",
        'workCenter': item.workCenterName.toString(),
        'facility': item.facilityName.toString(),
        'shift': item.shiftDesc.toString(),
        'status': item.statusDesc.toString(),
      });
    }
    return preparedData;
  }

  // Dispose ScrollController
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  // Scroll to the top or bottom of the list
  void scrollToPosition() {
    _scrollController.animateTo(
      _isAtTop ? _scrollController.position.maxScrollExtent : 0.0,
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
    setState(() {
      _isAtTop = !_isAtTop;
    });
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Consumer<ProductionReportingProvider>(
        builder: (context, provider, _) {
      return Scaffold(
        backgroundColor: homepagecolor,
        body: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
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
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      CommonString.searchProdocutionReporting,
                      style: CommonStyle.BlackText16w600(),
                    ),
                    Row(
                      children: [
                        if (createReporting == true)
                          Padding(
                            padding: const EdgeInsets.only(right: 10.0),
                            child: XmpButton(
                              onPressed: () {
                                Navigator.pushNamed(
                                    context, '/suja/productionreporting/getdatafromiot');
                              },
                              textarea: CommonString.getDataFromIot,
                              color: mainColor,
                              fontColor: whiteColor,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(right: 10.0),
                          child: XmpButton(
                            onPressed: () {
                              setState(() {
                                SharedPrefs.setProductionRunId("");
                                productionGroupRunid = "";
                                SharedPrefs.setFacilityId("");
                                facilityId = "";
                              });
                              Navigator.pushNamed(
                                  context, 'suja/productionreporting/create');
                            },
                            textarea: CommonString.createProductionReporting,
                            color: mainColor,
                            fontColor: whiteColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Column(
                  children: [
                    Center(
                        child: Padding(
                      padding: const EdgeInsets.fromLTRB(10.0, 22.0, 10.0, 5.0),
                      child: GridView(
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: XmpResponsive.isDesktop(context)
                                ? 4
                                : XmpResponsive.isTablet(context)
                                    ? 3
                                    : 1,
                            crossAxisSpacing: 0,
                            mainAxisExtent: 70,
                            mainAxisSpacing: 0),
                        children: [
                          //Facility Field
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0),
                            child: XmpDropDown(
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
                                      provider.searchWorkCenterDesc =
                                          CommonString.select;
                                      provider.searchWorkCenterId = "";

                                      provider.workCenterList = [];
                                      for (int i = 0;
                                          i < provider.facilityList.length;
                                          i++) {
                                        if (val ==
                                            provider
                                                .facilityList[i].facilityName) {
                                          setState(() {
                                            provider.searchFacilityDesc =
                                                provider.facilityList[i]
                                                    .facilityName;
                                            provider.searchFacilityId = provider
                                                .facilityList[i].facilityId;
                                            provider.workcenterDropdownApi(
                                                context,
                                                provider.searchFacilityId
                                                    .toString(),
                                                true,
                                                false);
                                          });
                                        }
                                      }
                                    } else if (val == CommonString.select) {
                                      setState(() {
                                        provider.searchFacilityDesc =
                                            CommonString.select;
                                        provider.searchFacilityId = "";
                                        provider.searchWorkCenterDesc =
                                            CommonString.select;
                                        provider.searchWorkCenterId = "";

                                        provider.workCenterList = [];
                                      });
                                    }
                                  }
                                },
                                selectedItem: provider.searchFacilityDesc,
                                labeltext: CommonString.facility),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0),
                            child: XmpDropDown(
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
                                      for (int i = 0;
                                          i < provider.workCenterList.length;
                                          i++) {
                                        if (val ==
                                            provider.workCenterList[i]
                                                .workCenterDescription) {
                                          setState(() {
                                            provider.searchWorkCenterDesc =
                                                provider.workCenterList[i]
                                                    .workCenterDescription;
                                            provider.searchWorkCenterId =
                                                provider.workCenterList[i]
                                                    .workCenterId;
                                          });
                                        }
                                      }
                                    } else if (val == CommonString.select) {
                                      setState(() {
                                        provider.searchWorkCenterDesc =
                                            CommonString.select;
                                        provider.searchWorkCenterId = "";
                                      });
                                    }
                                  }
                                },
                                selectedItem: provider.searchWorkCenterDesc,
                                labeltext: CommonString.workCenter),
                          ),
                          // Shift Field
                          Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  10.0, 0.0, 10.0, 0.0),
                              child: XmpDropDown(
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
                                              provider.searchShiftDesc =
                                                  provider
                                                      .shiftList[i].description;
                                              provider.searchShiftId =
                                                  provider.shiftList[i].shiftId;
                                            });
                                          }
                                        }
                                      } else if (val == CommonString.select) {
                                        setState(() {
                                          provider.searchShiftDesc =
                                              CommonString.select;
                                          provider.searchShiftId = "";
                                        });
                                      }
                                    }
                                  },
                                  selectedItem: provider.searchShiftDesc,
                                  labeltext: CommonString.shift)),
                          // From Date
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                        text: CommonString.fromDate,
                                        style: CommonStyle.MainText14w400(),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                XmpTextField(
                                    readOnly: true,
                                    suffixicon: provider
                                            .searchFromDateController
                                            .text
                                            .isEmpty
                                        ? const Icon(
                                            Icons.calendar_month,
                                            color: mainColor,
                                          )
                                        : IconButton(
                                            onPressed: () {
                                              setState(() {
                                                provider.searchFromDateController =
                                                    TextEditingController();
                                                provider.searchapiFromDateController =
                                                    TextEditingController();
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.close,
                                              color: mainColor,
                                            )),
                                    press: () async {
                                      DateTime date =
                                          await getPastDate(context);
                                      setState(() {
                                        provider.searchFromDateController.text =
                                            "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
                                        provider.searchapiFromDateController
                                                .text =
                                            "${date.year.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day} 00:00:00";
                                      });
                                    },
                                    style: const TextStyle(fontSize: 13),
                                    controller:
                                        provider.searchFromDateController),
                              ],
                            ),
                          ),
                          // To Date
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(10.0, 0.0, 10.0, 0.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    RichText(
                                      text: TextSpan(
                                          text: CommonString.toDate,
                                          style: CommonStyle.MainText14w400()),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                XmpTextField(
                                    readOnly: true,
                                    suffixicon: provider
                                            .searchToDateController.text.isEmpty
                                        ? const Icon(
                                            Icons.calendar_month,
                                            color: mainColor,
                                          )
                                        : IconButton(
                                            onPressed: () {
                                              setState(() {
                                                provider.searchToDateController =
                                                    TextEditingController();
                                                provider.searchapiToDateController =
                                                    TextEditingController();
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.close,
                                              color: mainColor,
                                            )),
                                    press: () async {
                                      DateTime date =
                                          await getPastDate(context);
                                      setState(() {
                                        provider.searchToDateController.text =
                                            "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";

                                        provider.searchapiToDateController
                                                .text =
                                            "${date.year.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day} 00:00:00";
                                      });
                                    },
                                    style: const TextStyle(fontSize: 13),
                                    controller:
                                        provider.searchToDateController),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )),
                    const SizedBox(height: 10.0),
                    // Status
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            RichText(
                                text: const TextSpan(
                              text: CommonString.status,
                              style: mmrHeadingFonts,
                            )),
                            const SizedBox(width: 5),
                            Row(
                              children: [
                                Checkbox(
                                    activeColor: mainColor,
                                    value: provider.all,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        provider.all = value;
                                        provider.pending = value;
                                        provider.cancelled = value;
                                        provider.completed = value;
                                        provider.submitted = value;
                                      });
                                    }),
                                const Text(CommonString.all),
                              ],
                            ),
                          ],
                        ),
                        size.width < 768
                            ? const SizedBox(width: 5)
                            : const SizedBox(width: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                    activeColor: mainColor,
                                    value: provider.pending,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        provider.pending = value;
                                        if (provider.pending == false) {
                                          provider.all = false;
                                        }
                                      });
                                    }),
                                const Text(CommonString.pending),
                              ],
                            ),
                            size.width < 768
                                ? const SizedBox(width: 5)
                                : const SizedBox(width: 10),
                            Row(
                              children: [
                                Checkbox(
                                    activeColor: mainColor,
                                    value: provider.cancelled,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        provider.cancelled = value;
                                        if (provider.cancelled == false) {
                                          provider.all = false;
                                        }
                                      });
                                    }),
                                const Text(CommonString.cancelled),
                              ],
                            ),
                          ],
                        ),
                        size.width < 768
                            ? const SizedBox(width: 5)
                            : const SizedBox(width: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                    activeColor: mainColor,
                                    value: provider.submitted,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        provider.submitted = value;
                                        if (provider.submitted == false) {
                                          provider.all = false;
                                        }
                                      });
                                    }),
                                const Text(CommonString.submitted),
                              ],
                            ),
                          ],
                        ),
                        size.width < 768
                            ? const SizedBox(width: 5)
                            : const SizedBox(width: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Checkbox(
                                    activeColor: mainColor,
                                    value: provider.completed,
                                    onChanged: (bool? value) {
                                      setState(() {
                                        provider.completed = value;
                                        if (provider.completed == false) {
                                          provider.all = false;
                                        }
                                      });
                                    }),
                                const Text(CommonString.completed),
                              ],
                            ),
                            size.width < 768
                                ? const SizedBox(width: 5)
                                : const SizedBox(width: 10),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Search Button Field
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        XmpButton(
                            onPressed: () {
                              if (provider.searchFromDateController.text !=
                                      "" &&
                                  provider.searchToDateController.text != "" &&
                                  provider.searchFromDateController.text
                                      .isNotEmpty &&
                                  provider
                                      .searchToDateController.text.isNotEmpty) {
                                validateDateRange(
                                    context,
                                    provider.searchFromDateController,
                                    provider.searchToDateController);
                              } else {
                                loadMoreData(true);
                              }
                            },
                            textarea: CommonString.search,
                            color: mainColor,
                            fontColor: whiteColor),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
              _data.isNotEmpty
                  ? Column(
                      children: [
                        Padding(
                            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                            child: Card(
                                elevation: 2,
                                child: LayoutBuilder(
                                    builder: (context, constraints) =>
                                        SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                            minWidth: constraints.maxWidth),
                                        child: DataTable(
                                            dataTextStyle:
                                                const TextStyle(),
                                            border: TableBorder(
                                                verticalInside: BorderSide(
                                                    color: xmpBorder,
                                                    width: 0.5)),
                                            headingRowHeight: 35,
                                            sortColumnIndex: 1,
                                            columnSpacing: 32.0,
                                            dataRowHeight: 35,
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
                                                    .resolveWith(
                                                        (states) =>
                                                            xmpTableHeader),
                                            columns: <DataColumn>[
                                              DataColumn(
                                                  label: Text(
                                                      CommonString.serialNo,
                                                      style: CommonStyle
                                                          .BlackText14w600())),
                                              DataColumn(
                                                  label: Text(
                                                      CommonString
                                                          .groupProdRunId,
                                                      style: CommonStyle
                                                          .BlackText14w600())),
                                              DataColumn(
                                                label: Text(
                                                    CommonString.date,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                    CommonString.facility,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                    CommonString.workCenter,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                    CommonString.shift,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                              DataColumn(
                                                label: Text(
                                                    CommonString.status,
                                                    style: CommonStyle
                                                        .BlackText14w600()),
                                              ),
                                            ],
                                            rows: List<DataRow>.generate(
                                              _data.length,
                                              (index) => DataRow(
                                                cells: [
                                                  DataCell(
                                                    SizedBox(
                                                        child: Text(
                                                            textAlign: TextAlign
                                                                .center,
                                                            _data[index]
                                                                ['serialNo']!,
                                                            style: CommonStyle
                                                                .BlackText14w500())),
                                                  ),
                                                  DataCell(
                                                    InkWell(
                                                      onTap: () {
                                                        setState(() {
                                                          SharedPrefs
                                                              .setProductionRunId(_data[
                                                                          index]
                                                                      [
                                                                      'groupProdRunId']
                                                                  .toString());
                                                          productionGroupRunid =
                                                              _data[index][
                                                                  'groupProdRunId'];
                                                          SharedPrefs
                                                              .setFacilityId(_data[
                                                                          index]
                                                                      [
                                                                      'facilityId']
                                                                  .toString());
                                                          facilityId = _data[
                                                                      index]
                                                                  ['facilityId']
                                                              .toString();
                                                        });
                                                        Navigator.pushNamed(
                                                            context,
                                                            "/suja/productionreporting/edit/${_data[index]['groupProdRunId']}");
                                                      },
                                                      child: SizedBox(
                                                          child: Text(
                                                              textAlign:
                                                                  TextAlign
                                                                      .left,
                                                              _data[index][
                                                                  'groupProdRunId']!,
                                                              style: CommonStyle
                                                                  .MainText14w500Underline())),
                                                    ),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                        child: Text(
                                                            textAlign: TextAlign
                                                                .center,
                                                            _data[index]
                                                                ['date']!,
                                                            style: CommonStyle
                                                                .BlackText14w500())),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                        width: 180,
                                                        child: Text(
                                                            textAlign:
                                                                TextAlign.left,
                                                            _data[index]
                                                                ['facility']!,
                                                            style: CommonStyle
                                                                .BlackText14w500())),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                        width: 180,
                                                        child: Text(
                                                            textAlign:
                                                                TextAlign.left,
                                                            _data[index]
                                                                ['workCenter']!,
                                                            style: CommonStyle
                                                                .BlackText14w500())),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                        width: 120,
                                                        child: Text(
                                                            textAlign:
                                                                TextAlign.left,
                                                            _data[index]
                                                                ['shift']!,
                                                            style: CommonStyle
                                                                .BlackText14w500())),
                                                  ),
                                                  DataCell(
                                                    SizedBox(
                                                        width: 100,
                                                        child: Text(
                                                            textAlign: TextAlign
                                                                .center,
                                                            _data[index]
                                                                ['status']!,
                                                            style: _data[index][
                                                                        'status'] !=
                                                                    ""
                                                                ? _data[index][
                                                                            'status'] ==
                                                                        "Completed"
                                                                    ? CommonStyle
                                                                        .GreenText14w500()
                                                                    : _data[index]['status'] ==
                                                                            "Pending"
                                                                        ? CommonStyle
                                                                            .darkYellow14W500()
                                                                        : _data[index]['status'] ==
                                                                                "Submitted"
                                                                            ? CommonStyle.brownText15w500()
                                                                            : CommonStyle.RedText14w500()
                                                                : null)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ),
                                      ),
                                    ),
                                  ),
                                )),
                      ],
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 60.0),
                        nodataFounddata(),
                      ],
                    ),
              // Conditional loading indicator at the bottom
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(
                    child: CircularProgressIndicator(
                        color: mainColor, strokeWidth: 2.5),
                  ),
                ),
            ],
          ),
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

  // Validation for from and to date
  validateDateRange(
      BuildContext context,
      TextEditingController fromDateController,
      TextEditingController toDateController) async {
    ProductionReportingProvider provider =
        context.read<ProductionReportingProvider>();
    // Define the date format used in the TextEditingControllers
    final DateFormat dateFormat =
        DateFormat('dd/MM/yyyy'); // Adjust format as needed
    DateTime? fromDate;
    DateTime? toDate;
    // Parsing the dates from the TextEditingControllers
    fromDate = dateFormat.parseStrict(fromDateController.text);
    toDate = dateFormat.parseStrict(toDateController.text);
    // Validate if the "from" date is not greater than the "to" date
    if (fromDate.isAfter(toDate)) {
      provider.showMessage(
          MSG_TYPE.ERROR, CommonString.dateValidationFromDateandToDate);
      return;
    } else {
      setState(() {
        loadMoreData(true);
      });
      return;
    }
  }
}
