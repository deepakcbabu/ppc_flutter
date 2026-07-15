// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:suja_flutter/common_config/enum.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_responsive/responsive.dart';
import 'package:suja_flutter/common_themes/XmpButton.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import 'package:suja_flutter/common_themes/xmp_dialog_box.dart';
import 'package:suja_flutter/common_themes/xmp_textfield.dart';
import 'package:suja_flutter/common_widgets/XmpTextArea.dart';
import 'package:suja_flutter/utils/common_text_style.dart';
import 'package:suja_flutter/utils/constrants.dart';
import 'package:suja_flutter/view/loginScreen/screens/login_page.dart';
import 'package:suja_flutter/view/productionReporting/api_provider/reporting_api_provider.dart';
import 'package:suja_flutter/view/productionReporting/response_model/view_summary_list_model.dart';
import 'package:suja_flutter/view/productionReporting/router/production_reporting_search.dart';
import 'package:suja_flutter/view/productionReporting/utilis/common_utils.dart';
import 'package:provider/provider.dart';
import '../response_model/inbuilt_model.dart';

// Back Button Confim
Future<bool> onWillPop(context) async {
  return (await showDialog(
          barrierDismissible: false,
          context: context,
          builder: (_) => XmpDialogBox(
              title: CommonString.warning,
              description: CommonString.lostMessage,
              onPress: () async {
                Navigator.pushNamed(
                    context, 'suja/productionreporting/create');
              },
              onCancel: () {
                Navigator.pop(context);
              }))) ??
      false;
}

// Calculates the standard quantity for each product based on the input quantity.
void calculateStandardQuantity(
    double qty, ProductionReportingProvider provider) {
  for (var i = 0; i < provider.consumptionReportingLocal.length; i++) {
    // Process only items with "Kilogram" UOM
    if (provider.consumptionReportingLocal[i].uom == "Gram") {
      double totalCalStdQty = 0;
      for (var j = 0;
          j < provider.consumptionReportingLocal[i].reportingLocal!.length;
          j++) {
        var detail = provider.consumptionReportingLocal[i].reportingLocal![j];
        for (var s = 0; s < provider.cancelButton.length; s++) {
          // Match the product ID to calculate the standard quantity
          if (detail.workEffortParentId ==
              provider.cancelButton[s].workEffortParentId) {
            double stdQty = double.tryParse(detail.stdQty ?? '0') ?? 0;
            detail.singleFgScrapValue = stdQty.toString();
            totalCalStdQty += stdQty;
          }
        }
      }
      // Update the single FG product quantity
      provider.consumptionReportingLocal[i].singleFGProduct =
          totalCalStdQty.toString();
      print(totalCalStdQty.toString() + "Regrinded Total Value");
    }
  }
}

// Calculates the final sum and updates the standard quantities for the products.
void calculateFinalSumAndResults(
    double qty, ProductionReportingProvider provider) {
  double finalSum = 0;

  // Sum up all single FG product quantities
  for (var i = 0; i < provider.consumptionReportingLocal.length; i++) {
    if (provider.consumptionReportingLocal[i].uom == "Gram") {
      double singleFGProduct = double.tryParse(
              provider.consumptionReportingLocal[i].singleFGProduct ?? '0') ??
          0;
      finalSum += singleFGProduct;
    }
  }

  // Calculate new standard quantity for each product
  for (var i = 0; i < provider.consumptionReportingLocal.length; i++) {
    if (provider.consumptionReportingLocal[i].uom == "Gram") {
      for (var j = 0;
          j < provider.consumptionReportingLocal[i].reportingLocal!.length;
          j++) {
        var detail = provider.consumptionReportingLocal[i].reportingLocal![j];
        double singleFGProduct =
            double.tryParse(detail.singleFgScrapValue ?? '0') ?? 0;
        double result =
            (finalSum != 0) ? (singleFGProduct / finalSum) * qty : 0;
        double stdQty = double.tryParse(detail.stdQty ?? '0') ?? 0;
        double newSingleStdQty = stdQty - result;
        detail.newStdQty = newSingleStdQty.toStringAsFixed(4);
        print(newSingleStdQty.toString() + "StdQTy of Value");
      }
    }
  }
}

// Updates product details and adds them to the reporting local list.
void updateProductDetails(valueName, ProductionReportingProvider provider) {
  List<ProductDetailsLocal> reportingLocaltable = [];
  for (var i = 0; i < provider.cancelButton.length; i++) {
    print(provider.cancelButton[i].newStqQty.toString() +
        "Adding The product to DB");
    reportingLocaltable.add(ProductDetailsLocal(
      newStdQty: "0",
      fgQuantity: provider.cancelButton[i].quantityToProduce.toString(),
      productIdInvType: "",
      rejectedQty: "",
      scrapQty: "",
      workEffortParentId:
          provider.cancelButton[i].workEffortParentId.toString(),
      workEffortChildId: provider.cancelButton[i].workEffortChildId.toString(),
      productId: provider.cancelButton[i].productId.toString(),
      machineNumber: provider.cancelButton[i].machineNumber.toString(),
      routingId: provider.cancelButton[i].routingId.toString(),
      productName: provider.cancelButton[i].productName.toString(),
      productIdTo: provider.cancelButton[i].productIdTo.toString(),
      bomQty: provider.cancelButton[i].bomQty.toString(),
      quantityToProduce: provider.cancelButton[i].quantityToProduce.toString(),
      stdQty: provider.cancelButton[i].stdQty.toString(),
      actualQtyAllowed: provider.cancelButton[i].actualQtyAllowed != null &&
              provider.cancelButton[i].actualQtyAllowed!.text.isNotEmpty
          ? provider.cancelButton[i].actualQtyAllowed
          : TextEditingController(text: provider.cancelButton[i].stdQty),
      uom: provider.cancelButton[i].uom.toString(),
      checkBox: provider.cancelButton[i].checkBox,
    ));
  }
  // Add new consumption reporting local item
  provider.addToConsumptionReportingLocal(ConsumptionReportingLocal(
    lumbs: TextEditingController(),
    reGrindedMaterial: true,
    newStdQty: "0",
    addedNew: true,
    reportingLocal: reportingLocaltable,
    itemName: valueName.toString(),
    productIdName: provider.consumptionproductNameDesc.toString(),
    productId: provider.consumptionproductNameId.toString(),
    uom: provider.consumptionUom.toString(),
    type: valueName.toString(),
    stdQty: "0",
    scrapFactor: "0",
    actualQty: TextEditingController(
        text: valueName == CommonString.bomItem
            ? "0"
            : provider.consumptionquatityController.text),
    qoh: provider.consumptionQoh,
    atp: provider.consumptionAtp,
  ));
}

// Scrap Calculation
scrapCalculation(BuildContext context, ProductionReportingProvider provider) {
  // Calculating the single Product.
  for (ConsumptionReportingLocal rawMaterial
      in provider.consumptionReportingLocal) {
    if (rawMaterial.uom == "Gram") {
      if (rawMaterial.type == CommonString.bomItem) {
        print("Heul");
        _calculateFGStdQty(rawMaterial, provider);
      }
    }
  }
  // Divide each singleFGProduct by finalSum and multiply by qty.
  for (ConsumptionReportingLocal consumptionReportingLocal
      in provider.consumptionReportingLocal) {
    if (consumptionReportingLocal.uom == "Gram") {
      if (consumptionReportingLocal.type == CommonString.bomItem) {
        for (var repotingLocal in consumptionReportingLocal.reportingLocal!) {
          for (var selectedItem in provider.cancelButton) {
            if (repotingLocal.productId == selectedItem.productId) {
              print(repotingLocal.productId.toString() + "repotingLocal");
              print(selectedItem.productId.toString() + "selectedItem");
              double result =
                  _calculateRMScrapQty(provider, selectedItem, repotingLocal);
              print(result.toString() + "Single");
              provider.setRMScrapQtyList(
                  result, consumptionReportingLocal.productId!, null);
            }
          }
        }
      }
    }
  }
  // to calculate single FG Scrap Product
  for (int i = 0; i < provider.consumptionReportingLocal.length; i++) {
    if (provider.consumptionReportingLocal[i].uom == "Gram") {
      if (provider.consumptionReportingLocal[i].type == CommonString.bomItem) {
        for (int j = 0;
            j < provider.consumptionReportingLocal[i].reportingLocal!.length;
            j++) {
          double result = 0.0;
          result = _addScrapQty(provider, i);
          provider.setScrapFactor(i, result);
          // provider.setScrapQty(i, j, result);
        }
      }
    }
  }
  provider.rawMaterialMap.clear();
  provider.cancelButton.clear();
  provider.cancelButton = [];
  // Close the dialog or perform any final actions
  Navigator.pop(context);
}

//Raw Mterial Scrap Qty
double _calculateRMScrapQty(ProductionReportingProvider provider,
    var selectedItem, ProductDetailsLocal repotingLocal) {
  print(repotingLocal.productId.toString() + "Calculate");
  double scrapQty = 0.0;
  scrapQty = CommonUtils.parseToDouble(
      selectedItem.scrapFactorTextField.text.toString());
  double productQty = 0.0;
  // productQty =
  //     (repotingLocal.newStdQty == null || repotingLocal.newStdQty == "0")
  //         ? CommonUtils.parseToDouble(repotingLocal.stdQty)
  //         : CommonUtils.parseToDouble(repotingLocal.newStdQty);
  productQty = CommonUtils.parseToDouble(repotingLocal.stdQty);
  double totalQty = 0.0;
  totalQty = _addTotalQty(provider, repotingLocal.productId!);
  double result = 0.0;
  result = (productQty / totalQty) * scrapQty;
  repotingLocal.singleFgScrapValue = result.toStringAsFixed(4);
  repotingLocal.scrapQty = result.toStringAsFixed(4);
  print(repotingLocal.singleFgScrapValue.toString() + "Single FG SCrap Value");
  return result;
}

// Single FGStdQty Calculation
_calculateFGStdQty(ConsumptionReportingLocal rawMaterial,
    ProductionReportingProvider provider) {
  double totalStdQty = 0;
  rawMaterial.scrapFactor = '0';
  for (ProductDetailsLocal product in rawMaterial.reportingLocal!) {
    for (var selectedItem in provider.cancelButton) {
      if (product.productId == selectedItem.productId) {
        product.singleFgScrapValue = "0.0";
        product.singleFgScrapValue = product.stdQty;
        double stdQty = double.tryParse(product.stdQty ?? '0') ?? 0;
        totalStdQty += stdQty;
      }
    }
  }
  rawMaterial.singleFGProduct = "0.0";
  rawMaterial.singleFGProduct = totalStdQty.toString();
}

// add total
double _addTotalQty(ProductionReportingProvider provider, String productId) {
  print(productId.toString() + "_addTotalQty");
  return provider.addTotalProductQty(productId);
}

// add ScrapQty
double _addScrapQty(ProductionReportingProvider provider, int i) {
  return provider
      .addRMScrapQty(provider.consumptionReportingLocal[i].productId!);
}

// add Bom Calculation
addBomCalculation(BuildContext context, ProductionReportingProvider provider,
    String valueName) {
  List<ProductDetailsLocal>? reportingLocaltable = [];
  print("Hello");
  for (int i = 0; i < provider.cancelButton.length; i++) {
    provider.setproductItemQtyList(
        provider.cancelButton[i].stdQty!,
        provider.cancelButton[i].productId!,
        provider.cancelButton[i].productIdTo ?? "");
    reportingLocaltable.add(ProductDetailsLocal(
        newStdQty: "0",
        fgQuantity: provider.cancelButton[i].quantityToProduce.toString(),
        productIdInvType: "",
        rejectedQty: "",
        scrapQty: "",
        workEffortParentId:
            provider.cancelButton[i].workEffortParentId.toString(),
        workEffortChildId:
            provider.cancelButton[i].workEffortChildId.toString(),
        productId: provider.cancelButton[i].productId.toString(),
        machineNumber: provider.cancelButton[i].machineNumber.toString(),
        routingId: provider.cancelButton[i].routingId.toString(),
        productName: provider.cancelButton[i].productName.toString(),
        productIdTo: provider.cancelButton[i].productIdTo.toString(),
        bomQty: provider.cancelButton[i].bomQty.toString(),
        quantityToProduce:
            provider.cancelButton[i].quantityToProduce.toString(),
        stdQty: provider.cancelButton[i].stdQty.toString(),
        actualQtyAllowed: provider.cancelButton[i].actualQtyAllowed != null &&
                provider.cancelButton[i].actualQtyAllowed!.text.isNotEmpty
            ? provider.cancelButton[i].actualQtyAllowed
            : TextEditingController(text: provider.cancelButton[i].stdQty),
        uom: provider.cancelButton[i].uom.toString(),
        checkBox: provider.cancelButton[i].checkBox));
  }
  double totalProducedAmount = 0.0;
  String totalStdQty = "0.0";
  if (provider.cancelButton.length != 1) {
    if (provider.cancelButton.isNotEmpty) {
      // Calculate total produced amount
      totalProducedAmount = provider.cancelButton.map((product) {
        if (product.stdQty == null || product.stdQty!.isEmpty) {
          return 0.0;
        }
        return double.tryParse(product.stdQty!) ?? 0.0;
      }).reduce((a, b) => a + b);
      // Format total produced amount
      try {
        totalStdQty = NumberFormat.currency(
          locale: "",
          decimalDigits: 4,
        ).format(totalProducedAmount.toStringAsFixed(4));
      } catch (e) {
        totalStdQty = totalProducedAmount.toStringAsFixed(4);
      }
    }
  } else {
    totalStdQty = provider.cancelButton[0].stdQty.toString();
  }

  provider.consumptionReportingLocal.add(ConsumptionReportingLocal(
    lumbs: TextEditingController(),
    reGrindedMaterial: false,
    newStdQty: "0",
    addedNew: true,
    reportingLocal: reportingLocaltable,
    itemName: valueName.toString(),
    productIdName: provider.consumptionproductNameDesc.toString(),
    productId: provider.consumptionproductNameId.toString(),
    uom: provider.consumptionUom.toString(),
    type: valueName.toString(),
    stdQty: totalStdQty,
    scrapFactor: "0",
    actualQty: TextEditingController(
        text: valueName == CommonString.bomItem
            ? totalStdQty
            : provider.consumptionquatityController.text),
    qoh: provider.consumptionQoh,
    atp: provider.consumptionAtp,
  ));

  provider.consumptionproductNameDesc = CommonString.select;
  provider.consumptionproductNameId = "";
  provider.consumptionUom = "";
  provider.cancelButton = [];
  provider.cancelButton.clear();
  provider.consumptionquatityController = TextEditingController();
}

// Methods to Build Widgets Based on Status
Widget buildCreatedStatusWidgets(
    id, context, ProductionReportingProvider provider) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      if (id == null &&
          submitReporting == true &&
          provider.editConsumptionReportingResponseData == null)
        _buildSubmitButton(context, provider)
      else
        _buildCompleteOrCancelButton(id, context, provider),
    ],
  );
}

// Summary API Call Method
buildNonCreatedStatusWidgets(context, ProductionReportingProvider provider) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      XmpButton(
        onPressed: () {
          provider.getSummaryApi(context);
        },
        textarea: CommonString.next,
        color: mainColor,
        fontColor: whiteColor,
      ),
    ],
  );
}

// Helper Widgets
Widget _buildSubmitButton(context, ProductionReportingProvider provider) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      XmpButton(
        onPressed: () {
          // providerADD
          _showSubmitDialog(context, provider);
        },
        textarea: CommonString.submit,
        color: mainColor,
        fontColor: whiteColor,
      ),
    ],
  );
}

// Confirmation of Complete and Cancel Button
_buildCompleteOrCancelButton(
    id, context, ProductionReportingProvider provider) {
  return id != null &&
          completeReporting == true &&
          provider.productDetails.isNotEmpty
      ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            XmpButton(
              onPressed: () {
                _showCompleteDialog(context, provider);
              },
              textarea: CommonString.complete,
              color: mainColor,
              fontColor: whiteColor,
            ),
            const SizedBox(width: 20.0),
            XmpButton(
              onPressed: () {
                _showCancelDialog(context, provider);
              },
              textarea: CommonString.cancel,
              color: redColor,
              fontColor: whiteColor,
            ),
          ],
        )
      : _buildSubmitButton(context, provider);
}

// Helper Methods for Dialogs
void _showSubmitDialog(
    BuildContext context, ProductionReportingProvider provider) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (_) => XmpDialogBox(
      onPresstext: CommonString.yes,
      onCanceltext: CommonString.no,
      title: CommonString.submit,
      description: CommonString.submitMessage,
      onPress: () async {
        provider.submitBomItemApi(context);
      },
      onCancel: () {
        Navigator.pop(context);
      },
    ),
  );
}

// Complete Dailoug Box
void _showCompleteDialog(
    BuildContext context, ProductionReportingProvider provider) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (_) => XmpDialogBox(
      onPresstext: CommonString.yes,
      onCanceltext: CommonString.no,
      title: CommonString.complete,
      description: CommonString.completeMessage,
      onPress: () async {
        provider.completeAPI(context);
      },
      onCancel: () {
        Navigator.pop(context);
      },
    ),
  );
}

// Cancel Dailoug Box
void _showCancelDialog(
    BuildContext context, ProductionReportingProvider provider) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (_) => XmpDialogBox(
      onPresstext: CommonString.yes,
      onCanceltext: CommonString.no,
      title: CommonString.cancel,
      description: CommonString.cancelConfirm,
      onPress: () async {
        provider.cancelApi(context);
      },
      onCancel: () {
        Navigator.pop(context);
      },
    ),
  );
}

// View POP
viewBomItem(BuildContext context, String valueName, bool editPage, productId,
    productName, List<ProductDetailsLocal> getBomProductDetailsList) {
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

        return Center(
            child: SizedBox(
          width: XmpResponsive.isDesktop(context) ||
                  XmpResponsive.isTablet(context)
              ? 1100
              : 600,
          height: XmpResponsive.isDesktop(context) ||
                  XmpResponsive.isTablet(context)
              ? 500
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
                                    borderRadius: BorderRadius.circular(5.0),
                                    color: greydividerColor),
                                height: 40,
                                child: Row(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(left: 20),
                                      child: Text(
                                          "$valueName : $productName"
                                              .toUpperCase(),
                                          style: CommonStyle.MainText16w600()),
                                    ),
                                    const Spacer(),
                                    const SizedBox(width: 5.0),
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
                              getBomProductDetailsList.isNotEmpty
                                  ? Expanded(
                                      child: Container(
                                        margin: XmpResponsive.isDesktop(
                                                    context) ||
                                                XmpResponsive.isTablet(context)
                                            ? const EdgeInsets.all(10)
                                            : const EdgeInsets.all(0),
                                        color: XmpResponsive.isDesktop(
                                                    context) ||
                                                XmpResponsive.isTablet(context)
                                            ? xmpPrimeColor
                                            : xmpTableAreaColor,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        child: ListView(
                                            controller: scrollController,
                                            scrollDirection: Axis.vertical,
                                            children: [
                                              Center(
                                                  child: Container(
                                                width: MediaQuery.of(context)
                                                    .size
                                                    .width,
                                                decoration: const BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.all(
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
                                                          horizontalMargin: 0,
                                                          headingRowHeight: 40,
                                                          columnSpacing: 55.0,
                                                          dataRowHeight: 50,
                                                          border: TableBorder(
                                                              verticalInside:
                                                                  BorderSide(
                                                                      color:
                                                                          xmpBorder,
                                                                      width:
                                                                          0.5)),
                                                          decoration:
                                                              const BoxDecoration(
                                                            border: Border(
                                                              top: BorderSide(
                                                                  width: 1.0,
                                                                  color: Color
                                                                      .fromRGBO(
                                                                          211,
                                                                          211,
                                                                          211,
                                                                          0.5)),
                                                              bottom: BorderSide(
                                                                  width: 1.0,
                                                                  color: Color(
                                                                      0x7ED3D3D3)),
                                                            ),
                                                          ),
                                                          headingRowColor:
                                                              MaterialStateColor
                                                                  .resolveWith((states) =>
                                                                      const Color.fromRGBO(
                                                                          248,
                                                                          248,
                                                                          249,
                                                                          1)),
                                                          columns: <DataColumn>[
                                                            DataColumn(
                                                                label: Flexible(
                                                              flex: 1,
                                                              child: Align(
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                child: Text(
                                                                    CommonString
                                                                        .serialNo,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: CommonStyle
                                                                        .BlackText14w600()),
                                                              ),
                                                            )),
                                                            DataColumn(
                                                                label: Flexible(
                                                              flex: 1,
                                                              child: Align(
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                child: Text(
                                                                    CommonString
                                                                        .machineNo,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: CommonStyle
                                                                        .BlackText14w600()),
                                                              ),
                                                            )),
                                                            DataColumn(
                                                                label: Flexible(
                                                              flex: 1,
                                                              child: Align(
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                child: Text(
                                                                    CommonString
                                                                        .productIdName,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: CommonStyle
                                                                        .BlackText14w600()),
                                                              ),
                                                            )),
                                                            if (editPage ==
                                                                true)
                                                              DataColumn(
                                                                  label:
                                                                      Flexible(
                                                                flex: 1,
                                                                child: Align(
                                                                  alignment:
                                                                      Alignment
                                                                          .center,
                                                                  child: Text(
                                                                      "${CommonString.actualQty} ${CommonString.allocated}",
                                                                      textAlign:
                                                                          TextAlign
                                                                              .center,
                                                                      style: CommonStyle
                                                                          .BlackText14w600()),
                                                                ),
                                                              )),
                                                            DataColumn(
                                                                label: Flexible(
                                                              flex: 1,
                                                              child: Align(
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                child: Text(
                                                                    "${CommonString.produced} ${CommonString.qty}",
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: CommonStyle
                                                                        .BlackText14w600()),
                                                              ),
                                                            )),
                                                            DataColumn(
                                                                label: Flexible(
                                                              flex: 1,
                                                              child: Align(
                                                                alignment:
                                                                    Alignment
                                                                        .center,
                                                                child: Text(
                                                                    CommonString
                                                                        .uom,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: CommonStyle
                                                                        .BlackText14w600()),
                                                              ),
                                                            )),
                                                          ],
                                                          rows: List.generate(
                                                              getBomProductDetailsList
                                                                      .isEmpty
                                                                  ? 0
                                                                  : getBomProductDetailsList
                                                                      .length,
                                                              (index) {
                                                            return DataRow(
                                                              cells: [
                                                                DataCell(
                                                                  SizedBox(
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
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
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerLeft,
                                                                    child: Text(
                                                                        textAlign:
                                                                            TextAlign
                                                                                .left,
                                                                        getBomProductDetailsList[index]
                                                                            .machineNumber
                                                                            .toString(),
                                                                        style: CommonStyle
                                                                            .BlackText14w500()),
                                                                  )),
                                                                ),
                                                                DataCell(
                                                                  SizedBox(
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .centerLeft,
                                                                    child: Text(
                                                                        textAlign:
                                                                            TextAlign
                                                                                .left,
                                                                        "${getBomProductDetailsList[index].productName.toString()} [${getBomProductDetailsList[index].productId.toString()}]",
                                                                        style: CommonStyle
                                                                            .BlackText14w500()),
                                                                  )),
                                                                ),
                                                                if (editPage ==
                                                                    true)
                                                                  DataCell(
                                                                    SizedBox(
                                                                        height:
                                                                            40,
                                                                        child: XmpTextField(
                                                                            readOnly:
                                                                                true,
                                                                            controller: getBomProductDetailsList[index]
                                                                                .actualQtyAllowed,
                                                                            textInputType: const TextInputType.numberWithOptions(
                                                                                decimal:
                                                                                    true),
                                                                            inputFormatters: [
                                                                              FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}(\.\d{0,2})?'))
                                                                            ],
                                                                            style:
                                                                                CommonStyle.BlackText14w500())),
                                                                  ),
                                                                DataCell(
                                                                  SizedBox(
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    child: Text(
                                                                        textAlign:
                                                                            TextAlign
                                                                                .center,
                                                                        getBomProductDetailsList[index]
                                                                            .quantityToProduce
                                                                            .toString(),
                                                                        style: CommonStyle
                                                                            .BlackText14w500()),
                                                                  )),
                                                                ),
                                                                DataCell(
                                                                  SizedBox(
                                                                      child:
                                                                          Align(
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    child: Text(
                                                                        textAlign:
                                                                            TextAlign
                                                                                .left,
                                                                        getBomProductDetailsList[index]
                                                                            .uom
                                                                            .toString(),
                                                                        style: CommonStyle
                                                                            .BlackText14w500()),
                                                                  )),
                                                                ),
                                                              ],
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
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  XmpButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      textarea: "  ${CommonString.close}  ",
                                      color: mainColor,
                                      fontColor: whiteColor),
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
}

// Summary POP UP Action
summaryPopUp(BuildContext context, SummaryList? summaryList) {
  return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return Consumer<ProductionReportingProvider>(
            builder: (context, provider, _) {
          return Center(
              child: SizedBox(
            width: XmpResponsive.isDesktop(context) ||
                    XmpResponsive.isTablet(context)
                ? 1000
                : 600,
            height: XmpResponsive.isDesktop(context) ||
                    XmpResponsive.isTablet(context)
                ? provider.showMsgInPopUp
                    ? 510
                    : 460
                : provider.showMsgInPopUp
                    ? 580
                    : 530,
            child: Dialog(
              child: StatefulBuilder(builder: (context, setState) {
                return Focus(
                  autofocus: true,
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Scaffold(
                      body: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                                border: Border.all(color: mainColor),
                                borderRadius: BorderRadius.circular(5.0),
                                color: greydividerColor),
                            height: 40,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 20),
                                  child: Text(CommonString.summary,
                                      style: CommonStyle.MainText16w600()),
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
                                      top: 10.0, left: 10.0, right: 10.0),
                                  child: Visibility(
                                    visible: provider.showMsgInPopUp,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color:
                                            provider.msgType == MSG_TYPE.ERROR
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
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
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                        " ${CommonString.totalInputSummary} : ",
                                        style: CommonStyle.BlackText14w500()),
                                    const SizedBox(
                                      width: 2,
                                    ),
                                    Flexible(
                                      child: Text(
                                          summaryList != null
                                              ? summaryList.totalInput
                                                  .toString()
                                              : "",
                                          style: CommonStyle.BlackText14w500()),
                                    )
                                  ],
                                ),
                                const SizedBox(
                                  height: 3,
                                ),
                                Row(
                                  children: [
                                    Text(
                                        " ${CommonString.totalOutputSummary} : ",
                                        style: CommonStyle.BlackText14w500()),
                                    const SizedBox(
                                      width: 2,
                                    ),
                                    Flexible(
                                      child: Text(
                                          summaryList != null
                                              ? summaryList.totalOutput
                                                  .toString()
                                              : "",
                                          style: CommonStyle.BlackText14w500()),
                                    )
                                  ],
                                ),
                                const SizedBox(
                                  height: 3,
                                ),
                                Row(
                                  children: [
                                    Text(
                                        " ${CommonString.differenceSummary} : ",
                                        style: CommonStyle.BlackText14w500()),
                                    const SizedBox(
                                      width: 2,
                                    ),
                                    Flexible(
                                      child: Text(
                                          summaryList != null
                                              ? summaryList.difference
                                                  .toString()
                                              : "",
                                          style: CommonStyle.BlackText14w500()),
                                    )
                                  ],
                                ),
                                const SizedBox(
                                  height: 3,
                                ),
                                Row(
                                  children: [
                                    Text(
                                        " ${CommonString.differentialRatioSummary} : ",
                                        style: CommonStyle.BlackText14w500()),
                                    const SizedBox(
                                      width: 2,
                                    ),
                                    Flexible(
                                      child: Text(
                                          summaryList != null
                                              ? summaryList.differentialRatio
                                                  .toString()
                                              : "",
                                          style: CommonStyle.BlackText14w500()),
                                    )
                                  ],
                                ),
                                const SizedBox(
                                  height: 3,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(" ${CommonString.totalRejection} : ",
                                        style: CommonStyle.BlackText14w500()),
                                    const SizedBox(
                                      width: 2,
                                    ),
                                    Flexible(
                                      child: Text(
                                          summaryList != null
                                              ? summaryList.totalRejection
                                                  .toString()
                                              : "",
                                          style: CommonStyle.BlackText14w500()),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Text(
                                        " ${CommonString.wastagePercentage} : ",
                                        style: CommonStyle.BlackText14w500()),
                                    const SizedBox(
                                      width: 2,
                                    ),
                                    Flexible(
                                      child: Text(
                                          summaryList != null
                                              ? summaryList.wastagePercentage
                                                  .toString()
                                              : "",
                                          style: CommonStyle.BlackText14w500()),
                                    )
                                  ],
                                ),
                                const SizedBox(height: 20),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Text("Reason (if any):",
                                        style: CommonStyle.BlackText16w600()),
                                  ],
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width / 1.4,
                                  child: XmpTextArea(
                                    readonly: provider.statusId ==
                                            "PROD_GROUP_CREATED"
                                        ? false
                                        : true,
                                    controller:
                                        provider.reasonSummaryController,
                                  ),
                                ),
                                const SizedBox(height: 20.0),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    XmpButton(
                                        onPressed: () {
                                          setState(() {
                                            provider.statusId ==
                                                    "PROD_GROUP_CREATED"
                                                ? provider
                                                    .finalCompleteApi(context)
                                                : setState(() {
                                                    showDialog(
                                                        barrierDismissible:
                                                            false,
                                                        context: context,
                                                        builder: (_) =>
                                                            XmpDialogBox(
                                                                title:
                                                                    CommonString
                                                                        .download,
                                                                onPresstext:
                                                                    CommonString
                                                                        .yes,
                                                                onCanceltext:
                                                                    CommonString
                                                                        .no,
                                                                description:
                                                                    "Do you want to download the report for this production : $productionGroupRunid ?",
                                                                onPress:
                                                                    () async {
                                                                  provider
                                                                      .downLoadApi(
                                                                          context);
                                                                },
                                                                onCancel: () {
                                                                  Navigator.pushNamed(
                                                                      context,
                                                                      "/suja/productionreporting/search");
                                                                  Navigator.push(
                                                                      context,
                                                                      MaterialPageRoute(
                                                                          builder: (BuildContext context) =>
                                                                              const ProductionReportingRoot()));
                                                                  provider
                                                                      .allClearField();
                                                                  provider.showMessage(
                                                                      MSG_TYPE
                                                                          .SUCCESS,
                                                                      "Submitted Suceesfully");
                                                                }));
                                                  });
                                          });
                                        },
                                        textarea: provider.statusId ==
                                                "PROD_GROUP_CREATED"
                                            ? CommonString.confirm
                                            : CommonString.next,
                                        color: mainColor,
                                        fontColor: whiteColor)
                                    //
                                  ],
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ));
        });
      });
}

// add Bom Calculation
addBomlumbsCalculation(BuildContext context,
    ProductionReportingProvider provider, String valueName) {
  List<ProductDetailsLocal>? reportingLocaltable = [];
  print("345");
  print(provider.cancelButton.length);
  print("(((())))");
  for (int i = 0; i < provider.cancelButton.length; i++) {
    if (provider.consumptionUom == "Gram") {
      provider.setproductItemQtyList(
          provider.cancelButton[i].stdQty!,
          provider.cancelButton[i].productId!,
          provider.cancelButton[i].productIdTo ?? "");
    }
    reportingLocaltable.add(ProductDetailsLocal(
        newStdQty: "0",
        fgQuantity: provider.cancelButton[i].quantityToProduce.toString(),
        productIdInvType: "",
        rejectedQty: "",
        scrapQty: "",
        workEffortParentId:
            provider.cancelButton[i].workEffortParentId.toString(),
        workEffortChildId:
            provider.cancelButton[i].workEffortChildId.toString(),
        productId: provider.cancelButton[i].productId.toString(),
        machineNumber: provider.cancelButton[i].machineNumber.toString(),
        routingId: provider.cancelButton[i].routingId.toString(),
        productName: provider.cancelButton[i].productName.toString(),
        productIdTo: provider.cancelButton[i].productIdTo.toString(),
        bomQty: provider.cancelButton[i].bomQty.toString(),
        quantityToProduce:
            provider.cancelButton[i].quantityToProduce.toString(),
        stdQty: provider.cancelButton[i].stdQty.toString(),
        actualQtyAllowed: provider.cancelButton[i].actualQtyAllowed != null &&
                provider.cancelButton[i].actualQtyAllowed!.text.isNotEmpty
            ? provider.cancelButton[i].actualQtyAllowed
            : TextEditingController(text: provider.cancelButton[i].stdQty),
        uom: provider.cancelButton[i].uom.toString(),
        checkBox: provider.cancelButton[i].checkBox));
  }
  double totalProducedAmount = 0.0;
  String totalStdQty = "0.0";
  if (provider.cancelButton.length != 1) {
    if (provider.cancelButton.isNotEmpty) {
      // Calculate total produced amount
      totalProducedAmount = provider.cancelButton.map((product) {
        if (product.stdQty == null || product.stdQty!.isEmpty) {
          return 0.0;
        }
        return double.tryParse(product.stdQty!) ?? 0.0;
      }).reduce((a, b) => a + b);
      // Format total produced amount
      try {
        totalStdQty = NumberFormat.currency(
          locale: "",
          decimalDigits: 4,
        ).format(totalProducedAmount.toStringAsFixed(4));
      } catch (e) {
        totalStdQty = totalProducedAmount.toStringAsFixed(4);
      }
    }
  } else {
    totalStdQty = provider.cancelButton[0].stdQty.toString();
  }

  provider.consumptionReportingLocal.add(ConsumptionReportingLocal(
    lumbs: TextEditingController(),
    reGrindedMaterial: false,
    newStdQty: "0",
    addedNew: true,
    reportingLocal: reportingLocaltable,
    itemName: valueName.toString(),
    productIdName: provider.consumptionproductNameDesc.toString(),
    productId: provider.consumptionproductNameId.toString(),
    uom: provider.consumptionUom.toString(),
    type: valueName.toString(),
    stdQty: totalStdQty,
    scrapFactor: "0",
    actualQty: TextEditingController(
        text: valueName == CommonString.bomItem
            ? totalStdQty
            : provider.consumptionquatityController.text),
    qoh: provider.consumptionQoh,
    atp: provider.consumptionAtp,
  ));
  provider.consumptionproductNameDesc = CommonString.select;
  provider.consumptionproductNameId = "";
  provider.consumptionUom = "";
  provider.cancelButton = [];
  provider.cancelButton.clear();
  provider.consumptionquatityController = TextEditingController();
}
