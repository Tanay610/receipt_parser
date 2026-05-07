
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:receipt_parser/main.dart';
import 'package:receipt_parser/models/line_tem_data_model.dart';
import 'package:receipt_parser/models/receipt_data_model.dart';
import 'package:receipt_parser/widgets/edit_panel.dart';
import 'package:receipt_parser/widgets/upload_panel.dart';


class ReceiptHome extends StatefulWidget {
  const ReceiptHome({super.key});

  @override
  State<ReceiptHome> createState() => _ReceiptHomeState();
}

class _ReceiptHomeState extends State<ReceiptHome> {
  ReceiptData? _receipt;
  ReceiptData? _original;
  Uint8List? _previewBytes;
  String? _fileName;
  String? _rawFallback;
  String? _banner;
  bool _loading = false;

  Future<void> _pickAndParse() async {
  // 1. Pick image using image_picker
  final picker = ImagePicker();
  final XFile? pickedFile = await picker.pickImage(
    source: ImageSource.gallery,  // or ImageSource.camera
    imageQuality: 85,              // Compress slightly
  );
  
  if (pickedFile == null) return;

  // 2. Read file bytes
  final bytes = await pickedFile.readAsBytes();
  final fileName = pickedFile.name;

  setState(() {
    _previewBytes = bytes;
    _fileName = fileName;
    _loading = true;
    _banner = null;
    _rawFallback = null;
  });

  try {
    // 3. Create multipart request using http package
    final request = http.MultipartRequest('POST', Uri.parse('$apiBase/parse'));
    request.files.add(
      await http.MultipartFile.fromBytes(
        'image',
        bytes,
        filename: fileName,
      ),
    );
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200 && body['success'] == true) {
      final parsed = ReceiptData.fromJson(body['data'] as Map<String, dynamic>);
      if (parsed.lineItems.isEmpty) {
        parsed.lineItems.add(LineItemData(name: '', amount: null));
      }
      setState(() {
        _receipt = parsed.clone();
        _original = parsed.clone();
        _loading = false;
      });
    } else if (response.statusCode == 200 && body['error'] == 'malformed') {
      setState(() {
        _receipt = ReceiptData.empty();
        _original = ReceiptData.empty();
        _rawFallback = (body['raw'] as String?) ?? '';
        _banner = "We couldn't parse this receipt automatically. Please fill in the details manually.";
        _loading = false;
      });
    } else {
      setState(() {
        _banner = (body['error'] as String?) ?? 'Service unavailable Frontend. Check your API key.';
        _loading = false;
      });
    }
  } catch (e) {
    setState(() {
      _banner = 'Service unavailable Frontend. Check your API key.';
      _loading = false;
    });
  }
}

  void _startOver() {
    setState(() {
      _receipt = null;
      _original = null;
      _rawFallback = null;
      _banner = null;
      _previewBytes = null;
      _fileName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final receipt = _receipt;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Parser'),
        actions: [
          if (receipt != null)
            TextButton.icon(
              onPressed: _startOver,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('New receipt'),
            ),
        ],
      ),
      body: SafeArea(
        child: receipt == null
            ? UploadPanel(
                previewBytes: _previewBytes,
                fileName: _fileName,
                loading: _loading,
                banner: _banner,
                onPick: _pickAndParse,
              )
            : EditPanel(
                receipt: receipt,
                original: _original ?? ReceiptData.empty(),
                rawFallback: _rawFallback,
                banner: _banner,
                previewBytes: _previewBytes,
                onChanged: () => setState(() {}),
                onSaved: _startOver,
              ),
      ),
    );
  }
}
