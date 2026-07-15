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


class CreateOperationDialog extends StatefulWidget {
  const CreateOperationDialog({super.key});

  @override
  State<CreateOperationDialog> createState() => _CreateOperationDialogState();
}

class _CreateOperationDialogState extends State<CreateOperationDialog> {
  String? localError;
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _efficiencyController =
      TextEditingController();
  final TextEditingController _setupTimeController =
      TextEditingController();
  final TextEditingController _cycleTimeController =
      TextEditingController();
  final TextEditingController _outputUnitsController =
      TextEditingController();
  final TextEditingController _preferenceController =
      TextEditingController();
  final TextEditingController _toolController = TextEditingController();
  final TextEditingController _opTypeController = TextEditingController();
  final TextEditingController _seqController =
      TextEditingController();

  String? selectedPartId;
  String? selectedMachineId;
  String? selectedOpId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MachineMappingProvider>().getMachineMappingInit();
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
                                  _buildLabelAndTextField(
                                      CommonString.partDescription,
                                      _descController,
                                      readOnly: true),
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
                                  _buildLabelAndTextField(CommonString.outputUnits,
                                      _outputUnitsController),
                                  _buildLabelAndTextField(
                                      CommonString.preference, _preferenceController),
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
                                      CommonString.operationType, _opTypeController),
                                  _buildLabelAndTextField(
                                      CommonString.operationSequence, _seqController),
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
      onChanged: (val) {
        setState(() {
          if (val == null) {
            selectedPartId = null;
            _descController.text = "";
          } else {
            // Extract only ID
            final id = val.split(" - ").first;
            selectedPartId = id;

            // Find selected part
            final selectedPart = provider.partCodeList.firstWhere(
              (e) => e.productId == id,
            );

            // Auto-fill description
            _descController.text = selectedPart.internalName ?? "";
          }
        });
      },
    );
  }

  Widget _buildMachineDropdown(MachineMappingProvider provider) {
    final items = provider.machineList
        .map((e) => "${e.fixedAssetId} - ${e.fixedAssetName ?? ''}")
        .toList();

    String? selectedLabel;

    if (selectedMachineId != null) {
      final machine = provider.machineList.firstWhere(
        (e) => e.fixedAssetId == selectedMachineId,
        orElse: () => provider.machineList.first,
      );
      selectedLabel =
          "${machine.fixedAssetId} - ${machine.fixedAssetName ?? ''}";
    }

    return _buildDropdown(
      label: CommonString.machine,
      items: items,
      selectedValue: selectedLabel,
      onChanged: (val) {
        setState(() {
          if (val == null) {
            selectedMachineId = null;
          } else {
            selectedMachineId = val.split(" - ").first;
          }
        });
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
        setState(() {
          if (val == null) {
            selectedOpId = null;
          } else {
            selectedOpId = val.split(" - ").first;
          }
        });
      },
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<String> items,
    required String? selectedValue,
    required Function(String?) onChanged,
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
          ),
        ),
      ],
    );
  }

  // ================= TEXTFIELD =================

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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: xmpBorder))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(CommonString.createOperation,
              style: CommonStyle.BlackText18w600()),
          IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close)),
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
              fontColor: blackColor),
          XmpButton(
            color: mainColor,
            fontColor: whiteColor,
            textarea: CommonString.save,
            onPressed: () async {
              setState(() => localError = null);

              final provider = context.read<MachineMappingProvider>();

              final message = await provider.addMachineMapping(
                partCode: selectedPartId ?? "",
                seqNo: int.tryParse(_seqController.text) ?? 0,
                operation: selectedOpId ?? "",
                opType: _opTypeController.text,
                tool: _toolController.text,
                machine: selectedMachineId ?? "",
                setupTime: int.tryParse(_setupTimeController.text) ?? 0,
                cycleTime: int.tryParse(_cycleTimeController.text) ?? 0,
                outputUnits: int.tryParse(_outputUnitsController.text) ?? 0,
                machineEfficiency: int.tryParse(_efficiencyController.text) ?? 0,
                preference: int.tryParse(_preferenceController.text) ?? 0,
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
    );
  }
}
