import 'expense_split.dart';

class Expense {
  final String id;
  final String tripId;
  final String paidById;
  final String description;
  final double amount;
  final String category;
  final String currency;
  final String splitType; // 'equal', 'custom', 'percentage'
  final List<ExpenseSplit> splits;
  final DateTime createdAt;
  final bool isDeleted;
  final String note;

  Expense({
    required this.id,
    required this.tripId,
    required this.paidById,
    required this.description,
    required this.amount,
    required this.category,
    this.currency = 'INR',
    this.splitType = 'equal',
    required this.splits,
    required this.createdAt,
    this.isDeleted = false,
    this.note = '',
  });

  Expense copyWith({
    String? id,
    String? tripId,
    String? paidById,
    String? description,
    double? amount,
    String? category,
    String? currency,
    String? splitType,
    List<ExpenseSplit>? splits,
    DateTime? createdAt,
    bool? isDeleted,
    String? note,
  }) {
    return Expense(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      paidById: paidById ?? this.paidById,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      currency: currency ?? this.currency,
      splitType: splitType ?? this.splitType,
      splits: splits ?? this.splits,
      createdAt: createdAt ?? this.createdAt,
      isDeleted: isDeleted ?? this.isDeleted,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'paidById': paidById,
        'description': description,
        'amount': amount,
        'category': category,
        'currency': currency,
        'splitType': splitType,
        'splits': splits.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
        'isDeleted': isDeleted,
        'note': note,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        paidById: json['paidById'] as String,
        description: json['description'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: json['category'] as String,
        currency: json['currency'] as String? ?? 'INR',
        splitType: json['splitType'] as String? ?? 'equal',
        splits: (json['splits'] as List)
            .map((s) => ExpenseSplit.fromJson(s as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.parse(json['createdAt'] as String),
        isDeleted: json['isDeleted'] as bool? ?? false,
        note: json['note'] as String? ?? '',
      );
}
