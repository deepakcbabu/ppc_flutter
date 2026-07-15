import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/common_themes/xmp_textfield.dart';
import '/common_widgets/common_screen_layout.dart';
import '/common_widgets/xmp_dropdown.dart';
import '/utils/common_function.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/dashBoardMenu/api_provider/sideMenu_api_provider.dart';
import '/view/soPlanning/api_provider/so_planning_provider.dart';
import '/view/soPlanning/screens/so_order_product_dialog.dart';

class SoPlanningSearch extends StatefulWidget {
  const SoPlanningSearch({super.key});

  @override
  State<SoPlanningSearch> createState() => _SoPlanningSearchState();
}

class _SoPlanningSearchState extends State<SoPlanningSearch> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    Future.microtask(() async {
      final provider = context.read<SoPlanningProvider>();
      await provider.organizationDropdownApi(context, true, false);
      await provider.facilityDropdownApi(context, true, false);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 140) {
      context.read<SoPlanningProvider>().loadMoreOrders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sideMenuProvider = context.read<SideMenuScreenApiProvider>();
    return CommonScreenLayout(
      selectedIndex: sideMenuProvider.soPlanningIndex,
      appBarTitle: CommonString.soPlanning,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Consumer<SoPlanningProvider>(
      builder: (context, provider, _) {
        final allSelected = provider.orderList.isNotEmpty &&
            provider.selectedOrderIds.length == provider.orderList.length;
        return Column(
          children: [
        /// ---------------- MESSAGE ---------------- ///
        if (provider.showMsgInMain)
          Padding(
            padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
            child: Container(
              decoration: BoxDecoration(
                color: provider.msgType == MSG_TYPE.ERROR
                    ? xmpFailureArea
                    : xmpSuccessArea,
                borderRadius: const BorderRadius.all(Radius.circular(5.0)),
              ),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 1.0, horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        provider.msgText ?? "",
                        style: TextStyle(
                          color: provider.msgType == MSG_TYPE.ERROR
                              ? xmpfailureMessage
                              : xmpSuccessMessage,
                          fontSize: 12.0,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: provider.msgType == MSG_TYPE.ERROR
                            ? xmpfailureMessage
                            : xmpSuccessMessage,
                        size: 15.0,
                      ),
                      onPressed: provider.removeMessage,
                    ),
                  ],
                ),
              ),
            ),
          ),

        /// ---------------- TITLE ---------------- ///
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(CommonString.soPlanning, style: CommonStyle.BlackText16w600()),
          ),
        ),

        /// ---------------- SEARCH FILTER CARD ---------------- ///
        Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(10),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 22, 10, 5),
                child: GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: XmpResponsive.isDesktop(context)
                        ? 4
                        : XmpResponsive.isTablet(context)
                            ? 3
                            : 1,
                    mainAxisExtent: 70,
                  ),
                  children: [
                    _organizationField(provider),
                    _facilityField(provider),
                    _textField(CommonString.transactionNo, provider.orderIdController),
                    _textField(
                        CommonString.customerName, provider.customerNameController),
                    _textField(CommonString.priority, provider.priorityController),
                    _dateField(
                      context: context,
                      label: CommonString.fromDate,
                      controller: provider.fromDateController,
                      onPick: (date) => provider.setFromDate(date),
                      onClear: provider.clearFromDate,
                    ),
                    _dateField(
                      context: context,
                      label: CommonString.toDate,
                      controller: provider.toDateController,
                      onPick: (date) => provider.setToDate(date),
                      onClear: provider.clearToDate,
                    ),
                  ],
                ),
              ),
              _transactionTypeField(provider),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  XmpButton(
                    onPressed: () => _onSearchPressed(provider),
                    textarea: CommonString.search,
                    color: mainColor,
                    fontColor: whiteColor,
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),

        /// ---------------- TABLE AREA ---------------- ///
        Expanded(
          child: provider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      color: mainColor, strokeWidth: 2.5),
                )
              : provider.orderList.isEmpty
                  ? Center(child: nodataFounddata())
                  : Column(
                      children: [
                        /// -------- TABLE -------- ///
                        Expanded(
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            child: Card(
                              elevation: 2,
                              margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                              child: LayoutBuilder(
                                builder: (context, constraints) =>
                                    SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                        minWidth: constraints.maxWidth),
                                    child: DataTable(
                                  columnSpacing: 32,
                                  headingRowHeight: 35,
                                  dataRowHeight: 35,
                                  headingRowColor:
                                      MaterialStateColor.resolveWith(
                                          (_) => xmpTableHeader),
                                  border: TableBorder(
                                    verticalInside: BorderSide(
                                        color: xmpBorder, width: 0.5),
                                  ),
                                  columns: [
                                    DataColumn(
                                      label: Align(
                                        alignment: Alignment.center,
                                        child: Checkbox(
                                          activeColor: mainColor,
                                          value: allSelected,
                                          onChanged: (value) {
                                            for (var order
                                                in provider.orderList) {
                                              final id = order.orderId ?? "";
                                              provider.toggleOrderSelection(
                                                  id, value ?? false);
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                    _column(CommonString.serialNo),
                                    _column(CommonString.transactionType),
                                    _column(CommonString.transactionNo),
                                    _column(CommonString.facility),
                                    _column(CommonString.transDate),
                                    _column(CommonString.customer),
                                    _column(CommonString.customerPoNo),
                                    _column(CommonString.customerPoDate),
                                    _column(CommonString.priority),
                                  ],
                                  rows: List.generate(provider.orderList.length,
                                      (index) {
                                    final data = provider.orderList[index];
                                    final orderId = data.orderId ?? "";

                                    return DataRow(
                                      color: MaterialStateProperty.resolveWith<
                                          Color?>(
                                        (_) => index.isEven
                                            ? xmpTableAreaColor
                                            : xmpPrimeColor,
                                      ),
                                      cells: [
                                        DataCell(
                                          Checkbox(
                                            activeColor: mainColor,
                                            value: provider.selectedOrderIds
                                                .contains(orderId),
                                            onChanged: (value) =>
                                                provider.toggleOrderSelection(
                                                    orderId, value ?? false),
                                          ),
                                        ),
                                        _cell((index + 1).toString(),
                                            TextAlign.center),
                                        _cell(data.transactionType ?? "", TextAlign.left),
                                        _cell(orderId, TextAlign.left),
                                        _cell(data.facilityName ?? "",
                                            TextAlign.left),
                                        _cell(
                                            data.orderDateUi, TextAlign.center),
                                        _cell(data.customerName ?? "",
                                            TextAlign.left),
                                        _cell(data.customerPoNo ?? "",
                                            TextAlign.left),
                                        _cell(data.customerPoDateUi,
                                            TextAlign.center),
                                        _cell(data.priority ?? "0",
                                            TextAlign.center),
                                      ],
                                    );
                                  }),
                                    ),    // DataTable
                                  ),      // ConstrainedBox
                                ),        // inner SingleChildScrollView(horizontal)
                              ),          // LayoutBuilder
                            ),            // Card
                          ),              // outer SingleChildScrollView
                        ),              // Expanded(table)

                        const SizedBox(height: 8),

                        /// -------- GET DETAILS -------- ///
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IgnorePointer(
                              ignoring: provider.selectedOrderIds.isEmpty,
                              child: Opacity(
                                opacity:
                                    provider.selectedOrderIds.isEmpty ? 0.5 : 1,
                                child: XmpButton(
                                  onPressed: () =>
                                      _onGetDetails(context, provider),
                                  textarea: CommonString.getDetails,
                                  color: mainColor,
                                  fontColor: whiteColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (provider.isLoadingMore)
                          const Padding(
                            padding: EdgeInsets.all(10),
                            child: CircularProgressIndicator(
                                color: mainColor, strokeWidth: 2.5),
                          ),

                        const SizedBox(height: 15),
                      ],
                    ),
        ),
      ],
        );
      },
    );
  }

  Widget _transactionTypeField(SoPlanningProvider provider) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
    child: Center( 
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            CommonString.considerTransactions,
            style: CommonStyle.MainText14w400(),
          ),
          const SizedBox(width: 16),
 
          Wrap(
            spacing: 14,
            runSpacing: 0,
            children: [
              _transactionCheckbox(
                label: CommonString.all,
                value: provider.transactionAllSelected,
                onChanged: (value) =>
                    provider.toggleAllTransactions(value ?? false),
              ),
              _transactionCheckbox(
                label: CommonString.salesOrder,
                value: provider.salesOrderSelected,
                onChanged: (value) => provider.toggleTransaction(
                    SoPlanningProvider.salesOrderTxn, value ?? false),
              ),
              _transactionCheckbox(
                label: CommonString.salesForecast,
                value: provider.salesForecastSelected,
                onChanged: (value) => provider.toggleTransaction(
                    SoPlanningProvider.salesForecastTxn, value ?? false),
              ),
              _transactionCheckbox(
                label: CommonString.shipmentPlan,
                value: provider.shipmentPlanSelected,
                onChanged: (value) => provider.toggleTransaction(
                    SoPlanningProvider.shipmentPlanTxn, value ?? false),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

  Widget _transactionCheckbox({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Checkbox(
          activeColor: mainColor,
          value: value,
          onChanged: onChanged,
        ),
        Text(label, style: CommonStyle.BlackText14w500()),
      ],
    );
  }

  Widget _facilityField(SoPlanningProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      child: XmpDropDown(
        items: [
          CommonString.select,
          ...provider.facilityList
              .map((e) => e.facilityName.toString())
              .toList(),
        ],
        onChange: (val) {
          provider.updateSearchFacility(val);
        },
        selectedItem: provider.searchFacilityDesc,
        labeltext: CommonString.facility,
      ),
    );
  }

  Widget _organizationField(SoPlanningProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      child: XmpDropDown(
        items: [
          CommonString.select,
          ...provider.organizationList
              .map((e) => e.organizationName.toString())
              .toList(),
        ],
        onChange: (val) {
          provider.updateSearchOrganization(val);
        },
        selectedItem: provider.searchOrganizationDesc,
        labeltext: CommonString.organization,
        requiredfield: true,
      ),
    );
  }

  Future<void> _onGetDetails(
      BuildContext context, SoPlanningProvider provider) async {
    final selectedIds = provider.selectedOrderIds.toList();
    final products = await provider.getOrderProducts(selectedIds);
    if (!mounted || products.isEmpty) return;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SoOrderProductDialog(products: products),
    );

    if (result == true && mounted) {
      await provider.searchOrders();
    }
  }

  void _onSearchPressed(SoPlanningProvider provider) {
    if (provider.searchOrganizationId == null || provider.searchOrganizationId!.isEmpty) {
          provider.showMessage(MSG_TYPE.ERROR, CommonString.pleaseSelectOrganization);
          return;
        }
    if (provider.fromDateController.text.isNotEmpty &&
        provider.toDateController.text.isNotEmpty) {
      final dateFormat = DateFormat('dd/MM/yyyy');
      try {
        final from = dateFormat.parseStrict(provider.fromDateController.text);
        final to = dateFormat.parseStrict(provider.toDateController.text);
        if (from.isAfter(to)) {
          provider.showMessage(
              MSG_TYPE.ERROR, CommonString.dateValidationFromDateandToDate);
          return;
        }
      } catch (_) {}
    }
    provider.searchOrders();
  }

  Widget _textField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: CommonStyle.MainText14w400()),
          const SizedBox(height: 5),
          XmpTextField(
            controller: controller,
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _dateField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required Function(DateTime date) onPick,
    required VoidCallback onClear,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: CommonStyle.MainText14w400()),
          const SizedBox(height: 5),
          XmpTextField(
            readOnly: true,
            controller: controller,
            style: const TextStyle(fontSize: 13),
            suffixicon: controller.text.isEmpty
                ? const Icon(Icons.calendar_month, color: mainColor)
                : IconButton(
                    onPressed: onClear,
                    icon: const Icon(Icons.close, color: mainColor),
                  ),
            press: () async {
              final date = await getPastDate(context);
              onPick(date);
            },
          ),
        ],
      ),
    );
  }

  DataColumn _column(String text) {
    return DataColumn(
      label: Text(text, style: CommonStyle.BlackText14w600()),
    );
  }

  DataCell _cell(String value, TextAlign align) {
    return DataCell(
      Text(
        value,
        textAlign: align,
        style: CommonStyle.BlackText14w500(),
      ),
    );
  }

}
