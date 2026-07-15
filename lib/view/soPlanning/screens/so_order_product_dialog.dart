import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/common_responsive/responsive.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/common_themes/xmp_textfield.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/soPlanning/api_provider/so_planning_provider.dart';
import '/view/soPlanning/response_model/so_order_product_list_model.dart';

class SoOrderProductDialog extends StatefulWidget {
  final List<OrderProductModel> products;

  const SoOrderProductDialog({
    super.key,
    required this.products,
  });

  @override
  State<SoOrderProductDialog> createState() => _SoOrderProductDialogState();
}

class _SoOrderProductDialogState extends State<SoOrderProductDialog> {
  final List<ProductScheduleModel> _scheduleRows = [];
  final List<TextEditingController> _rejectionControllers = [];

  bool _selectAll = false;

  @override
  void initState() {
    super.initState();
    final planDate =
        "${DateFormat("yyyy-MM-dd").format(DateTime.now())} 00:00:00";

    for (final item in widget.products) {
      _scheduleRows.add(
        ProductScheduleModel(
          partCode: item.partCode,
          partDescription: item.partDescription,
          schQty: item.quantity,
          rejectionPercent: 0,
          planDate: planDate,
          priority: 0,
          isSelected: false,
        ),
      );
      _rejectionControllers.add(TextEditingController(text: "0"));
    }
  }

  @override
  void dispose() {
    for (final controller in _rejectionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggleSelectAll(bool? value) {
    setState(() {
      _selectAll = value ?? false;
      for (var row in _scheduleRows) {
        row.isSelected = _selectAll;
      }
    });
  }

  void _updateSelectAllState() {
    _selectAll = _scheduleRows.every((e) => e.isSelected);
  }

  @override
  Widget build(BuildContext context) {
    final width = XmpResponsive.isDesktop(context)
        ? 1100.0
        : XmpResponsive.isTablet(context)
            ? 900.0
            : MediaQuery.of(context).size.width * 0.95;

    return Consumer<SoPlanningProvider>(
      builder: (context, provider, _) {
        return Dialog(
          insetPadding: const EdgeInsets.all(24),
          child: SizedBox(
            width: width,
            height: 560,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(CommonString.scheduleProducts,
                          style: CommonStyle.BlackText18w600()),
                      IconButton(
                        onPressed: () => Navigator.pop(context, false),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 14, // ðŸ”¥ reduced from default 56
                        horizontalMargin: 12, // ðŸ”¥ reduced from default 24
                        headingRowHeight: 34,
                        dataRowHeight: 34,
                        headingRowColor: MaterialStateColor.resolveWith(
                            (_) => xmpTableHeader),
                        border: TableBorder(
                          verticalInside:
                              BorderSide(color: xmpBorder, width: 0.5),
                        ),
                        columns: [
                          _column(CommonString.partCode, width: 110),
                          _column(CommonString.partDescription),
                          _column(CommonString.planDate, width: 110),
                          _column(CommonString.schQtyShort, width: 80),
                          _column(CommonString.rejectionPercent, width: 100),
                          _column(CommonString.planQty, width: 90),
                          _column(CommonString.priority, width: 80),
                          DataColumn(
                            label: SizedBox(
                              width: 90,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(CommonString.all),
                                  const SizedBox(width: 4),
                                  Checkbox(
                                    activeColor: mainColor,
                                    value: _selectAll,
                                    onChanged: _toggleSelectAll,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        rows: List.generate(
                          _scheduleRows.length,
                          (index) {
                            final row = _scheduleRows[index];

                            return DataRow(
                              color: MaterialStateProperty.resolveWith<Color?>(
                                (_) => index.isEven
                                    ? xmpTableAreaColor
                                    : xmpPrimeColor,
                              ),
                              cells: [
                                _cell(row.partCode, TextAlign.left, width: 110),
                                _cell(row.partDescription, TextAlign.left),
                                _cell(CommonStyle.toUiDate(row.planDate.split(" ").first),
                                    TextAlign.center,
                                    width: 110),
                                _cell(row.schQty.toString(), TextAlign.center,
                                    width: 80),
                                DataCell(
                                  SizedBox(
                                    width: 100,
                                    height: 32,
                                    child: XmpTextField(
                                      controller: _rejectionControllers[index],
                                      textInputType:
                                          const TextInputType.numberWithOptions(
                                              decimal: true),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'^\d*\.?\d{0,2}$'),
                                        )
                                      ],
                                      align: TextAlign.center,
                                      onChanged: (val) {
                                        setState(() {
                                          row.rejectionPercent =
                                              double.tryParse(val.trim()) ?? 0;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                _cell(row.planQtyDisplay, TextAlign.center,
                                    width: 90),
                                _cell(row.priority.toString(), TextAlign.center,
                                    width: 80),
                                DataCell(
                                  SizedBox(
                                    width: 70,
                                    child: Checkbox(
                                      activeColor: mainColor,
                                      value: row.isSelected,
                                      onChanged: (value) {
                                        setState(() {
                                          row.isSelected = value ?? false;
                                          _updateSelectAllState();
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

                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      XmpButton(
                        onPressed: () => Navigator.pop(context, false),
                        textarea: CommonString.cancel,
                        color: xmpCancelButton,
                        fontColor: blackColor,
                      ),
                      const SizedBox(width: 10),
                      IgnorePointer(
                        ignoring: !_hasSelection || provider.isLoading,
                        child: Opacity(
                          opacity:
                              _hasSelection && !provider.isLoading ? 1 : 0.5,
                          child: XmpButton(
                            onPressed: () async {
                              await provider.createPartSchedule(_scheduleRows);
                              if (!mounted) return;
                              if (provider.msgType == MSG_TYPE.SUCCESS) {
                                for (final row in _scheduleRows) {
                                  row.isSelected = false;
                                }
                                _selectAll = false;
                                Navigator.pop(context, true);
                              }
                            },
                            textarea: provider.isLoading
                                ? CommonString.schedulingLabel
                                : CommonString.schedule,
                            color: mainColor,
                            fontColor: whiteColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  bool get _hasSelection => _scheduleRows.any((e) => e.isSelected);

  DataColumn _column(String text, {double? width}) {
  return DataColumn(
    label: width == null
        ? Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: CommonStyle.BlackText14w600(),
            ),
          )
        : SizedBox(
            width: width,
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: CommonStyle.BlackText14w600(),
              ),
            ),
          ),
  );
}
DataCell _cell(String value, TextAlign align, {double? width}) {
  return DataCell(
    width == null
        ? Text(
            value,
            textAlign: align,
            style: CommonStyle.BlackText14w500(),
          )
        : SizedBox(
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
