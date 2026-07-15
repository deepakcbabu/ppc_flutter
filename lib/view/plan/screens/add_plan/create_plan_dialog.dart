import 'package:flutter/material.dart';
import '/utils/common_text_style.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:suja_flutter/common_themes/xmp_textfield.dart';
import 'package:suja_flutter/common_widgets/xmp_dropdown.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_themes/XmpButton.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import '/utils/constrants.dart';
import '../../../../common_config/enum.dart';
import '../../api_provider/plan_provider.dart';

class CreatePlanDialog extends StatefulWidget {
  const CreatePlanDialog({super.key});

  @override
  State<CreatePlanDialog> createState() => _CreatePlanDialogState();
}

class _CreatePlanDialogState extends State<CreatePlanDialog> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _planDateController = TextEditingController();
  final TextEditingController _schQtyController = TextEditingController();
  final TextEditingController _rejQtyController = TextEditingController();
  final TextEditingController _planQtyController = TextEditingController();
  final TextEditingController _priorityController = TextEditingController();

  String? selectedPartCode;
  String? localError;
  DateTime? selectedDateTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlanProvider>().getPartCodeInit();
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    _planDateController.dispose();
    _schQtyController.dispose();
    _rejQtyController.dispose();
    _planQtyController.dispose();
    _priorityController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 20),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime ?? now),
    );

    if (time == null) return;

    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
      0,
    );

    setState(() {
      selectedDateTime = selected;
      _planDateController.text = _formatDateTime(selected);
    });
  }

  String _formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, "0");
    final m = dt.month.toString().padLeft(2, "0");
    final d = dt.day.toString().padLeft(2, "0");
    final h = dt.hour.toString().padLeft(2, "0");
    final min = dt.minute.toString().padLeft(2, "0");
    return "$y-$m-$d $h:$min:00";
  }

  int? _toIntOrNull(String value) {
    final text = value.trim();
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlanProvider>(
      builder: (context, provider, child) {
        return Dialog(
          insetPadding: const EdgeInsets.all(40),
          child: SizedBox(
            width: 1000,
            height: 620,
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator(color: mainColor, strokeWidth: 2.5))
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(30),
                          child: Column(
                            children: [
                              if (localError != null)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 20),
                                  decoration: BoxDecoration(
                                    color: xmpFailureArea,
                                    borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 1.0, horizontal: 16.0),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            localError!,
                                            style: TextStyle(
                                              color: xmpfailureMessage,
                                              fontSize: 12.0,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(
                                            Icons.close,
                                            color: xmpfailureMessage,
                                            size: 15.0,
                                          ),
                                          onPressed: () {
                                            setState(() => localError = null);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              _row(
                                _buildPartDropdown(provider),
                                _buildPartDescriptionField(),
                              ),
                              _space(),
                              _row(
                                _buildDateField(),
                                _buildTextField(
                                  CommonString.scheduledQuantity,
                                  _schQtyController,
                                  numeric: true,
                                ),
                              ),
                              _space(),
                              _row(
                                _buildTextField(
                                  CommonString.rejectionPercent,
                                  _rejQtyController,
                                  numeric: true,
                                ),
                                _buildTextField(
                                  CommonString.planQuantity,
                                  _planQtyController,
                                  numeric: true,
                                ),
                              ),
                              _space(),
                              _row(
                                _buildTextField(
                                  CommonString.priority,
                                  _priorityController,
                                  numeric: true,
                                ),
                                const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                ),
                _buildFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPartDropdown(PlanProvider provider) {
    final items = provider.partCodeList
        .map((e) => "${e.productId} - ${e.internalName ?? ''}")
        .toList();
    String? selectedLabel;

    if (selectedPartCode != null) {
      final matched =
          provider.partCodeList.where((e) => e.productId == selectedPartCode);
      if (matched.isNotEmpty) {
        final part = matched.first;
        selectedLabel = "${part.productId} - ${part.internalName ?? ''}";
      }
    }

    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(CommonString.partCode, style: CommonStyle.BlackText14w600()),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: XmpDropDown(
            items: items,
            selectedItem: selectedLabel,
            onChange: (value) {
              final id = value?.split(" - ").first;
              setState(() {
                selectedPartCode = id;
                _descController.text = provider.getPartDescription(id);
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPartDescriptionField() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(CommonString.partDescription, style: CommonStyle.BlackText14w600()),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: XmpTextField(
            hintText: CommonString.partDescription,
            controller: _descController,
            readOnly: true,
            filledColor: Colors.grey.shade100,
          ),
        ),
      ],
    );
  }

  Widget _buildDateField() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(CommonString.planDate, style: CommonStyle.BlackText14w600()),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: XmpTextField(
            hintText: CommonString.dateTimeFormat,
            controller: _planDateController,
            readOnly: true,
            press: _pickDateTime,
            suffixicon: const Icon(Icons.calendar_month_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool numeric = false,
  }) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(label, style: CommonStyle.BlackText14w600()),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: XmpTextField(
            hintText: label,
            controller: controller,
            textInputType: numeric ? TextInputType.number : TextInputType.text,
            inputFormatters:
                numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: xmpBorder))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            CommonString.createPlan,
            style: CommonStyle.BlackText18w600(),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          border: Border(top: BorderSide(color: xmpBorder))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          XmpButton(
            onPressed: () => Navigator.pop(context),
            textarea: CommonString.cancel,
            color: xmpCancelButton,
            fontColor: blackColor,
          ),
          XmpButton(
            color: mainColor,
            fontColor: whiteColor,
            textarea: CommonString.save,
            onPressed: () async {
              setState(() => localError = null);

              if ((selectedPartCode ?? "").isEmpty ||
                  _planDateController.text.trim().isEmpty) {
                setState(() {
                  localError = CommonString.partCodeAndPlanDateMandatory;
                });
                return;
              }

              final provider = context.read<PlanProvider>();
              final message = await provider.createPlan(
                partCode: selectedPartCode!,
                planDate: _planDateController.text.trim(),
                schQty: _toIntOrNull(_schQtyController.text),
                rejQty: _toIntOrNull(_rejQtyController.text),
                planQty: _toIntOrNull(_planQtyController.text),
                priority: _toIntOrNull(_priorityController.text),
              );

              if (!mounted) return;
              if (provider.msgType == MSG_TYPE.SUCCESS) {
                Navigator.pop(context);
              } else {
                setState(() {
                  localError = message ?? CommonString.failedToCreatePlan;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _row(Widget left, Widget right) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 24),
        Expanded(child: right),
      ],
    );
  }

  Widget _space() => const SizedBox(height: 20);
}
