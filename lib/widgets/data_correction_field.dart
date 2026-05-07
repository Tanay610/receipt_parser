
import 'package:flutter/material.dart';
import 'package:receipt_parser/main.dart';
import 'package:receipt_parser/widgets/field_shell.dart';

class DateCorrectionField extends StatelessWidget {
  const DateCorrectionField({
    required this.controller,
    required this.originalValue,
    required this.changed,
    required this.recentlyChanged,
    required this.lowConfidence,
    required this.onPicked,
    super.key,
  });

  final TextEditingController controller;
  final String originalValue;
  final bool changed;
  final bool recentlyChanged;
  final bool lowConfidence;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    return FieldShell(
      label: 'Date',
      changed: changed,
      recentlyChanged: recentlyChanged,
      originalValue: originalValue,
      lowConfidence: lowConfidence,
      child: TextFormField(
        controller: controller,
        decoration: fieldDecoration(lowConfidence: lowConfidence).copyWith(
          hintText: 'YYYY-MM-DD',
          suffixIcon: IconButton(
            tooltip: 'Pick date',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () async {
              final now = DateTime.now();
              final initial = DateTime.tryParse(controller.text) ?? now;
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime(now.year + 1),
                initialDate: initial,
              );
              if (picked != null) {
                final value = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                controller.text = value;
                onPicked(value);
              }
            },
          ),
        ),
        onChanged: onPicked,
      ),
    );
  }
}
