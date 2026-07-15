import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../common_config/enum.dart';
import '../../../common_constants/commonstring.dart';
import '../../../common_themes/app_colors.dart';
import '../../../common_themes/xmp_textfield.dart';
import '../../../common_widgets/xmp_dropdown.dart';
import '../../../utils/common_function.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/XmpButton.dart';
import '/common_widgets/common_screen_layout.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/dashBoardMenu/api_provider/sideMenu_api_provider.dart';
import '/view/mrpOutput/api_provider/mrp_output_provider.dart';

class MrpOutputScreen extends StatefulWidget {
  const MrpOutputScreen({super.key});

  @override
  State<MrpOutputScreen> createState() => _MrpOutputScreenState();
}

class _MrpOutputScreenState extends State<MrpOutputScreen> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    Future.microtask(() async {
      final provider = context.read<MrpOutputProvider>();
      provider.resetScreenStateOnLoad();
      await provider.facilityDropdownApi(context, true, false);
      await provider.requirementDropdownApi(context, true, false);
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
      context.read<MrpOutputProvider>().loadMoreMrpOutput();
    }
  }

  Future<void> _onSearchTap(MrpOutputProvider provider) async {
    await provider.searchMrpOutput();
  }

  Future<void> _onCreateTap(MrpOutputProvider provider) async {
    final message = await provider.createRequirementFromSelection();
    if (!mounted || message == null) return;

    final isError =
        message != CommonString.requirementCreatedSuccess && message.isNotEmpty;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sideMenuProvider = context.read<SideMenuScreenApiProvider>();

    return CommonScreenLayout(
      selectedIndex: sideMenuProvider.mrpOutputIndex,
      appBarTitle: CommonString.mrpOutput,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Consumer<MrpOutputProvider>(
      builder: (context, provider, _) {
    final allSelected = provider.mrpList.isNotEmpty &&
        provider.selectedCount == provider.mrpList.length;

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
            child: Text(CommonString.mrpOutput, style: CommonStyle.BlackText16w600()),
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
                    _facilityField(provider),
                    _requirementTypeField(provider),
                    _productField(provider)
                  ],
                ),
              ),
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
              : provider.mrpList.isEmpty
                  ? Center(child: nodataFounddata())
                  : Column(
                      children: [
                        /// -------- TABLE -------- ///
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final availableWidth = constraints.maxWidth - 20;
                              const checkboxBase = 56.0;
                              const srNoBase = 70.0;
                              const requirementTypeBase = 180.0;
                              const productIdBase = 160.0;
                              const productNameBase = 220.0;
                              const facilityBase = 160.0;
                              const qtyBase = 110.0;
                              const planQtyBase = 110.0;
                              const baseTotal = checkboxBase +
                                  srNoBase +
                                  requirementTypeBase +
                                  productIdBase +
                                  productNameBase +
                                  facilityBase +
                                  qtyBase +
                                  planQtyBase;

                              final tableWidth = availableWidth > baseTotal
                                  ? availableWidth
                                  : baseTotal;
                              final extraWidth = tableWidth - baseTotal;
                              final requirementTypeWidth =
                                  requirementTypeBase + (extraWidth * 0.20);
                              final productIdWidth =
                                  productIdBase + (extraWidth * 0.18);
                              final productNameWidth =
                                  productNameBase + (extraWidth * 0.32);
                              final facilityWidth =
                                  facilityBase + (extraWidth * 0.16);
                              final qtyWidth = qtyBase + (extraWidth * 0.07);
                              final planQtyWidth =
                                  planQtyBase + (extraWidth * 0.07);

                              return SingleChildScrollView(
                                controller: _scrollController,
                                child: Card(
                                  elevation: 2,
                                  margin:
                                      const EdgeInsets.fromLTRB(10, 0, 10, 10),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: SizedBox(
                                      width: tableWidth,
                                      child: DataTable(
                                        columnSpacing: 0,
                                        horizontalMargin: 0,
                                        headingRowHeight: 40,
                                        dataRowHeight: 40,
                                        headingRowColor:
                                            MaterialStateColor.resolveWith(
                                          (_) => xmpTableHeader,
                                        ),
                                        border: TableBorder(
                                          verticalInside: BorderSide(
                                            color: xmpBorder,
                                            width: 0.5,
                                          ),
                                        ),
                                        columns: [
                                          DataColumn(
                                            label: SizedBox(
                                              width: checkboxBase,
                                              child: Center(
                                                child: Checkbox(
                                                  activeColor: mainColor,
                                                  value: allSelected,
                                                  onChanged: (value) {
                                                    provider.toggleSelectAll(
                                                      value ?? false,
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                          _column(CommonString.srNo, srNoBase),
                                          _column(
                                            CommonString.requirementType,
                                            requirementTypeWidth,
                                          ),
                                          _column(CommonString.productID, productIdWidth),
                                          _column(
                                              CommonString.productName, productNameWidth),
                                          _column(CommonString.facility, facilityWidth),
                                          _column(CommonString.qoh, qtyWidth),
                                          _column(CommonString.planQty, planQtyWidth),
                                        ],
                                        rows: List.generate(
                                            provider.mrpList.length, (index) {
                                          final data = provider.mrpList[index];
                                          return DataRow(
                                            color: MaterialStateProperty
                                                .resolveWith<Color?>(
                                              (_) => index.isEven
                                                  ? xmpTableAreaColor
                                                  : xmpPrimeColor,
                                            ),
                                            cells: [
                                              DataCell(
                                                SizedBox(
                                                  width: checkboxBase,
                                                  child: Center(
                                                    child: Checkbox(
                                                      activeColor: mainColor,
                                                      value: provider
                                                          .isRowSelected(index),
                                                      onChanged: (value) {
                                                        provider
                                                            .toggleRowSelection(
                                                          index,
                                                          value ?? false,
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              _cell(
                                                (index + 1).toString(),
                                                TextAlign.center,
                                                srNoBase,
                                              ),
                                              _cell(
                                                data.requirementTypeDesc ?? "",
                                                TextAlign.center,
                                                requirementTypeWidth,
                                              ),
                                              _cell(
                                                data.child ?? "",
                                                TextAlign.center,
                                                productIdWidth,
                                              ),
                                              _cell(
                                                data.productName ?? "",
                                                TextAlign.center,
                                                productNameWidth,
                                              ),
                                              _cell(
                                                data.facilityName ?? "",
                                                TextAlign.center,
                                                facilityWidth,
                                              ),
                                              _cell(
                                                data.qoh?.toString() ?? "",
                                                TextAlign.center,
                                                qtyWidth,
                                              ),
                                              _cell(
                                                data.reqQty?.toString() ?? "",
                                                TextAlign.center,
                                                planQtyWidth,
                                              ),
                                            ],
                                          );
                                        }),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        const SizedBox(height: 8),

                        /// -------- GET DETAILS -------- ///
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IgnorePointer(
                              ignoring: provider.selectedCount == 0,
                              child: Opacity(
                                opacity: provider.selectedCount == 0 ? 0.5 : 1,
                                child: XmpButton(
                                  onPressed: () => _onCreateTap(provider),
                                  textarea: CommonString.createRequirement,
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

  Widget _facilityField(MrpOutputProvider provider) {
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
        requiredfield: true,
      ),
    );
  }

  Widget _requirementTypeField(MrpOutputProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      child: XmpDropDown(
        items: provider.requirementTypeOptions,
        onChange: (val) {
          provider.updateRequirementType(val);
        },
        selectedItem: provider.searchRequirementTypeDesc,
        labeltext: CommonString.requirementType,
      ),
    );
  }

  Widget _productField(MrpOutputProvider provider) {
    return Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            CommonString.product,
            style: CommonStyle.MainText14w400(),
          ),
          const SizedBox(height: 4),
          XmpTextField(
            readOnly: true,
            style: const TextStyle(fontSize: 13),
            controller: provider.productionIdMainController,
            suffixicon: provider.productionIdMainController.text.isEmpty
                ? IconButton(
                    onPressed: () async {
                      await provider.getProductNamepopupDropdown(context);
                      if (mounted) setState(() {});
                    },
                    icon: const Icon(
                      Icons.pages,
                      size: 20,
                    ))
                : IconButton(
                    onPressed: () {
                      setState(() {
                        provider.clearSelectedProduct();
                      });
                    },
                    icon: const Icon(
                      Icons.cancel_sharp,
                      size: 20,
                    )),
          ),
        ]));
  }

  void _onSearchPressed(MrpOutputProvider provider) {
    if (provider.searchFacilityId == null ||
        provider.searchFacilityId!.isEmpty) {
      provider.showMessage(MSG_TYPE.ERROR, CommonString.pleaseSelectFacility);
      return;
    }
    _onSearchTap(provider);
  }

  DataColumn _column(String text, double width) {
    return DataColumn(
      label: SizedBox(
        width: width,
        child: Align(
          alignment: Alignment.center,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: CommonStyle.BlackText14w600(),
          ),
        ),
      ),
    );
  }

  DataCell _cell(String value, TextAlign align, double width) {
    return DataCell(
      SizedBox(
        width: width,
        child: Text(
          value,
          textAlign: align,
          overflow: TextOverflow.ellipsis,
          style: CommonStyle.BlackText14w500(),
        ),
      ),
    );
  }

}
