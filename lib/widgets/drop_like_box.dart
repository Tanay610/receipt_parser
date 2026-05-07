
import 'dart:typed_data';

import 'package:flutter/material.dart';

class DropLikeBox extends StatelessWidget {
  const DropLikeBox({
    required this.previewBytes,
    required this.fileName,
    required this.loading,
    required this.onPick,
    super.key,
  });

  final Uint8List? previewBytes;
  final String? fileName;
  final bool loading;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFD8DEE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: previewBytes == null
                  ? const Icon(Icons.receipt_long_outlined, size: 92, color: Color(0xFF64748B))
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(previewBytes!, fit: BoxFit.contain),
                    ),
            ),
            const SizedBox(height: 16),
            if (fileName != null)
              Text(fileName!, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: loading ? null : onPick,
              icon: loading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.photo_camera_outlined),
              label: Text(loading ? 'Parsing receipt...' : 'Choose image'),
            ),
          ],
        ),
      ),
    );
  }
}
