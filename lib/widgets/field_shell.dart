
import 'package:flutter/material.dart';
import 'package:receipt_parser/main.dart';
import 'package:receipt_parser/widgets/change_badge.dart';

class FieldShell extends StatelessWidget {
  const FieldShell({
    required this.label,
    required this.child,
    required this.changed,
    required this.recentlyChanged,
    required this.originalValue,
    required this.lowConfidence,
    super.key,
  });

  final String label;
  final Widget child;
  final bool changed;
  final bool recentlyChanged;
  final String originalValue;
  final bool lowConfidence;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: recentlyChanged ? const Color(0xFFEFF6FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: recentlyChanged ? const Color(0xFF2563EB) : Colors.transparent,
          width: 1.4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (lowConfidence) ...[
                const SizedBox(width: 8),
                const Tooltip(
                  message: 'Low confidence - please verify',
                  child: Icon(Icons.warning_amber_rounded, size: 18, color: Color(0xFFB7791F)),
                ),
              ],
              const Spacer(),
              if (changed) const ChangedBadge(),
            ],
          ),
          const SizedBox(height: 8),
          child,
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: recentlyChanged
                ? Padding(
                    key: ValueKey('$label-diff'),
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Original: ${originalValue.isEmpty ? 'blank' : originalValue}',
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}