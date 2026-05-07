
import 'package:flutter/material.dart';
import 'package:receipt_parser/pages/receipt_home_page.dart';

const apiBase = String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:3000/api');

void main() {
  runApp(const ReceiptParserApp());
}

class ReceiptParserApp extends StatelessWidget {
  const ReceiptParserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Receipt Parser',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFD8DEE8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.7),
          ),
        ),
      ),
      home: const ReceiptHome(),
    );
  }
}



InputDecoration fieldDecoration({bool saveAttempted = false, bool lowConfidence = false}) {
  return InputDecoration(
    fillColor: lowConfidence ? const Color(0xFFFFF8D8) : Colors.white,
    suffixIcon: lowConfidence
        ? const Tooltip(
            message: 'Low confidence - please verify',
            child: Icon(Icons.warning_amber_rounded, color: Color(0xFFB7791F)),
          )
        : null,
  );
}


