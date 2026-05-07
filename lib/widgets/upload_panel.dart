
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:receipt_parser/widgets/drop_like_box.dart';
import 'package:receipt_parser/widgets/notice_banner.dart';

class UploadPanel extends StatelessWidget {
  const UploadPanel({
    required this.previewBytes,
    required this.fileName,
    required this.loading,
    required this.banner,
    required this.onPick,
    super.key,
  });

  final Uint8List? previewBytes;
  final String? fileName;
  final bool loading;
  final String? banner;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Upload a receipt',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Pick a receipt photo and correct the extracted fields before saving.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFF5B6472)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              DropLikeBox(
                previewBytes: previewBytes,
                fileName: fileName,
                loading: loading,
                onPick: onPick,
              ),
              if (banner != null) ...[
                const SizedBox(height: 16),
                NoticeBanner(text: banner!, tone: NoticeTone.error),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
