
import 'package:flutter/material.dart';

class SaveBar extends StatelessWidget {
  const SaveBar({
    required this.enabled,
    required this.saving,
    required this.onSave,
    required this.showValidation,
    super.key,
  });

  final bool enabled;
  final bool saving;
  final VoidCallback onSave;
  final bool showValidation;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFD8DEE8))),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    showValidation ? 'Merchant, total, and complete line-item rows are required.' : 'Review corrections, then save the clean receipt locally.',
                    style: TextStyle(color: showValidation ? const Color(0xFFB91C1C) : const Color(0xFF5B6472)),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: enabled ? onSave : null,
                  icon: saving
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.save_outlined),
                  label: Text(saving ? 'Saving...' : 'Save receipt'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}