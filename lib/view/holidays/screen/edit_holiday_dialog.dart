import 'package:flutter/material.dart';
import '/utils/common_text_style.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '/common_themes/xmp_textfield.dart';
import '/common_constants/commonstring.dart';
import '/common_themes/XmpButton.dart';
import '/common_themes/app_colors.dart';
import '/utils/constrants.dart';
import '../../../common_config/enum.dart';
import '../api_provider/holidays_provider.dart';
import '../response_model/holidays_response.dart';

class EditHolidayDialog extends StatefulWidget {
  final HolidayItem data;

  const EditHolidayDialog({super.key, required this.data});

  @override
  State<EditHolidayDialog> createState() => _EditHolidayDialogState();
}

class _EditHolidayDialogState extends State<EditHolidayDialog> {
  late TextEditingController _dateController;
  late TextEditingController _reasonController;
  String? localError;

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(text: widget.data.holidayDate ?? "");
    _reasonController = TextEditingController(text: widget.data.reason ?? "");
  }

  @override
  void dispose() {
    _dateController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = DateTime.tryParse(_dateController.text.trim()) ?? now;
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 20),
    );

    if (selectedDate == null) return;

    setState(() {
      _dateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HolidaysProvider>(
      builder: (context, provider, child) {
        return Dialog(
          insetPadding: const EdgeInsets.all(40),
          child: SizedBox(
            width: 700,
            height: 390,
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
                                  Expanded(child: _buildDateField()),
                                  const SizedBox(width: 24),
                                  Expanded(child: _buildReasonField()),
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

  Widget _buildDateField() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(CommonString.date, style: CommonStyle.BlackText14w600()),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: XmpTextField(
            hintText: CommonString.dateFormat,
            controller: _dateController,
            readOnly: true,
            press: _pickDate,
            suffixicon: const Icon(Icons.calendar_month_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildReasonField() {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Text(CommonString.holidayName, style: CommonStyle.BlackText14w600()),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: XmpTextField(
            hintText: CommonString.holidayName,
            controller: _reasonController,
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
            CommonString.editHoliday,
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
                  final provider = context.read<HolidaysProvider>();

                  if ((widget.data.holidayId ?? "").isEmpty) {
                    setState(() {
                      localError = CommonString.holidayIdMissing;
                    });
                    return;
                  }

                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(CommonString.confirmDelete),
                      content: Text(
                        CommonString.deleteHolidayConfirm,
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

                  final message = await provider.deleteHoliday(
                    holidayId: widget.data.holidayId!,
                  );

                  if (!mounted) return;
                  if (provider.msgType == MSG_TYPE.SUCCESS) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      localError = message ?? CommonString.failedToDeleteHoliday;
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

                  if ((widget.data.holidayId ?? "").isEmpty ||
                      _dateController.text.trim().isEmpty ||
                      _reasonController.text.trim().isEmpty) {
                    setState(() {
                      localError = CommonString.dateAndHolidayMandatory;
                    });
                    return;
                  }

                  final provider = context.read<HolidaysProvider>();
                  final message = await provider.updateHoliday(
                    holidayId: widget.data.holidayId!,
                    reason: _reasonController.text.trim(),
                    holidayDate: _dateController.text.trim(),
                  );

                  if (!mounted) return;
                  if (provider.msgType == MSG_TYPE.SUCCESS) {
                    Navigator.pop(context);
                  } else {
                    setState(() {
                      localError = message ?? CommonString.failedToUpdateHoliday;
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
