

import 'package:flutter/material.dart';

enum NoticeTone { warn, error }

class NoticeBanner extends StatelessWidget {
  const NoticeBanner({required this.text, required this.tone, super.key});

  final String text;
  final NoticeTone tone;

  @override
  Widget build(BuildContext context) {
    final isError = tone == NoticeTone.error;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isError ? const Color(0xFFFFECEC) : const Color(0xFFFFF8D8),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isError ? const Color(0xFFFCA5A5) : const Color(0xFFF4D06F)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.info_outline, color: isError ? const Color(0xFFB91C1C) : const Color(0xFFB7791F)),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}
