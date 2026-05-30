import 'participant.dart';
import 'expense.dart';
import 'trip_plan_item.dart';
import 'chat_message.dart';
import 'activity_log.dart';
import 'settlement.dart';

class Trip {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final String coverImage;
  final DateTime startDate;
  final DateTime endDate;
  final List<Participant> participants;
  final List<Expense> expenses;
  final List<TripPlanItem> planItems;
  final List<ChatMessage> chatMessages;
  final List<ActivityLog> activityLogs;
  final List<Settlement> settlements;
  final String createdBy;
  final DateTime createdAt;

  Trip({
    required this.id,
    required this.name,
    this.emoji = '✈️',
    this.description = '',
    required this.coverImage,
    required this.startDate,
    required this.endDate,
    required this.participants,
    List<Expense>? expenses,
    List<TripPlanItem>? planItems,
    List<ChatMessage>? chatMessages,
    List<ActivityLog>? activityLogs,
    List<Settlement>? settlements,
    required this.createdBy,
    required this.createdAt,
  })  : expenses = expenses ?? [],
        planItems = planItems ?? [],
        chatMessages = chatMessages ?? [],
        activityLogs = activityLogs ?? [],
        settlements = settlements ?? [];

  double get totalSpent {
    return expenses
        .where((e) => !e.isDeleted)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double totalPaidBy(String participantId) {
    return expenses
        .where((e) => !e.isDeleted && e.paidById == participantId)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double totalOwedBy(String participantId) {
    return expenses
        .where((e) => !e.isDeleted)
        .fold(0.0, (sum, e) {
      final split = e.splits.where((s) => s.participantId == participantId);
      if (split.isNotEmpty) {
        return sum + split.first.amount;
      }
      return sum;
    });
  }

  double balanceFor(String participantId) {
    return totalPaidBy(participantId) - totalOwedBy(participantId);
  }

  double get totalPendingSettlement {
    return settlements
        .where((s) => !s.isSettled)
        .fold(0.0, (sum, s) => sum + s.amount);
  }

  double get totalSettledAmount {
    return settlements
        .where((s) => s.isSettled)
        .fold(0.0, (sum, s) => sum + s.amount);
  }

  double get settlementPercentage {
    if (settlements.isEmpty) return expenses.isEmpty ? 100 : 0;
    final settled = settlements.where((s) => s.isSettled).length;
    return (settled / settlements.length * 100).clamp(0, 100);
  }

  Map<String, double> get spendingByCategory {
    final map = <String, double>{};
    for (final expense in expenses.where((e) => !e.isDeleted)) {
      map[expense.category] = (map[expense.category] ?? 0) + expense.amount;
    }
    return map;
  }

  Trip copyWith({
    String? id,
    String? name,
    String? emoji,
    String? description,
    String? coverImage,
    DateTime? startDate,
    DateTime? endDate,
    List<Participant>? participants,
    List<Expense>? expenses,
    List<TripPlanItem>? planItems,
    List<ChatMessage>? chatMessages,
    List<ActivityLog>? activityLogs,
    List<Settlement>? settlements,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return Trip(
      id: id ?? this.id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      participants: participants ?? this.participants,
      expenses: expenses ?? this.expenses,
      planItems: planItems ?? this.planItems,
      chatMessages: chatMessages ?? this.chatMessages,
      activityLogs: activityLogs ?? this.activityLogs,
      settlements: settlements ?? this.settlements,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'description': description,
        'coverImage': coverImage,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'participants': participants.map((p) => p.toJson()).toList(),
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'planItems': planItems.map((p) => p.toJson()).toList(),
        'chatMessages': chatMessages.map((c) => c.toJson()).toList(),
        'activityLogs': activityLogs.map((a) => a.toJson()).toList(),
        'settlements': settlements.map((s) => s.toJson()).toList(),
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: json['emoji'] as String? ?? '✈️',
        description: json['description'] as String? ?? '',
        coverImage: json['coverImage'] as String,
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        participants: (json['participants'] as List)
            .map((p) => Participant.fromJson(p as Map<String, dynamic>))
            .toList(),
        expenses: (json['expenses'] as List?)
            ?.map((e) => Expense.fromJson(e as Map<String, dynamic>))
            .toList(),
        planItems: (json['planItems'] as List?)
            ?.map((p) => TripPlanItem.fromJson(p as Map<String, dynamic>))
            .toList(),
        chatMessages: (json['chatMessages'] as List?)
            ?.map((c) => ChatMessage.fromJson(c as Map<String, dynamic>))
            .toList(),
        activityLogs: (json['activityLogs'] as List?)
            ?.map((a) => ActivityLog.fromJson(a as Map<String, dynamic>))
            .toList(),
        settlements: (json['settlements'] as List?)
            ?.map((s) => Settlement.fromJson(s as Map<String, dynamic>))
            .toList(),
        createdBy: json['createdBy'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
