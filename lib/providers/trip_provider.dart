import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/models/trip.dart';
import '../data/models/expense.dart';
import '../data/models/expense_split.dart';
import '../data/models/participant.dart';
import '../data/models/activity_log.dart';
import '../data/models/settlement.dart';
import '../data/models/chat_message.dart';
import '../data/models/trip_plan_item.dart';
import '../data/seed_data.dart';
import '../core/utils/helpers.dart';
import 'package:uuid/uuid.dart';

class TripProvider extends ChangeNotifier {
  List<Trip> _trips = [];
  String _currentUserId = 'p1';
  String _currentUserName = 'Aishwarya';
  bool _isPremium = false;
  bool _isDarkMode = false;
  bool _offlineSync = false;
  Expense? _lastDeletedExpense;
  String? _lastDeletedTripId;
  bool _isInitialized = false;

  late Box _tripsBox;
  late Box _settingsBox;

  List<Trip> get trips {
    return _trips.where((t) => t.createdBy == _currentUserId || (_currentUserId == 'p1' && t.id.startsWith('trip_'))).toList();
  }
  String get currentUserId => _currentUserId;
  String get currentUserName => _currentUserName;
  bool get isPremium => _isPremium;
  bool get isDarkMode => _isDarkMode;
  bool get offlineSync => _offlineSync;
  Expense? get lastDeletedExpense => _lastDeletedExpense;
  bool get isInitialized => _isInitialized;

  Participant get currentUser => Participant(
        id: _currentUserId,
        name: _currentUserName,
        email: '${_currentUserName.toLowerCase()}@email.com',
      );

  // ── Initialization ──
  Future<void> init() async {
    _tripsBox = await Hive.openBox('trips');
    _settingsBox = await Hive.openBox('settings');
    _loadSettings();
    _loadTrips();
    _isInitialized = true;
    notifyListeners();
  }

  String _currencyCode = 'INR';
  String get currencyCode => _currencyCode;

  void _loadSettings() {
    _currentUserId = _settingsBox.get('currentUserId', defaultValue: 'p1');
    _currentUserName = _settingsBox.get('currentUserName', defaultValue: 'Aishwarya');
    _isPremium = _settingsBox.get('isPremium', defaultValue: false);
    _isDarkMode = _settingsBox.get('isDarkMode', defaultValue: false);
    _offlineSync = _settingsBox.get('offlineSync', defaultValue: false);
    _currencyCode = _settingsBox.get('currencyCode', defaultValue: 'INR');
    _applyCurrencySettings(_currencyCode);
  }

  void setCurrency(String code) {
    _currencyCode = code;
    _settingsBox.put('currencyCode', code);
    _applyCurrencySettings(code);
    notifyListeners();
  }

  void _applyCurrencySettings(String code) {
    switch (code) {
      case 'USD':
        Helpers.currencySymbol = '\$';
        Helpers.conversionRate = 0.012;
        break;
      case 'EUR':
        Helpers.currencySymbol = '€';
        Helpers.conversionRate = 0.011;
        break;
      case 'GBP':
        Helpers.currencySymbol = '£';
        Helpers.conversionRate = 0.0094;
        break;
      case 'JPY':
        Helpers.currencySymbol = '¥';
        Helpers.conversionRate = 1.88;
        break;
      default: // INR
        Helpers.currencySymbol = '₹';
        Helpers.conversionRate = 1.0;
    }
  }

  void _loadTrips() {
    final tripsData = _tripsBox.get('allTrips');
    if (tripsData != null) {
      try {
        final List decoded = jsonDecode(tripsData as String);
        _trips = decoded
            .map((t) => Trip.fromJson(t as Map<String, dynamic>))
            .toList();
      } catch (e) {
        debugPrint('Error loading trips: $e');
        _loadSeedData();
      }
    } else {
      // First launch — load seed demo data
      _loadSeedData();
      _saveTrips();
    }
  }

  void _loadSeedData() {
    _trips = SeedData.trips;
  }

  Future<void> _saveTrips() async {
    final encoded = jsonEncode(_trips.map((t) => t.toJson()).toList());
    await _tripsBox.put('allTrips', encoded);
  }

  Future<void> _saveSettings() async {
    await _settingsBox.put('currentUserId', _currentUserId);
    await _settingsBox.put('currentUserName', _currentUserName);
    await _settingsBox.put('isPremium', _isPremium);
    await _settingsBox.put('isDarkMode', _isDarkMode);
    await _settingsBox.put('offlineSync', _offlineSync);
  }

  // ── User Operations ──
  void setCurrentUser(String id, String name) {
    _currentUserId = id;
    _currentUserName = name;
    _saveSettings();
    notifyListeners();
  }

  // ── Premium Operations ──
  void upgradeToPremium() {
    _isPremium = true;
    _saveSettings();

    // Add activity log to all trips
    for (int i = 0; i < _trips.length; i++) {
      final trip = _trips[i];
      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: trip.id,
          type: 'premium_upgraded',
          message: '$_currentUserName upgraded to Premium PRO ⭐',
          userId: _currentUserId,
          timestamp: DateTime.now(),
        ),
      ];
      _trips[i] = trip.copyWith(activityLogs: updatedLogs);
    }
    _saveTrips();
    notifyListeners();
  }

  // ── Theme Toggle ──
  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    _saveSettings();
    notifyListeners();
  }

  void toggleOfflineSync(bool value) {
    _offlineSync = value;
    _saveSettings();
    notifyListeners();
  }

  // ── Trip Queries ──
  Trip? getTripById(String id) {
    try {
      return _trips.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Participant? getParticipantById(String id) {
    // Search across all trips
    for (final trip in _trips) {
      for (final p in trip.participants) {
        if (p.id == id) return p;
      }
    }
    // Check if it's the current user
    if (id == _currentUserId) return currentUser;
    return null;
  }

  Participant? getParticipantInTrip(String tripId, String participantId) {
    final trip = getTripById(tripId);
    if (trip == null) return null;
    try {
      return trip.participants.firstWhere((p) => p.id == participantId);
    } catch (_) {
      if (participantId == _currentUserId) return currentUser;
      return null;
    }
  }

  // Get all activity logs across all trips, sorted by time
  List<ActivityLog> getAllActivityLogs() {
    final allLogs = <ActivityLog>[];
    for (final trip in trips) {
      allLogs.addAll(trip.activityLogs);
    }
    allLogs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return allLogs;
  }

  // Get all chat messages for a trip (or first trip as fallback)
  Trip? getFirstTrip() {
    return trips.isNotEmpty ? trips.first : null;
  }

  // ── Trip Operations ──
  void addTrip(Trip trip) {
    _trips.insert(0, trip);
    _saveTrips();
    notifyListeners();
  }

  void updateTrip(Trip trip) {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index != -1) {
      _trips[index] = trip;
      _saveTrips();
      notifyListeners();
    }
  }

  void deleteTrip(String tripId) {
    _trips.removeWhere((t) => t.id == tripId);
    _saveTrips();
    notifyListeners();
  }

  // ── Expense Operations ──
  void addExpense(String tripId, Expense expense) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedExpenses = [...trip.expenses, expense];
      final paidByName = getParticipantInTrip(tripId, expense.paidById)?.name ?? 'Someone';
      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'expense_added',
          message: '$paidByName added "${expense.description}" - ₹${expense.amount.toStringAsFixed(0)}',
          userId: expense.paidById,
          timestamp: DateTime.now(),
        ),
      ];
      // Recalculate settlements
      final updatedTrip = trip.copyWith(
        expenses: updatedExpenses,
        activityLogs: updatedLogs,
      );
      final newSettlements = calculateMinimumSettlements(updatedTrip);
      updateTrip(updatedTrip.copyWith(settlements: newSettlements));
    }
  }

  void updateExpense(String tripId, Expense expense) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedExpenses = trip.expenses.map((e) => e.id == expense.id ? expense : e).toList();
      final updatedTrip = trip.copyWith(expenses: updatedExpenses);
      final newSettlements = calculateMinimumSettlements(updatedTrip);
      updateTrip(updatedTrip.copyWith(settlements: newSettlements));
    }
  }

  void deleteExpense(String tripId, String expenseId) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final expense = trip.expenses.firstWhere((e) => e.id == expenseId);
      _lastDeletedExpense = expense;
      _lastDeletedTripId = tripId;

      final updatedExpenses = trip.expenses.map((e) {
        if (e.id == expenseId) return e.copyWith(isDeleted: true);
        return e;
      }).toList();

      final paidByName = getParticipantInTrip(tripId, expense.paidById)?.name ?? 'Someone';
      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'expense_deleted',
          message: '$paidByName deleted "${expense.description}" - ₹${expense.amount.toStringAsFixed(0)}',
          userId: expense.paidById,
          timestamp: DateTime.now(),
          metadata: {'canUndo': true},
        ),
      ];
      final updatedTrip = trip.copyWith(expenses: updatedExpenses, activityLogs: updatedLogs);
      final newSettlements = calculateMinimumSettlements(updatedTrip);
      updateTrip(updatedTrip.copyWith(settlements: newSettlements));
    }
  }

  void undoDeleteExpense() {
    if (_lastDeletedExpense != null && _lastDeletedTripId != null) {
      final trip = getTripById(_lastDeletedTripId!);
      if (trip != null) {
        final updatedExpenses = trip.expenses.map((e) {
          if (e.id == _lastDeletedExpense!.id) return e.copyWith(isDeleted: false);
          return e;
        }).toList();
        final updatedTrip = trip.copyWith(expenses: updatedExpenses);
        final newSettlements = calculateMinimumSettlements(updatedTrip);
        updateTrip(updatedTrip.copyWith(settlements: newSettlements));
        _lastDeletedExpense = null;
        _lastDeletedTripId = null;
      }
    }
  }

  // ── Participant Operations ──
  void addParticipant(String tripId, Participant participant) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedParticipants = [...trip.participants, participant];
      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'participant_added',
          message: '${participant.name} joined the trip',
          userId: participant.id,
          timestamp: DateTime.now(),
        ),
      ];
      updateTrip(trip.copyWith(participants: updatedParticipants, activityLogs: updatedLogs));
    }
  }

  void updateParticipant(String tripId, Participant participant) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedParticipants = trip.participants
          .map((p) => p.id == participant.id ? participant : p)
          .toList();
      updateTrip(trip.copyWith(participants: updatedParticipants));
    }
  }

  void removeParticipant(String tripId, String participantId) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final participant = trip.participants.firstWhere((p) => p.id == participantId);
      final updatedParticipants = trip.participants.where((p) => p.id != participantId).toList();
      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'participant_removed',
          message: '${participant.name} left the trip',
          userId: participantId,
          timestamp: DateTime.now(),
        ),
      ];
      final updatedTrip = trip.copyWith(
        participants: updatedParticipants,
        activityLogs: updatedLogs,
      );
      final newSettlements = calculateMinimumSettlements(updatedTrip);
      updateTrip(updatedTrip.copyWith(settlements: newSettlements));
    }
  }

  // ── Chat Operations ──
  void addChatMessage(String tripId, ChatMessage message) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedMessages = [...trip.chatMessages, message];
      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'message_sent',
          message: '${message.senderName} sent a message',
          userId: message.senderId,
          timestamp: DateTime.now(),
        ),
      ];
      updateTrip(trip.copyWith(chatMessages: updatedMessages, activityLogs: updatedLogs));
    }
  }

  // ── Plan Operations ──
  void addPlanItem(String tripId, TripPlanItem item) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedItems = [...trip.planItems, item];
      updateTrip(trip.copyWith(planItems: updatedItems));
    }
  }

  // ── Filter Expenses ──
  List<Expense> getFilteredExpenses(String tripId, {String? participantId, String? category}) {
    final trip = getTripById(tripId);
    if (trip == null) return [];

    var expenses = trip.expenses.where((e) => !e.isDeleted).toList();

    if (participantId != null) {
      expenses = expenses.where((e) => e.paidById == participantId).toList();
    }
    if (category != null) {
      expenses = expenses.where((e) => e.category == category).toList();
    }

    return expenses;
  }

  // ── Settlement Operations ──
  List<Settlement> getSettlements(String tripId) {
    final trip = getTripById(tripId);
    if (trip == null) return [];
    return trip.settlements;
  }

  List<Settlement> getPendingSettlements(String tripId) {
    return getSettlements(tripId).where((s) => !s.isSettled).toList();
  }

  List<Settlement> getSettledSettlements(String tripId) {
    return getSettlements(tripId).where((s) => s.isSettled).toList();
  }

  void settleTransaction(String tripId, String settlementId) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedSettlements = trip.settlements.map((s) {
        if (s.id == settlementId) {
          return s.copyWith(isSettled: true, settledAt: DateTime.now());
        }
        return s;
      }).toList();

      final settlement = trip.settlements.firstWhere((s) => s.id == settlementId);
      final fromName = getParticipantInTrip(tripId, settlement.fromId)?.name ?? 'Someone';
      final toName = getParticipantInTrip(tripId, settlement.toId)?.name ?? 'Someone';

      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'settlement',
          message: '$fromName settled ₹${settlement.amount.toStringAsFixed(0)} with $toName ✅',
          userId: settlement.fromId,
          timestamp: DateTime.now(),
        ),
      ];

      updateTrip(trip.copyWith(settlements: updatedSettlements, activityLogs: updatedLogs));
    }
  }

  void settleAllTransactions(String tripId) {
    final trip = getTripById(tripId);
    if (trip != null) {
      final updatedSettlements = trip.settlements.map((s) {
        if (!s.isSettled) {
          return s.copyWith(isSettled: true, settledAt: DateTime.now());
        }
        return s;
      }).toList();

      final updatedLogs = [
        ...trip.activityLogs,
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'settlement',
          message: '$_currentUserName settled all pending transactions ✅',
          userId: _currentUserId,
          timestamp: DateTime.now(),
        ),
      ];

      updateTrip(trip.copyWith(settlements: updatedSettlements, activityLogs: updatedLogs));
    }
  }

  // ── Settlement Calculator ──
  List<Settlement> calculateMinimumSettlements(Trip trip) {
    // Preserve already-settled settlements
    final previouslySettled = trip.settlements.where((s) => s.isSettled).toList();

    // Step 1: Calculate balance for each participant
    final balances = <String, double>{};
    for (final p in trip.participants) {
      balances[p.id] = trip.balanceFor(p.id);
    }

    // Adjust balances for already settled amounts
    for (final s in previouslySettled) {
      balances[s.fromId] = (balances[s.fromId] ?? 0) + s.amount;
      balances[s.toId] = (balances[s.toId] ?? 0) - s.amount;
    }

    // Step 2: Separate into debtors and creditors
    final debtors = <MapEntry<String, double>>[];
    final creditors = <MapEntry<String, double>>[];

    for (final entry in balances.entries) {
      if (entry.value < -0.01) {
        debtors.add(MapEntry(entry.key, -entry.value));
      } else if (entry.value > 0.01) {
        creditors.add(MapEntry(entry.key, entry.value));
      }
    }

    // Sort to optimize matching
    debtors.sort((a, b) => b.value.compareTo(a.value));
    creditors.sort((a, b) => b.value.compareTo(a.value));

    // Step 3: Greedily match debtors with creditors
    final newSettlements = <Settlement>[];
    int i = 0, j = 0;

    final debtorAmounts = debtors.map((e) => e.value).toList();
    final creditorAmounts = creditors.map((e) => e.value).toList();

    while (i < debtors.length && j < creditors.length) {
      final amount = debtorAmounts[i] < creditorAmounts[j]
          ? debtorAmounts[i]
          : creditorAmounts[j];

      newSettlements.add(Settlement(
        id: const Uuid().v4(),
        fromId: debtors[i].key,
        toId: creditors[j].key,
        amount: double.parse(amount.toStringAsFixed(2)),
      ));

      debtorAmounts[i] -= amount;
      creditorAmounts[j] -= amount;

      if (debtorAmounts[i] < 0.01) i++;
      if (creditorAmounts[j] < 0.01) j++;
    }

    // Combine: previously settled + new pending
    return [...previouslySettled, ...newSettlements];
  }

  // ── Analytics ──
  Map<String, double> getCategorySpending(String tripId) {
    final trip = getTripById(tripId);
    if (trip == null) return {};
    return trip.spendingByCategory;
  }

  List<MapEntry<DateTime, double>> getDailySpending(String tripId) {
    final trip = getTripById(tripId);
    if (trip == null) return [];

    final dailyMap = <DateTime, double>{};
    for (var date = trip.startDate;
        date.isBefore(trip.endDate.add(const Duration(days: 1)));
        date = date.add(const Duration(days: 1))) {
      final dayKey = DateTime(date.year, date.month, date.day);
      dailyMap[dayKey] = 0;
    }

    for (final expense in trip.expenses.where((e) => !e.isDeleted)) {
      final dayKey = DateTime(expense.createdAt.year, expense.createdAt.month, expense.createdAt.day);
      dailyMap[dayKey] = (dailyMap[dayKey] ?? 0) + expense.amount;
    }

    final entries = dailyMap.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return entries;
  }

  // ── Helper for creating expenses ──
  List<ExpenseSplit> createEqualSplits(List<String> participantIds, double totalAmount) {
    final share = totalAmount / participantIds.length;
    return participantIds
        .map((id) => ExpenseSplit(
              participantId: id,
              amount: double.parse(share.toStringAsFixed(2)),
              percentage: 100 / participantIds.length,
            ))
        .toList();
  }

  List<ExpenseSplit> createCustomSplits(Map<String, double> amounts) {
    return amounts.entries
        .map((e) => ExpenseSplit(participantId: e.key, amount: e.value))
        .toList();
  }

  List<ExpenseSplit> createPercentageSplits(
      Map<String, double> percentages, double totalAmount) {
    return percentages.entries
        .map((e) => ExpenseSplit(
              participantId: e.key,
              amount: double.parse((totalAmount * e.value / 100).toStringAsFixed(2)),
              percentage: e.value,
            ))
        .toList();
  }

  // ── Reset / Clear ──
  Future<void> clearAllData() async {
    _trips = [];
    await _tripsBox.clear();
    notifyListeners();
  }

  Future<void> resetToSeedData() async {
    _currentUserId = 'p1';
    _currentUserName = 'Aishwarya';
    await _saveSettings();
    _trips = SeedData.trips;
    // Calculate initial settlements for seed trips
    for (int i = 0; i < _trips.length; i++) {
      final settlements = calculateMinimumSettlements(_trips[i]);
      _trips[i] = _trips[i].copyWith(settlements: settlements);
    }
    await _saveTrips();
    notifyListeners();
  }
}
