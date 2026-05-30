class ActivityLog {
  final String id;
  final String tripId;
  final String type; // 'expense_added', 'expense_deleted', 'participant_added', 'settlement', 'trip_created', 'premium_upgraded', 'message_sent'
  final String message;
  final String userId;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  ActivityLog({
    required this.id,
    required this.tripId,
    required this.type,
    required this.message,
    required this.userId,
    required this.timestamp,
    this.metadata,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'type': type,
        'message': message,
        'userId': userId,
        'timestamp': timestamp.toIso8601String(),
        'metadata': metadata,
      };

  factory ActivityLog.fromJson(Map<String, dynamic> json) => ActivityLog(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        type: json['type'] as String,
        message: json['message'] as String,
        userId: json['userId'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        metadata: json['metadata'] as Map<String, dynamic>?,
      );
}
