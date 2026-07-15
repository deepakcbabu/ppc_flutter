import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '/common_config/enum.dart';
import '/common_constants/commonstring.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/common_widgets/common_screen_layout.dart';
import '/utils/common_function.dart';
import '/utils/common_text_style.dart';
import '/utils/constrants.dart';
import '/view/dashBoardMenu/api_provider/sideMenu_api_provider.dart';
import '/view/schedule/api_provider/schedule_api_provider.dart';
import '/view/schedule/screens/add_schedule/create_schedule_dialog.dart';
import '/view/schedule/screens/edit_schedule/edit_schedule_dialog.dart';
import '/view/schedule/screens/run_mrp/run_mrp_dialog.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _isRunMrpDialogOpen = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<ScheduleProvider>().getScheduleList("");
    });
  }

  Future<void> _openRunMrpDialog() async {
    if (_isRunMrpDialogOpen) return;
    setState(() => _isRunMrpDialogOpen = true);

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const RunMrpDialog(),
    );

    if (!mounted) return;
    setState(() => _isRunMrpDialogOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final sideMenuProvider = context.read<SideMenuScreenApiProvider>();
    return CommonScreenLayout(
      selectedIndex: sideMenuProvider.partScheduleIndex,
      appBarTitle: CommonString.schedule,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message Banner
            if (provider.msgText != null && provider.msgText!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(
                    top: 10.0, left: 10.0, right: 10.0),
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
                  Text(CommonString.schedule, style: CommonStyle.BlackText16w600()),
                  Row(
                    children: [
                      XmpButton(
                        onPressed: _isRunMrpDialogOpen
                            ? () {}
                            : _openRunMrpDialog,
                        textarea: _isRunMrpDialogOpen
                            ? CommonString.runningLabel
                            : CommonString.runMRP,
                        color: _isRunMrpDialogOpen
                            ? greyDividerColor
                            : mainColor,
                        fontColor: _isRunMrpDialogOpen
                            ? blackColor
                            : whiteColor,
                      ),
                      const SizedBox(width: 10),
                      XmpButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const CreateScheduleDialog(),
                          );
                        },
                        textarea: CommonString.addSchedule,
                        color: mainColor,
                        fontColor: whiteColor,
                      ),
                    ],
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
                  : provider.scheduleList.isEmpty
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
                                  _column(CommonString.qty),
                                  _column(CommonString.edit),
                                ],
                                rows: List.generate(
                                  provider.scheduleList.length,
                                  (index) {
                                    final data =
                                        provider.scheduleList[index];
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
                                        _cell(
                                            (data.quantity ?? 0)
                                                .toString(),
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
                                                barrierDismissible:
                                                    false,
                                                builder: (_) =>
                                                    EditScheduleDialog(
                                                        data: data),
                                              );
                                            },
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
            ),
          ],
        );
      },
    );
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
