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
import '/view/plan/api_provider/plan_provider.dart';
import '/view/plan/screens/add_plan/create_plan_dialog.dart';
import '/view/plan/screens/edit_plan/edit_plan_dialog.dart';
import '/view/plan/screens/run_crp/run_crp_dialog.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  bool _isCrpRunning = false;
  bool _isMrpDataLoading = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final provider = context.read<PlanProvider>();
      await provider.getPlanList();
      await provider.getPartCodeInit();
    });
  }

  Future<void> _onGetMrpData() async {
    if (_isMrpDataLoading) return;
    setState(() => _isMrpDataLoading = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                CircularProgressIndicator(color: mainColor, strokeWidth: 2.5),
                SizedBox(width: 12),
                Text(CommonString.gettingMrpData),
              ],
            ),
          ),
        ),
      ),
    );

    final provider = context.read<PlanProvider>();
    final message = await provider.getMrpDataForPlan(planDate: "");

    if (!mounted) return;
    Navigator.pop(context);

    if (provider.msgType == MSG_TYPE.ERROR) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message ?? CommonString.failedToGetMrpData),
          backgroundColor: xmpfailureMessage,
        ),
      );
    }

    setState(() => _isMrpDataLoading = false);
  }

  Future<void> _onRunCrp() async {
    if (_isCrpRunning) return;
    setState(() => _isCrpRunning = true);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const RunCrpDialog(),
    );

    if (!mounted) return;
    setState(() => _isCrpRunning = false);

    if (result != null && result["success"] == false) {
      final message = result["message"]?.toString() ?? "CRP failed";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: xmpfailureMessage,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sideMenuProvider = context.read<SideMenuScreenApiProvider>();
    return CommonScreenLayout(
      selectedIndex: sideMenuProvider.planIndex,
      appBarTitle: CommonString.plan,
      child: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Consumer<PlanProvider>(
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
                  Text(CommonString.plan, style: CommonStyle.BlackText16w600()),
                  Row(
                    children: [
                      XmpButton(
                        onPressed: _isMrpDataLoading ? () {} : _onGetMrpData,
                        textarea: _isMrpDataLoading
                            ? CommonString.loadingLabel
                            : CommonString.getMrpData,
                        color: _isMrpDataLoading
                            ? greyDividerColor
                            : mainColor,
                        fontColor: _isMrpDataLoading
                            ? blackColor
                            : whiteColor,
                      ),
                      const SizedBox(width: 10),
                      XmpButton(
                        onPressed: _isCrpRunning ? () {} : _onRunCrp,
                        textarea:
                            _isCrpRunning ? CommonString.runningLabel : CommonString.runCRP,
                        color: _isCrpRunning ? greyDividerColor : mainColor,
                        fontColor:
                            _isCrpRunning ? blackColor : whiteColor,
                      ),
                      const SizedBox(width: 10),
                      XmpButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => const CreatePlanDialog(),
                          );
                        },
                        textarea: CommonString.addPlan,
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
                  : provider.planList.isEmpty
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
                                  _column(CommonString.planDate),
                                  _column(CommonString.schQty),
                                  _column(CommonString.rejectionPercent),
                                  _column(CommonString.planQty),
                                  _column(CommonString.priority),
                                  _column(CommonString.edit),
                                ],
                                rows: List.generate(
                                  provider.planList.length,
                                  (index) {
                                    final data =
                                        provider.planList[index];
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
                                        _cell(data.planDate ?? "",
                                            TextAlign.center),
                                        _cell(
                                            data.schQty?.toString() ??
                                                "",
                                            TextAlign.center),
                                        _cell(
                                            data.rejQty?.toString() ??
                                                "",
                                            TextAlign.center),
                                        _cell(
                                            data.planQty?.toString() ??
                                                "",
                                            TextAlign.center),
                                        _cell(
                                            data.priority?.toString() ??
                                                "",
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
                                                    EditPlanDialog(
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

