import 'package:flutter/material.dart';
import '/utils/common_text_style.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:suja_flutter/common_themes/xmp_textfield.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_themes/XmpButton.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import '/utils/constrants.dart';
import '../../../../common_config/enum.dart';
import '../../api_provider/plan_provider.dart';
import '../../response_model/plan_response_model.dart';

class EditPlanDialog extends StatefulWidget {
  final PlanList data;

  const EditPlanDialog({super.key, required this.data});

  @override
  State<EditPlanDialog> createState() => _EditPlanDialogState();
}

class _EditPlanDialogState extends State<EditPlanDialog> {
  late TextEditingController _descController;
  late TextEditingController _partCodeController;
  late TextEditingController _planDateController;
  late TextEditingController _schQtyController;
  late TextEditingController _rejQtyController;
  late TextEditingController _planQtyController;
  late TextEditingController _priorityController;

  String? localError;

  int? _toIntOrNull(String value) {
    final text = value.trim();
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  @override
  void initState() {
    super.initState();
    final d = widget.data;
    final provider = context.read<PlanProvider>();

    _partCodeController = TextEditingController(text: d.partCode ?? "");
    _descController =
        TextEditingController(text: provider.getPartDescription(d.partCode));
    _planDateController = TextEditingController(text: d.planDate ?? "");
    _schQtyController =
        TextEditingController(text: d.schQty?.toString() ?? "");
    _rejQtyController =
        TextEditingController(text: d.rejQty?.toString() ?? "");
    _planQtyController =
        TextEditingController(text: d.planQty?.toString() ?? "");
    _priorityController =
        TextEditingController(text: d.priority?.toString() ?? "");

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await provider.getPartCodeInit();
      if (!mounted) return;
      setState(() {
        _descController.text = provider.getPartDescription(d.partCode);
      });
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    _partCodeController.dispose();
    _planDateController.dispose();
    _schQtyController.dispose();
    _rejQtyController.dispose();
    _planQtyController.dispose();
    _priorityController.dispose();
    super.dispose();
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
                                _buildReadOnlyField(CommonString.partCode, _partCodeController),
                                _buildReadOnlyField(
                                    CommonString.partDescription, _descController),
                              ),
                              _space(),
                              _row(
                                _buildReadOnlyField(CommonString.planDate, _planDateController),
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

  Widget _buildReadOnlyField(String label, TextEditingController controller) {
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
            readOnly: true,
            filledColor: Colors.grey.shade100,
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
            CommonString.editPlan,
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
        border: Border(top: BorderSide(color: xmpBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          XmpButton(
            onPressed: () => Navigator.pop(context),
            textarea: CommonString.cancel,
            color: xmpCancelButton,
            fontColor: blackColor,
          ),
          Row(
            children: [
              XmpButton(
                color: Colors.red,
                fontColor: whiteColor,
                textarea: CommonString.delete,
                onPressed: () async {
                  setState(() => localError = null);
                  final provider = context.read<PlanProvider>();

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text(CommonString.confirmDelete),
                      content: const Text(
                        CommonString.deletePlanConfirm,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text(CommonString.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(CommonString.delete),
                        ),
                      ],
                    ),
                  );

                  if (confirm != true) return;

                  final message = await provider.deletePlan(
                    partCode: _partCodeController.text.trim(),
                    planDate: _planDateController.text.trim(),
                  );

                  if (!mounted) return;
                  if (provider.msgType == MSG_TYPE.SUCCESS) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      localError = message ?? CommonString.failedToDeletePlan;
                    });
                  }
                },
              ),
              const SizedBox(width: 20),
              XmpButton(
                color: mainColor,
                fontColor: whiteColor,
                textarea: CommonString.save,
                onPressed: () async {
                  setState(() => localError = null);
                  final provider = context.read<PlanProvider>();

                  if (_partCodeController.text.trim().isEmpty ||
                      _planDateController.text.trim().isEmpty) {
                    setState(() {
                      localError = CommonString.partCodeAndPlanDateMandatory;
                    });
                    return;
                  }

                  final message = await provider.updatePlan(
                    partCode: _partCodeController.text.trim(),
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
                      localError = message ?? CommonString.failedToUpdatePlan;
                    });
                  }
                },
              ),
            ],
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
