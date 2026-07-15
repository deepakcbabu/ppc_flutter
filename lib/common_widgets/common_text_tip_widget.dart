// ignore_for_file: unnecessary_null_comparison

import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:suja_flutter/common_themes/app_colors.dart';
import 'package:suja_flutter/utils/common_text_style.dart';

class XmpMultiSelectDropdown<T> extends StatefulWidget {
  final String labelText;
  final List<T> items;
  final String Function(T) itemAsString;
  final Function(List<T>) onChange;
  final List<T>? selectedItems;
  final bool requiredField;
  final double? maxHeight;

  const XmpMultiSelectDropdown({
    super.key,
    required this.labelText,
    required this.items,
    required this.itemAsString,
    required this.onChange,
    this.selectedItems,
    this.requiredField = false,
    this.maxHeight,
  });

  @override
  State<XmpMultiSelectDropdown<T>> createState() =>
      _XmpMultiSelectDropdownState<T>();
}

class _XmpMultiSelectDropdownState<T> extends State<XmpMultiSelectDropdown<T>> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🔹 Label Text
        if (widget.labelText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: RichText(
              text: TextSpan(
                text: widget.labelText,
                style: CommonStyle.MainText14w400(),
                children: [
                  if (widget.requiredField)
                    TextSpan(
                      text: " *",
                      style: TextStyle(color: xmpfailureMessage),
                    ),
                ],
              ),
            ),
          ),
        DropdownSearch<T>.multiSelection(
          items: widget.items,
          selectedItems: widget.selectedItems ?? [],
          itemAsString: widget.itemAsString,
          popupProps: PopupPropsMultiSelection.menu(
            showSearchBox: true,
            searchFieldProps: const TextFieldProps(
              autofocus: true,
              showCursor: true,
              decoration: InputDecoration(
                hintText: "Search...",
                border: OutlineInputBorder(),
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
            constraints: BoxConstraints(
              minHeight: 100,
              maxHeight: widget.maxHeight ?? 300,
            ),
          ),
          dropdownDecoratorProps: const DropDownDecoratorProps(
            dropdownSearchDecoration: InputDecoration(
              border: OutlineInputBorder(),
              isDense: true,
              suffixIcon: Icon(Icons.arrow_drop_down),
            ),
          ),
          onChanged: widget.onChange,
        ),
      ],
    );
  }
}
