import 'package:receipt_parser/models/line_tem_data_model.dart';

class ReceiptData {
  ReceiptData({
    required this.merchant,
    required this.date,
    required this.lineItems,
    required this.total,
    this.confidence,
  });

  String? merchant;
  String? date;
  List<LineItemData> lineItems;
  double? total;
  double? confidence;

  factory ReceiptData.empty() => ReceiptData(
        merchant: null,
        date: null,
        lineItems: [LineItemData(name: '', amount: null)],
        total: null,
      );

  factory ReceiptData.fromJson(Map<String, dynamic> json) => ReceiptData(
        merchant: json['merchant'] as String?,
        date: json['date'] as String?,
        lineItems: ((json['lineItems'] as List<dynamic>?) ?? [])
            .map((item) => LineItemData.fromJson(item as Map<String, dynamic>))
            .toList(),
        total: (json['total'] as num?)?.toDouble(),
        confidence: (json['confidence'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'merchant': emptyToNull(merchant),
        'date': emptyToNull(date),
        'lineItems': lineItems
            .where((item) => item.name.trim().isNotEmpty || item.amount != null)
            .map((item) => item.toJson())
            .toList(),
        'total': total,
        if (confidence != null) 'confidence': confidence,
      };

  ReceiptData clone() => ReceiptData.fromJson(toJson());
}
