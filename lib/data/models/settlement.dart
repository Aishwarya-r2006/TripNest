class Settlement {
  final String id;
  final String fromId;
  final String toId;
  final double amount;
  final bool isSettled;
  final DateTime? settledAt;

  Settlement({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.amount,
    this.isSettled = false,
    this.settledAt,
  });

  Settlement copyWith({
    String? id,
    String? fromId,
    String? toId,
    double? amount,
    bool? isSettled,
    DateTime? settledAt,
  }) {
    return Settlement(
      id: id ?? this.id,
      fromId: fromId ?? this.fromId,
      toId: toId ?? this.toId,
      amount: amount ?? this.amount,
      isSettled: isSettled ?? this.isSettled,
      settledAt: settledAt ?? this.settledAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fromId': fromId,
        'toId': toId,
        'amount': amount,
        'isSettled': isSettled,
        'settledAt': settledAt?.toIso8601String(),
      };

  factory Settlement.fromJson(Map<String, dynamic> json) => Settlement(
        id: json['id'] as String,
        fromId: json['fromId'] as String,
        toId: json['toId'] as String,
        amount: (json['amount'] as num).toDouble(),
        isSettled: json['isSettled'] as bool? ?? false,
        settledAt: json['settledAt'] != null
            ? DateTime.parse(json['settledAt'] as String)
            : null,
      );
}
