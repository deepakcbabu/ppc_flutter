import 'package:flutter/material.dart';
import 'package:suja_flutter/common_constants/commonstring.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import 'package:provider/provider.dart';
import '../../../../common_config/enum.dart';
import '../../api_provider/plan_provider.dart';

class RunCrpDialog extends StatefulWidget {
  const RunCrpDialog({super.key});

  @override
  State<RunCrpDialog> createState() => _RunCrpDialogState();
}

class _RunCrpDialogState extends State<RunCrpDialog> {
  static const List<String> _messages = [
    CommonString.crpPreparingData,
    CommonString.crpOrderingPriority,
    CommonString.crpCalculatingWorkDays,
    CommonString.crpCalculatingCapacity,
    CommonString.crpCalculatingQuantity,
    CommonString.crpUpdatingBalance,
    CommonString.crpCheckingShortfall,
    CommonString.crpCalculatingStartDate,
    CommonString.crpUpdatingEndDate,
    CommonString.completed,
  ];
  String? _apiError;
  String _currentMessage = _messages.first;
  double _targetProgress = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runFlow();
    });
  }

  Future<void> _runFlow() async {
    final provider = context.read<PlanProvider>();
    final Future<String?> apiFuture = provider.runCrp();

    for (int i = 0; i < _messages.length; i++) {
      if (!mounted) return;

      setState(() {
        _currentMessage = _messages[i];
        _targetProgress = (i + 1) / _messages.length;
      });

      await Future.delayed(const Duration(seconds: 3));
    }

    final message = await apiFuture;
    if (!mounted) return;

    if (provider.msgType == MSG_TYPE.SUCCESS) {
      await provider.getPlanList();
      Navigator.pop(context);
    } else {
      // SHOW ERROR INSIDE POPUP
      setState(() {
        _apiError = message ?? CommonString.crpFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          width: 600,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                CommonString.runningCRP,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              if (_apiError != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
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
                            _apiError!,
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
              Text(
                _currentMessage,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 20),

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
                          style: const TextStyle(
                              fontWeight: FontWeight.w600),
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
    );
  }
}
