enum TransactionType { income, expense }

/// One income or expense record. SQLite conversion is added in phase 4.
class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.category,
    this.note = '',
  });

  final String id;
  final TransactionType type;
  final int amount;
  final DateTime date;
  final String category;
  final String note;

  bool get isIncome => type == TransactionType.income;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'date': date.millisecondsSinceEpoch,
      'category': category,
      'note': note,
    };
  }

  factory TransactionRecord.fromMap(Map<String, Object?> map) {
    return TransactionRecord(
      id: map['id']! as String,
      type: TransactionType.values.byName(map['type']! as String),
      amount: map['amount']! as int,
      date: DateTime.fromMillisecondsSinceEpoch(map['date']! as int),
      category: map['category']! as String,
      note: map['note']! as String,
    );
  }

  TransactionRecord copyWith({
    String? id,
    TransactionType? type,
    int? amount,
    DateTime? date,
    String? category,
    String? note,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      note: note ?? this.note,
    );
  }
}
