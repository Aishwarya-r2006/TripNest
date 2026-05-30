class ExpenseSplit {
  final String participantId;
  final double amount;
  final double percentage;
  final bool isPaid;

  ExpenseSplit({
    required this.participantId,
    required this.amount,
    this.percentage = 0,
    this.isPaid = false,
  });

  ExpenseSplit copyWith({
    String? participantId,
    double? amount,
    double? percentage,
    bool? isPaid,
  }) {
    return ExpenseSplit(
      participantId: participantId ?? this.participantId,
      amount: amount ?? this.amount,
      percentage: percentage ?? this.percentage,
      isPaid: isPaid ?? this.isPaid,
    );
  }

  Map<String, dynamic> toJson() => {
        'participantId': participantId,
        'amount': amount,
        'percentage': percentage,
        'isPaid': isPaid,
      };

  factory ExpenseSplit.fromJson(Map<String, dynamic> json) => ExpenseSplit(
        participantId: json['participantId'] as String,
        amount: (json['amount'] as num).toDouble(),
        percentage: (json['percentage'] as num?)?.toDouble() ?? 0,
        isPaid: json['isPaid'] as bool? ?? false,
      );
}
