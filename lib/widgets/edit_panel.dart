
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receipt_parser/main.dart';
import 'package:receipt_parser/models/receipt_data_model.dart';
import 'package:receipt_parser/widgets/correction_field.dart';
import 'package:receipt_parser/widgets/data_correction_field.dart';
import 'package:receipt_parser/widgets/list_item_editor.dart';
import 'package:receipt_parser/widgets/notice_banner.dart';
import 'package:receipt_parser/widgets/save_bar.dart';
import 'package:http/http.dart' as http;


class EditPanel extends StatefulWidget {
  const EditPanel({
    required this.receipt,
    required this.original,
    required this.rawFallback,
    required this.banner,
    required this.previewBytes,
    required this.onChanged,
    required this.onSaved,
    super.key,
  });

  final ReceiptData receipt;
  final ReceiptData original;
  final String? rawFallback;
  final String? banner;
  final Uint8List? previewBytes;
  final VoidCallback onChanged;
  final VoidCallback onSaved;

  @override
  State<EditPanel> createState() => _EditPanelState();
}

class _EditPanelState extends State<EditPanel> {
  final _formKey = GlobalKey<FormState>();
  bool _saveAttempted = false;
  bool _saving = false;
  final Set<String> _recentlyChanged = {};
  final Map<String, TextEditingController> _controllers = {};

  bool get _lowConfidence => (widget.original.confidence ?? 1) < 0.7;

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controller(String key, String value) {
    final existing = _controllers[key];
    if (existing != null) return existing;
    return _controllers[key] = TextEditingController(text: value);
  }

  void _markChanged(String key) {
    _recentlyChanged.add(key);
    widget.onChanged();
    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _recentlyChanged.remove(key));
      }
    });
  }

  bool _isChanged(String key, Object? current, Object? original) => current != original;

  bool _isValid() {
    final merchantOk = (widget.receipt.merchant ?? '').trim().isNotEmpty;
    final totalOk = widget.receipt.total != null;
    final itemsOk = widget.receipt.lineItems.every((item) {
      final bothEmpty = item.name.trim().isEmpty && item.amount == null;
      return bothEmpty || (item.name.trim().isNotEmpty && item.amount != null);
    });
    return merchantOk && totalOk && itemsOk;
  }

Future<void> _save() async {
  setState(() => _saveAttempted = true);
  if (!_isValid() || !(_formKey.currentState?.validate() ?? false)) return;
  setState(() => _saving = true);
  
  try {
    final response = await http.post(
      Uri.parse('$apiBase/save'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(widget.receipt.toJson()),
    );
    
    if (response.statusCode == 200) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt saved locally.')),
      );
      widget.onSaved();
    } else {
      _showError('Save failed. Please check the highlighted fields.');
    }
  } catch (_) {
    _showError('Save failed. Is the backend running?');
  } finally {
    if (mounted) setState(() => _saving = false);
  }
}
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _isValid() && !_saving;
    return Form(
      key: _formKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 980;
          final editor = _editor(context);
          final side = _sidePanel(context);
          return Column(
            children: [
              if (widget.banner != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: NoticeBanner(text: widget.banner!, tone: NoticeTone.warn),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 92),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: wide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 7, child: editor),
                                const SizedBox(width: 20),
                                Expanded(flex: 3, child: side),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [side, const SizedBox(height: 16), editor],
                            ),
                    ),
                  ),
                ),
              ),
              SaveBar(
                enabled: canSave,
                saving: _saving,
                onSave: _save,
                showValidation: _saveAttempted && !canSave,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sidePanel(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.previewBytes != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFD8DEE8)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.memory(widget.previewBytes!, height: 250, fit: BoxFit.contain),
              ),
            ),
          ),
        if (widget.rawFallback != null && widget.rawFallback!.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 12),
            collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            backgroundColor: Colors.white,
            collapsedBackgroundColor: Colors.white,
            title: const Text('Raw LLM output'),
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: SelectableText(widget.rawFallback!),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _editor(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Correct extracted details',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Every field is editable. Changed values are marked until saved.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: const Color(0xFF5B6472)),
        ),
        const SizedBox(height: 20),
        CorrectionField(
          label: 'Merchant',
          controller: _controller('merchant', widget.receipt.merchant ?? ''),
          originalValue: widget.original.merchant ?? '',
          changed: _isChanged('merchant', widget.receipt.merchant ?? '', widget.original.merchant ?? ''),
          recentlyChanged: _recentlyChanged.contains('merchant'),
          lowConfidence: _lowConfidence,
          saveAttempted: _saveAttempted,
          validator: (value) => (value == null || value.trim().isEmpty) ? 'Merchant is required' : null,
          onChanged: (value) {
            widget.receipt.merchant = value;
            _markChanged('merchant');
          },
        ),
        const SizedBox(height: 14),
        DateCorrectionField(
          controller: _controller('date', widget.receipt.date ?? ''),
          originalValue: widget.original.date ?? '',
          changed: _isChanged('date', widget.receipt.date ?? '', widget.original.date ?? ''),
          recentlyChanged: _recentlyChanged.contains('date'),
          lowConfidence: _lowConfidence,
          onPicked: (value) {
            widget.receipt.date = value;
            _markChanged('date');
          },
        ),
        const SizedBox(height: 22),
        LineItemsEditor(
          items: widget.receipt.lineItems,
          originalItems: widget.original.lineItems,
          lowConfidence: _lowConfidence,
          saveAttempted: _saveAttempted,
          controllers: _controllers,
          markChanged: _markChanged,
          onChanged: widget.onChanged,
        ),
        const SizedBox(height: 22),
        CorrectionField(
          label: 'Total',
          controller: _controller('total', widget.receipt.total?.toStringAsFixed(2) ?? ''),
          originalValue: widget.original.total?.toStringAsFixed(2) ?? '',
          changed: _isChanged('total', widget.receipt.total, widget.original.total),
          recentlyChanged: _recentlyChanged.contains('total'),
          lowConfidence: _lowConfidence,
          saveAttempted: _saveAttempted,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
          validator: (value) => double.tryParse(value ?? '') == null ? 'Total is required' : null,
          onChanged: (value) {
            widget.receipt.total = double.tryParse(value);
            _markChanged('total');
          },
        ),
      ],
    );
  }
}
