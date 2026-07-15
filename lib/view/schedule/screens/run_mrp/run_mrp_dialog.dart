import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import '../../../../common_config/enum.dart';
import '../../api_provider/schedule_api_provider.dart';

class RunMrpDialog extends StatefulWidget {
  const RunMrpDialog({super.key});

  @override
  State<RunMrpDialog> createState() => _RunMrpDialogState();
}

class _RunMrpDialogState extends State<RunMrpDialog> {
  static const List<String> _statusMessages = [
    CommonString.mrpBuildingBom,
    CommonString.mrpUpdatingDemand,
    CommonString.mrpCheckingStock,
    CommonString.mrpUpdatingSubDemand,
    CommonString.mrpUpdatingSubStock,
    CommonString.mrpCalculatingReq,
  ];

  String _currentMessage = _statusMessages.first;
  double _targetProgress = 0;
  bool _isProcessing = true;
  bool _isError = false;
  String? _resultMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runFlow();
    });
  }

  Future<void> _runFlow() async {
    final provider = context.read<ScheduleProvider>();
    final Future<String?> apiFuture = provider.runMrp();

    for (int i = 0; i < _statusMessages.length; i++) {
      if (!mounted) return;
      setState(() {
        _currentMessage = _statusMessages[i];
        _targetProgress = (i + 1) / _statusMessages.length;
      });
      await Future.delayed(const Duration(seconds: 3));
    }

    final apiMessage = await apiFuture;
    if (!mounted) return;

    if (provider.msgType == MSG_TYPE.SUCCESS) {
      await provider.getPartScheduleList("");
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _isError = false;
        _targetProgress = 1;
        _resultMessage = apiMessage ?? CommonString.mrpCompletedSuccess;
      });

      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      Navigator.pop(context);
    } else {
      setState(() {
        _isProcessing = false;
        _isError = true;
        _resultMessage = apiMessage ?? CommonString.mrpFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.9;
    final dialogWidth = width > 600 ? 600.0 : width;

    return WillPopScope(
      onWillPop: () async => !_isProcessing,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: SizedBox(
          width: dialogWidth,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      CommonString.runningMRP,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: _isProcessing
                          ? null
                          : () {
                              Navigator.pop(context);
                            },
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  _isProcessing ? _currentMessage : (_isError ? '' : (_resultMessage ?? '')),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (_isError) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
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
                              _resultMessage ?? CommonString.mrpFailed,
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
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _targetProgress),
                  duration: const Duration(milliseconds: 2800),
                  builder: (context, value, child) {
                    final percent = (value * 100).clamp(0, 100).toInt();
                    return Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: value,
                            minHeight: 8,
                            color: const Color.fromARGB(192, 34, 111, 173),
                            backgroundColor: Colors.grey.shade300,
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 44,
                          child: Text(
                            "$percent%",
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
