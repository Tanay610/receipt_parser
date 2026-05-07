
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receipt_parser/main.dart';
import 'package:receipt_parser/widgets/field_shell.dart';

class CorrectionField extends StatelessWidget {
  const CorrectionField({
    required this.label,
    required this.controller,
    required this.originalValue,
    required this.changed,
    required this.recentlyChanged,
    required this.lowConfidence,
    required this.saveAttempted,
    required this.onChanged,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final String originalValue;
  final bool changed;
  final bool recentlyChanged;
  final bool lowConfidence;
  final bool saveAttempted;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return FieldShell(
      label: label,
      changed: changed,
      recentlyChanged: recentlyChanged,
      originalValue: originalValue,
      lowConfidence: lowConfidence,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        onChanged: onChanged,
        decoration: fieldDecoration(
          saveAttempted: saveAttempted,
          lowConfidence: lowConfidence,
        ),
      ),
    );
  }
}
