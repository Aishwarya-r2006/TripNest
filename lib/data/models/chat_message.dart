class ChatMessage {
  final String id;
  final String tripId;
  final String senderId;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final String? imageUrl;
  final bool isSystem;

  ChatMessage({
    required this.id,
    required this.tripId,
    required this.senderId,
    required this.senderName,
    required this.message,
    required this.timestamp,
    this.imageUrl,
    this.isSystem = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'tripId': tripId,
        'senderId': senderId,
        'senderName': senderName,
        'message': message,
        'timestamp': timestamp.toIso8601String(),
        'imageUrl': imageUrl,
        'isSystem': isSystem,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String,
        tripId: json['tripId'] as String,
        senderId: json['senderId'] as String,
        senderName: json['senderName'] as String,
        message: json['message'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        imageUrl: json['imageUrl'] as String?,
        isSystem: json['isSystem'] as bool? ?? false,
      );
}
