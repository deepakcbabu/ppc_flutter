import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../edit_operation/edit_operation_dialog.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/view/machineMapping/screens/add_operation/create_operation_dialog.dart';
import '/view/machineMapping/api_provider/machine_mapping_api_provider.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/utils/common_function.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';

class MachineMappingScreen extends StatefulWidget {
  const MachineMappingScreen({super.key});

  @override
  State<MachineMappingScreen> createState() => _MachineMappingScreenState();
}

class _MachineMappingScreenState extends State<MachineMappingScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final provider = context.read<MachineMappingProvider>();
      provider.getMachineMappingInit();
      provider.getMachineMappingList("");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MachineMappingProvider>(
        builder: (context, provider, _) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Message Banner
          if (provider.msgText != null && provider.msgText!.isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0),
              child: Container(
                decoration: BoxDecoration(
                  color: provider.msgType == MSG_TYPE.ERROR
                      ? xmpFailureArea
                      : xmpSuccessArea,
                  borderRadius:
                      const BorderRadius.all(Radius.circular(5.0)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      vertical: 1.0, horizontal: 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          provider.msgText!,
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
                        onPressed: () {
                          setState(() {
                            provider.msgText = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Title Bar
          Padding(
              padding: const EdgeInsets.all(10.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(CommonString.machineMapping,
                      style: CommonStyle.BlackText16w600()),
                  XmpButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const CreateOperationDialog(),
                      );
                    },
                    textarea: CommonString.addOperation,
                    color: mainColor,
                    fontColor: whiteColor,
                  ),
                ],
              ),
            ),

            // Table Area
            Expanded(
              child: provider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                          color: mainColor, strokeWidth: 2.5),
                    )
                  : provider.mappingList.isEmpty
                      ? Center(child: nodataFounddata())
                      : SingleChildScrollView(
                          child: Card(
                            elevation: 2,
                            margin:
                                const EdgeInsets.fromLTRB(10, 10, 10, 10),
                            child: LayoutBuilder(
                              builder: (context, constraints) =>
                                  SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                      minWidth: constraints.maxWidth),
                                  child: DataTable(
                                    headingRowHeight: 35,
                                    dataRowHeight: 35,
                                    columnSpacing: 32,
                                    headingRowColor:
                                        MaterialStateColor.resolveWith(
                                            (_) => xmpTableHeader),
                                    border: TableBorder(
                                      verticalInside: BorderSide(
                                          color: xmpBorder, width: 0.5),
                                    ),
                                    columns: [
                                      _column(CommonString.partCode),
                                      _column(CommonString.partDescription),
                                      _column(CommonString.machine),
                                      _column(CommonString.preference),
                                      _column(CommonString.efficiencyPercent),
                                      _column(CommonString.setupTime),
                                      _column(CommonString.cycleTime),
                                      _column(CommonString.outputPerCycle),
                                      _column(CommonString.tool),
                                      _column(CommonString.opType),
                                      _column(CommonString.operation),
                                      _column(CommonString.seqNo),
                                      _column(CommonString.edit),
                                    ],
                                    rows: List.generate(
                                        provider.mappingList.length,
                                        (index) {
                                      final data =
                                          provider.mappingList[index];
                                      return DataRow(
                                        color: MaterialStateProperty
                                            .resolveWith<Color?>(
                                          (_) => index.isEven
                                              ? xmpTableAreaColor
                                              : xmpPrimeColor,
                                        ),
                                        cells: [
                                          _cell(data.partCode ?? "",
                                              TextAlign.left),
                                          _cell(
                                              data.partDescription ?? "",
                                              TextAlign.left),
                                          _cell(data.machineName ?? "",
                                              TextAlign.left),
                                          _cell(
                                              data.preference?.toString() ??
                                                  "0",
                                              TextAlign.center),
                                          _cell(
                                              "${data.machineEfficiency ?? 0}%",
                                              TextAlign.center),
                                          _cell(
                                              "${data.setupTime ?? 0} min",
                                              TextAlign.center),
                                          _cell(
                                              "${data.cycleTime ?? 0} sec",
                                              TextAlign.center),
                                          _cell(
                                              data.outputUnits?.toString() ??
                                                  "0",
                                              TextAlign.center),
                                          _cell(data.tool ?? "-",
                                              TextAlign.left),
                                          _cell(data.opType ?? "-",
                                              TextAlign.left),
                                          _cell(
                                              data.operationName ?? "-",
                                              TextAlign.left),
                                          _cell(
                                              data.seqNo?.toString() ??
                                                  "0",
                                              TextAlign.center),
                                          DataCell(
                                            IconButton(
                                              icon: const Icon(
                                                  Icons.edit_outlined,
                                                  size: 18,
                                                  color: mainColor),
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (_) =>
                                                      EditOperationDialog(
                                                          data: data),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      );
                                    }),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
            ),
          ],
        );
      });
  }

  DataColumn _column(String label) {
    return DataColumn(
      label: Text(label, style: CommonStyle.BlackText14w600()),
    );
  }

  DataCell _cell(String value, TextAlign align) {
    return DataCell(
      Text(value,
          textAlign: align,
          overflow: TextOverflow.ellipsis,
          style: CommonStyle.BlackText14w500()),
    );
  }
}
