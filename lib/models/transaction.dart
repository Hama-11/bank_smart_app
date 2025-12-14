class TransactionModel {
  final int? id;
  final String description;
  final double amount;
  final DateTime date;

  const TransactionModel({
    this.id,
    required this.description,
    required this.amount,
    required this.date,
  });

  TransactionModel copyWith({
    int? id,
    String? description,
    double? amount,
    DateTime? date,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      description: map['description'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    final map = <String, dynamic>{
      'description': description,
      'amount': amount,
      'date': date.toIso8601String(),
    };
    if (includeId && id != null) {
      map['id'] = id;
    }
    return map;
  }
}