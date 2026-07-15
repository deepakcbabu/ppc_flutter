// ignore_for_file: prefer_final_fields

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:suja_flutter/common_config/enum.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_responsive/responsive.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import 'package:suja_flutter/utils/common_text_style.dart';
import 'package:suja_flutter/utils/constrants.dart';
import 'package:suja_flutter/view/transferScreen/api_provider/transfer_api_provider.dart';
import 'package:provider/provider.dart';

class TransferSearchScreenTable extends StatefulWidget {
  const TransferSearchScreenTable({super.key});

  @override
  State<TransferSearchScreenTable> createState() =>
      _TransferSearchScreenTableState();
}

class _TransferSearchScreenTableState extends State<TransferSearchScreenTable> {
  int _currentSortColumn = 1;
  bool _sortAsc = true;

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Consumer<TransferScreenProvider>(builder: (context, provider, _) {
      return Padding(
        padding: const EdgeInsets.only(left: 27, right: 27),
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
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.2),
                          blurRadius: 3.0,
                          offset: Offset(0.0, 0.75),
                        ),
                      ],
                      color: Colors.white,
                    ),
                    child: Theme(
                      data: ThemeData(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                        focusColor: Colors.transparent,
                      ),
                      child: DataTable(
                        border: TableBorder(
                            verticalInside:
                                BorderSide(color: xmpBorder, width: 0.5)),
                        horizontalMargin: 0,
                        headingRowHeight: 40,
                        sortColumnIndex: _currentSortColumn,
                        columnSpacing: 20.0,
                        dataRowHeight: 35,
                        sortAscending: _sortAsc,
                        decoration: const BoxDecoration(
                          border: Border(
                            right: BorderSide(
                                width: 1.0,
                                color: Color.fromRGBO(211, 211, 211, 0.5)),
                            top: BorderSide(
                                width: 1.0,
                                color: Color.fromRGBO(211, 211, 211, 0.5)),
                            bottom: BorderSide(
                                width: 1.0,
                                color: Color.fromRGBO(211, 211, 211, 0.5)),
                          ),
                        ),
                        headingRowColor: MaterialStateColor.resolveWith(
                            (states) => xmpTableAreaColor),
                        columns: <DataColumn>[
                          DataColumn(
                            label: Expanded(
                              child: SizedBox(
                                width: 35,
                                child: Text(
                                  ' ${CommonString.sNo}',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: size.width < 1440 ? 13.0 : 13.0,
                                      color: xmpDefaultFont,
                                      fontWeight: FontWeight.w600),
                                  maxLines: 1,
                                  // overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Text(
                                CommonString.productID,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: size.width < 1440 ? 13.0 : 13.0,
                                    color: xmpDefaultFont,
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Text(
                                CommonString.productName,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: size.width < 1440 ? 13.0 : 13.0,
                                    color: xmpDefaultFont,
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Text(
                                CommonString.lotNo,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: size.width < 1440 ? 13.0 : 13.0,
                                    color: xmpDefaultFont,
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Text(
                                CommonString.qoh,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: size.width < 1440 ? 13.0 : 13.0,
                                    color: xmpDefaultFont,
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          DataColumn(
                            label: Expanded(
                              child: Container(
                                width: 20,
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5.0)),
                                child: Text(
                                  CommonString.qty,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: size.width < 1440 ? 13.0 : 13.0,
                                      color: xmpDefaultFont,
                                      fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                          DataColumn(
                              label: Expanded(
                            child: Checkbox(
                                activeColor: Colors.blue,
                                value: provider.transferCheckBoxValue,
                                onChanged: (newValue) {
                                  provider.transferCheckBoxValue =
                                      newValue ?? false;
                                  provider.tranferSetCheckBoxValue();
                                  // provider.transferCheckBoxValue =
                                  //     newValue ?? false;
                                  // provider.transferSetCheckBox();
                                }),
                          ))
                        ],
                        rows: List.generate(
                          provider.transferProductList.length,
                          (i) {
                            return DataRow(
                              cells: [
                                DataCell(
                                  Align(
                                    alignment: Alignment.center,
                                    child: Text((i + 1).toString()),
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    // width: 150,
                                    child: Center(
                                      child: Text(
                                        provider
                                            .transferProductList[i].productId
                                            .toString(),
                                        // textAlign: TextAlign.right,
                                        // provider.transferProductlist[i].lotNo!,
                                        maxLines: 2,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    // width: 170,
                                    child: Text(
                                      provider
                                          .transferProductList[i].productName
                                          .toString(),
                                      // textAlign: TextAlign.left,
                                      // provider.transferProductlist[i].productId!,
                                      // maxLines: 1,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    // width: 170,
                                    child: Center(
                                      child: Text(
                                        provider.transferProductList[i].lotNo
                                            .toString(),
                                        // textAlign: TextAlign.center,
                                        // provider
                                        //     .transferProductlist[i].productName!,
                                        maxLines: 2,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  SizedBox(
                                    // width: 80,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        provider.transferProductList[i].qoh!
                                            .toString(),
                                        // .replaceRange(
                                        //     5, null, 0.0.toString()),
                                        maxLines: 2,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Center(
                                    child: SizedBox(
                                      width: 80,
                                      child: TextFormField(
                                        controller: provider
                                            .transferProductList[i]
                                            .qtyController,
                                        textAlign: TextAlign.right,
                                        style: CommonStyle.BlackText12w400(),
                                        onChanged: (value) {
                                          setState(() {
                                            provider.transferProductList[i]
                                                .checkoutlist = false;
                                            provider.deselecttransferRun(
                                                provider
                                                    .transferProductList[i]);
                                          });
                                        },
                                        readOnly: false,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(decimal: true),
                                        inputFormatters: <TextInputFormatter>[
                                          FilteringTextInputFormatter.allow(
                                              RegExp(r'^\d+\.?\d{0,2}')),
                                          LengthLimitingTextInputFormatter(7),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Align(
                                    alignment: Alignment.center,
                                    child: Checkbox(
                                      activeColor: xmpaldicaButtonColor,
                                      // value: provider.transferCheckBoxValue,
                                      value: provider
                                          .transferProductList[i].isSelected,
                                      // value: provider.transferLocalList
                                      //     .contains(
                                      //         provider.transferProductList[i]),
                                      onChanged: (value) {
                                        // provider.transferCheckBoxValue =
                                        //     value ?? false;
                                        // provider.transferSetChecBoxValue();
                                        provider.transferSetCheckBox(
                                            i, value ?? false);

                                        setState(() {
                                          if (provider.transferProductList[i]
                                              .qtyController.text.isEmpty) {
                                            provider.transferProductList[i]
                                                    .qtyController =
                                                TextEditingController(
                                                    text: provider
                                                        .transferProductList[i]
                                                        .qoh);
                                          } else {
                                            if (provider.transferProductList[i]
                                                    .isSelected ==
                                                false) {
                                              provider.transferProductList[i]
                                                      .qtyController =
                                                  TextEditingController();
                                            }
                                          }
                                          double datavalue = double.parse(
                                              provider.transferProductList[i]
                                                  .qtyController.text
                                                  .toString());
                                          double qohValue = double.parse(
                                              provider
                                                  .transferProductList[i].qoh
                                                  .toString());
                                          if (datavalue > qohValue) {
                                            provider.showMessage(MSG_TYPE.ERROR,
                                                CommonString.qtyCannotBeMoreThanQoh);
                                          } else {
                                            if (value!) {
                                              provider.transferProductList[i]
                                                  .checkoutlist = value;
                                              provider.selecttransferRun(
                                                  provider
                                                      .transferProductList[i]);
                                            } else {
                                              provider.deselecttransferRun(
                                                  provider
                                                      .transferProductList[i]);
                                            }
                                          }
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // WebPagination(
              //     currentPage: _counter,
              //     totalPage: _counter + 30,
              //     onPageChanged: (page) {
              //       setState(() {
              //         _counter = page;
              //       });
              //     }),
            ],
          ),
        ),
      );
    });
  }
}
