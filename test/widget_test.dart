import 'package:flutter_test/flutter_test.dart';
import 'package:tripnest/data/models/participant.dart';
import 'package:tripnest/data/models/expense.dart';
import 'package:tripnest/data/models/expense_split.dart';
import 'package:tripnest/data/models/trip.dart';
import 'package:tripnest/providers/trip_provider.dart';

void main() {
  group('Settlement Algorithm Tests', () {
    test('Calculates correct greedy settlements', () {
      final p1 = Participant(id: 'u1', name: 'Alice');
      final p2 = Participant(id: 'u2', name: 'Bob');
      final p3 = Participant(id: 'u3', name: 'Charlie');

      final participants = [p1, p2, p3];

      // Alice paid 300, split equally (100 each)
      final exp1 = Expense(
        id: 'e1',
        tripId: 't1',
        paidById: 'u1',
        description: 'Dinner',
        amount: 300,
        category: 'Food',
        createdAt: DateTime.now(),
        splits: [
          ExpenseSplit(participantId: 'u1', amount: 100),
          ExpenseSplit(participantId: 'u2', amount: 100),
          ExpenseSplit(participantId: 'u3', amount: 100),
        ],
      );

      final trip = Trip(
        id: 't1',
        name: 'Test Trip',
        emoji: '✈️',
        description: 'Test Description',
        coverImage: '',
        startDate: DateTime.now(),
        endDate: DateTime.now().add(const Duration(days: 3)),
        participants: participants,
        expenses: [exp1],
        planItems: [],
        chatMessages: [],
        activityLogs: [],
        createdBy: 'u1',
        createdAt: DateTime.now(),
      );

      final provider = TripProvider();
      final settlements = provider.calculateMinimumSettlements(trip);

      // Bob and Charlie should owe Alice 100 each
      expect(settlements.length, equals(2));

      final bobToAlice = settlements.firstWhere(
        (s) => s.fromId == 'u2' && s.toId == 'u1',
      );
      expect(bobToAlice.amount, equals(100.0));

      final charlieToAlice = settlements.firstWhere(
        (s) => s.fromId == 'u3' && s.toId == 'u1',
      );
      expect(charlieToAlice.amount, equals(100.0));
    });
  });
}
