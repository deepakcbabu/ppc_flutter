import 'package:flutter/material.dart';
import '/utils/common_text_style.dart';
import 'package:provider/provider.dart';
import 'package:suja_flutter/common_themes/xmp_textfield.dart';
import 'package:suja_flutter/common_widgets/xmp_dropdown.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_themes/XmpButton.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import '/utils/constrants.dart';
import '../../api_provider/machine_mapping_api_provider.dart';
import '../../response_model/machine_mapping_response.dart';

class EditOperationDialog extends StatefulWidget {
  final MachineMapping data;

  const EditOperationDialog({super.key, required this.data});

  @override
  State<EditOperationDialog> createState() => _EditOperationDialogState();
}

class _EditOperationDialogState extends State<EditOperationDialog> {

  String? localError;

  late TextEditingController _descController;
  late TextEditingController _efficiencyController;
  late TextEditingController _setupTimeController;
  late TextEditingController _cycleTimeController;
  late TextEditingController _outputUnitsController;
  late TextEditingController _preferenceController;
  late TextEditingController _toolController;
  late TextEditingController _opTypeController;
  late TextEditingController _seqController;

  String? selectedPartId;
  String? selectedMachineId;
  String? selectedOpId;

  @override
  void initState() {
    super.initState();

    final d = widget.data;

    selectedPartId = d.partCode;
    selectedMachineId = d.machine;
    selectedOpId = d.operation;

    _descController = TextEditingController();
    _efficiencyController =
        TextEditingController(text: d.machineEfficiency?.toString() ?? "0");
    _setupTimeController =
        TextEditingController(text: d.setupTime?.toString() ?? "0");
    _cycleTimeController =
        TextEditingController(text: d.cycleTime?.toString() ?? "0");
    _outputUnitsController =
        TextEditingController(text: d.outputUnits?.toString() ?? "0");
    _preferenceController =
        TextEditingController(text: d.preference?.toString() ?? "0");
    _toolController = TextEditingController(text: d.tool ?? "");
    _opTypeController = TextEditingController(text: d.opType ?? "");
    _seqController =
        TextEditingController(text: d.seqNo?.toString() ?? "0");

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<MachineMappingProvider>();
      provider.getMachineMappingInit().then((_) {
        final part = provider.partCodeList.firstWhere(
          (e) => e.productId == selectedPartId,
          orElse: () => provider.partCodeList.first,
        );

        setState(() {
          _descController.text = part.internalName ?? "";
        });
      });
    });
  }

  @override
  void dispose() {
    _descController.dispose();
    _efficiencyController.dispose();
    _setupTimeController.dispose();
    _cycleTimeController.dispose();
    _outputUnitsController.dispose();
    _preferenceController.dispose();
    _toolController.dispose();
    _opTypeController.dispose();
    _seqController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MachineMappingProvider>(
      builder: (context, provider, child) {
        return Dialog(
          insetPadding: const EdgeInsets.all(40),
          child: SizedBox(
            width: 1000,
            height: 700,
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
                                  _buildMachineDropdown(provider),
                                  _buildLabelAndTextField(
                                      CommonString.machineEfficiency,
                                      _efficiencyController),
                                ),

                                _space(),

                                _row(
                                  _buildLabelAndTextField(
                                      CommonString.setupTime, _setupTimeController),
                                  _buildLabelAndTextField(
                                      CommonString.cycleTime, _cycleTimeController),
                                ),

                                _space(),

                                _row(
                                  _buildLabelAndTextField(
                                      CommonString.outputUnits,
                                      _outputUnitsController),
                                  _buildLabelAndTextField(
                                      CommonString.preference,
                                      _preferenceController),
                                ),

                                _space(),

                                _row(
                                  _buildLabelAndTextField(
                                      CommonString.tool, _toolController),
                                  _buildOperationDropdown(provider),
                                ),

                                _space(),

                                _row(
                                  _buildLabelAndTextField(
                                      CommonString.operationType,
                                      _opTypeController),
                                  _buildLabelAndTextField(
                                      CommonString.operationSequence,
                                      _seqController),
                                ),
                              ],
                          ),
                        ),
                ),

                _buildFooter(context, provider),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= DROPDOWNS =================

  Widget _buildPartDropdown(MachineMappingProvider provider) {
    final items = provider.partCodeList
        .map((e) => "${e.productId} - ${e.internalName ?? ''}")
        .toList();

    String? selectedLabel;

    if (selectedPartId != null) {
      final part = provider.partCodeList.firstWhere(
        (e) => e.productId == selectedPartId,
        orElse: () => provider.partCodeList.first,
      );
      selectedLabel =
          "${part.productId} - ${part.internalName ?? ''}";
    }

    return _buildDropdown(
      label: CommonString.partCode,
      items: items,
      selectedValue: selectedLabel,
      onChanged: null, // locked in edit mode
    );
  }

  Widget _buildMachineDropdown(MachineMappingProvider provider) {
    final items = provider.machineList
        .map((e) => "${e.fixedAssetId} - ${e.fixedAssetName ?? ''}")
        .toList();

    String? selectedLabel;

    if (selectedMachineId != null) {
      final m = provider.machineList.firstWhere(
        (e) => e.fixedAssetId == selectedMachineId,
        orElse: () => provider.machineList.first,
      );
      selectedLabel =
          "${m.fixedAssetId} - ${m.fixedAssetName ?? ''}";
    }

    return _buildDropdown(
      label: CommonString.machine,
      items: items,
      selectedValue: selectedLabel,
      onChanged: (val) {
        if (val != null) {
          setState(() {
            selectedMachineId = val.split(" - ").first;
          });
        }
      },
    );
  }

  Widget _buildOperationDropdown(MachineMappingProvider provider) {
    final items = provider.operationList
        .map((e) => "${e.workEffortId} - ${e.workEffortName ?? ''}")
        .toList();

    String? selectedLabel;

    if (selectedOpId != null) {
      final op = provider.operationList.firstWhere(
        (e) => e.workEffortId == selectedOpId,
        orElse: () => provider.operationList.first,
      );
      selectedLabel =
          "${op.workEffortId} - ${op.workEffortName ?? ''}";
    }

    return _buildDropdown(
      label: CommonString.operation,
      items: items,
      selectedValue: selectedLabel,
      onChanged: (val) {
        if (val != null) {
          setState(() {
            selectedOpId = val.split(" - ").first;
          });
        }
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<String> items,
    required String? selectedValue,
    required Function(String?)? onChanged,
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
          child: XmpDropDown(
            items: items,
            selectedItem: selectedValue,
            onChange: onChanged,
            readOnly: onChanged == null,
          ),
        ),
      ],
    );
  }

  Widget _buildPartDescriptionField() {
    return _buildLabelAndTextField(
        CommonString.partDescription, _descController,
        readOnly: true);
  }

  Widget _buildLabelAndTextField(
      String label, TextEditingController controller,
      {bool readOnly = false}) {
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
            readOnly: readOnly,
            filledColor: readOnly ? Colors.grey.shade100 : null,
          ),
        ),
      ],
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: xmpBorder))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(CommonString.editOperation,
              style:
                  CommonStyle.BlackText18w600()),
          IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close)),
        ],
      ),
    );
  }

  Widget _buildFooter(
      BuildContext context, MachineMappingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: xmpBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [

          // Cancel
          XmpButton(
            onPressed: () => Navigator.pop(context),
            textarea: CommonString.cancel,
            color: xmpCancelButton,
            fontColor: blackColor,
          ),

          Row(
            children: [

              // DELETE BUTTON
              XmpButton(
                color: Colors.red,
                fontColor: whiteColor,
                textarea: CommonString.delete,
                onPressed: () async {

                  final confirm = await showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(CommonString.confirmDelete),
                      content: Text(
                          CommonString.deleteOperationConfirm),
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

                  if (confirm == true) {
                    await provider.deleteMachineMapping(
                      partCode: selectedPartId!,
                      seqNo: int.tryParse(_seqController.text) ?? 0,
                    );

                    if (!mounted) return;
                    Navigator.pop(context);
                  }
                },
              ),

              const SizedBox(width: 20),

              // SAVE BUTTON
              XmpButton(
                color: mainColor,
                fontColor: whiteColor,
                textarea: CommonString.save,
                onPressed: () async {
                  setState(() => localError = null);

                  final message = await provider.updateMachineMapping(
                    partCode: selectedPartId ?? "",
                    seqNo: int.tryParse(_seqController.text) ?? 0,
                    operation: selectedOpId ?? "",
                    opType: _opTypeController.text,
                    tool: _toolController.text,
                    machine: selectedMachineId ?? "",
                    setupTime: int.tryParse(_setupTimeController.text),
                    cycleTime: int.tryParse(_cycleTimeController.text),
                    outputUnits: int.tryParse(_outputUnitsController.text),
                    machineEfficiency: int.tryParse(_efficiencyController.text),
                    preference: int.tryParse(_preferenceController.text),
                  );

                  if (message != null) {
                    if (message.toLowerCase().contains("success")) {
                      Navigator.pop(context);
                    } else {
                      setState(() {
                        localError = message;
                      });
                    }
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
