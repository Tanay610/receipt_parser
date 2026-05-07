class LineItemData {
  LineItemData({required this.name, required this.amount});

  String name;
  double? amount;

  factory LineItemData.fromJson(Map<String, dynamic> json) => LineItemData(
        name: (json['name'] as String?) ?? '',
        amount: (json['amount'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'name': name.trim(),
        'amount': amount ?? 0,
      };
}

String? emptyToNull(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  return value.trim();
}
