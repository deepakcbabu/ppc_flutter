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
import '../../api_provider/schedule_api_provider.dart';
import '../../response_model/schedule_list_response.dart';

class EditScheduleDialog extends StatefulWidget {
  final PartSchedule data;

  const EditScheduleDialog({super.key, required this.data});

  @override
  State<EditScheduleDialog> createState() => _EditScheduleDialogState();
}

class _EditScheduleDialogState extends State<EditScheduleDialog> {
  late TextEditingController _quantityController;
  String? selectedPartCode;
  String? localError;

  @override
  void initState() {
    super.initState();
    selectedPartCode = widget.data.partCode;
    _quantityController = TextEditingController(
      text: widget.data.quantity?.toString() ?? "",
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScheduleProvider>().getPartCodeInit();
    });
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, provider, child) {
        return Dialog(
          insetPadding: const EdgeInsets.all(40),
          child: SizedBox(
            width: 800,
            height: 400,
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
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _buildPartDropdown(provider)),
                                  const SizedBox(width: 24),
                                  Expanded(child: _buildQuantityField()),
                                ],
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

  Widget _buildPartDropdown(ScheduleProvider provider) {
    final items = provider.partCodeList
        .map((e) => "${e.productId} - ${e.internalName ?? ''}")
        .toList();

    String? selectedLabel;
    if (selectedPartCode != null) {
      final matchList = provider.partCodeList
          .where((e) => e.productId == selectedPartCode)
          .toList();
      if (matchList.isNotEmpty) {
        selectedLabel =
            "${matchList.first.productId} - ${matchList.first.internalName ?? ''}";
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
            onChange: (val) {
              setState(() {
                selectedPartCode = val?.split(" - ").first;
              });
            },
          ),
        ),
      ],
    );
  }

  Widget _buildQuantityField() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(CommonString.quantity, style: CommonStyle.BlackText14w600()),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: XmpTextField(
            hintText: CommonString.quantity,
            controller: _quantityController,
            textInputType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: xmpBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            CommonString.editSchedule,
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
                  final provider = context.read<ScheduleProvider>();

                  if ((selectedPartCode ?? "").isEmpty) {
                    setState(() {
                      localError = CommonString.partCodeMandatory;
                    });
                    return;
                  }

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(CommonString.confirmDelete),
                      content: Text(
                        CommonString.deleteScheduleConfirm,
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(CommonString.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(CommonString.delete),
                        ),
                      ],
                    ),
                  );

                  if (confirm != true) return;

                  final message = await provider.deleteSchedule(
                    partCode: selectedPartCode!,
                  );

                  if (!mounted) return;

                  if (provider.msgType == MSG_TYPE.SUCCESS) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      localError = message ?? CommonString.failedToDeleteSchedule;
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

                  final qty = int.tryParse(_quantityController.text.trim());
                  if ((selectedPartCode ?? "").isEmpty || qty == null) {
                    setState(() {
                      localError = CommonString.partCodeAndQuantityMandatory;
                    });
                    return;
                  }

                  final provider = context.read<ScheduleProvider>();
                  final message = await provider.updateSchedule(
                    partCode: selectedPartCode!,
                    quantity: qty,
                  );

                  if (!mounted) return;

                  if (provider.msgType == MSG_TYPE.SUCCESS) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      localError = message ?? CommonString.failedToUpdateSchedule;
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
}
