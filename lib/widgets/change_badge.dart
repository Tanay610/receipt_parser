
import 'package:flutter/material.dart';

class ChangedBadge extends StatelessWidget {
  const ChangedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDBEAFE),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0xFF93C5FD)),
      ),
      child: const Text(
        'Changed',
        style: TextStyle(color: Color(0xFF1D4ED8), fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
