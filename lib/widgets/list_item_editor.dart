
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receipt_parser/main.dart';
import 'package:receipt_parser/models/line_tem_data_model.dart';
import 'package:receipt_parser/widgets/change_badge.dart';

class LineItemsEditor extends StatelessWidget {
  const LineItemsEditor({
    required this.items,
    required this.originalItems,
    required this.lowConfidence,
    required this.saveAttempted,
    required this.controllers,
    required this.markChanged,
    required this.onChanged,
    super.key,
  });

  final List<LineItemData> items;
  final List<LineItemData> originalItems;
  final bool lowConfidence;
  final bool saveAttempted;
  final Map<String, TextEditingController> controllers;
  final ValueChanged<String> markChanged;
  final VoidCallback onChanged;

  TextEditingController _controller(String key, String value) {
    final existing = controllers[key];
    if (existing != null) return existing;
    return controllers[key] = TextEditingController(text: value);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD8DEE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text('Line items', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                if (lowConfidence) ...[
                  const SizedBox(width: 8),
                  const Tooltip(
                    message: 'Low confidence - please verify',
                    child: Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFB7791F)),
                  ),
                ],
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    items.add(LineItemData(name: '', amount: null));
                    onChanged();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add row'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: items.length,
              onReorder: (oldIndex, newIndex) {
                int from = oldIndex;
                int to = newIndex > oldIndex ? newIndex - 1 : newIndex;
                if (from == to) return;
                
                final item = items.removeAt(from);
                items.insert(to, item);
                markChanged('items');
              },
              itemBuilder: (context, index) {
                final item = items[index];
                final original = index < originalItems.length ? originalItems[index] : null;
                final changed = original == null || original.name != item.name || original.amount != item.amount;
                
                return Container(
                  key: ValueKey('line_item_${item.hashCode}_$index'),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: changed ? const Color(0xFFF8FBFF) : const Color(0xFFFBFCFE),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: changed ? const Color(0xFFBFDBFE) : const Color(0xFFE5EAF1)),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 650;
                      
                      final nameField = TextFormField(
                        controller: _controller('item-$index-name', item.name),
                        decoration: fieldDecoration(lowConfidence: lowConfidence).copyWith(labelText: 'Product or service'),
                        validator: (value) {
                          final amountFilled = item.amount != null;
                          if (amountFilled && (value == null || value.trim().isEmpty)) return 'Required';
                          return null;
                        },
                        onChanged: (value) {
                          item.name = value;
                          markChanged('item-$index');
                        },
                      );
                      
                      final amountField = TextFormField(
                        controller: _controller('item-$index-amount', item.amount?.toStringAsFixed(2) ?? ''),
                        decoration: fieldDecoration(lowConfidence: lowConfidence).copyWith(labelText: 'Amount'),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                        validator: (value) {
                          final nameFilled = item.name.trim().isNotEmpty;
                          if (nameFilled && double.tryParse(value ?? '') == null) return 'Required';
                          return null;
                        },
                        onChanged: (value) {
                          item.amount = double.tryParse(value);
                          markChanged('item-$index');
                        },
                      );
                      
                      final removeButton = IconButton(
                        tooltip: 'Remove row',
                        icon: const Icon(Icons.remove_circle_outline, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        onPressed: items.length == 1
                            ? null
                            : () {
                                items.removeAt(index);
                                onChanged();
                              },
                      );
                      
                      final badge = changed ? const ChangedBadge() : const SizedBox.shrink();
                      
                      if (compact) {
                        return Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  badge,
                                  const SizedBox(width: 8),
                                  removeButton,
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  ReorderableDragStartListener(
                                    index: index,
                                    child: const Tooltip(
                                      message: 'Drag to reorder',
                                      child: Icon(Icons.drag_indicator, color: Color(0xFF64748B)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: nameField),
                                ],
                              ),
                              const SizedBox(height: 10),
                              amountField,
                            ],
                          ),
                        );
                      }
                      
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            ReorderableDragStartListener(
                              index: index,
                              child: const Tooltip(
                                message: 'Drag to reorder',
                                child: Icon(Icons.drag_indicator, color: Color(0xFF64748B)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(flex: 5, child: nameField),
                            const SizedBox(width: 12),
                            Expanded(flex: 2, child: amountField),
                            const SizedBox(width: 8),
                            badge,
                            const SizedBox(width: 4),
                            removeButton,
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}