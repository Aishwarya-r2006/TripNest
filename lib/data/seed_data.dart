import 'models/trip.dart';
import 'models/participant.dart';
import 'models/expense.dart';
import 'models/expense_split.dart';
import 'models/activity_log.dart';
import 'models/chat_message.dart';
import 'models/trip_plan_item.dart';
import '../core/constants/app_constants.dart';

class SeedData {
  static List<Trip> get trips => [_baliTrip, _manaliTrip, _dubaiTrip];

  static final _baliTrip = Trip(
    id: 'trip_bali',
    name: 'Bali Getaway',
    emoji: '🏝️',
    description: 'Island paradise trip',
    coverImage: AppConstants.baliImage,
    startDate: DateTime(2025, 3, 15),
    endDate: DateTime(2025, 3, 22),
    participants: _baliParticipants,
    expenses: _baliExpenses,
    planItems: _baliPlanItems,
    chatMessages: _baliChat,
    activityLogs: _baliLogs,
    settlements: [],
    createdBy: 'p1',
    createdAt: DateTime(2025, 2, 20),
  );

  static final _manaliTrip = Trip(
    id: 'trip_manali',
    name: 'Manali Snow',
    emoji: '🏔️',
    description: 'Mountain adventure',
    coverImage: AppConstants.manaliImage,
    startDate: DateTime(2025, 4, 1),
    endDate: DateTime(2025, 4, 5),
    participants: _manaliParticipants,
    expenses: _manaliExpenses,
    planItems: [],
    chatMessages: [],
    activityLogs: _manaliLogs,
    settlements: [],
    createdBy: 'p1',
    createdAt: DateTime(2025, 3, 10),
  );

  static final _dubaiTrip = Trip(
    id: 'trip_dubai',
    name: 'Dubai Luxury',
    emoji: '🏙️',
    description: 'Shopping and sightseeing',
    coverImage: AppConstants.dubaiImage,
    startDate: DateTime(2025, 5, 10),
    endDate: DateTime(2025, 5, 16),
    participants: _dubaiParticipants,
    expenses: [],
    planItems: [],
    chatMessages: [],
    activityLogs: [
      ActivityLog(id: 'al_d1', tripId: 'trip_dubai', type: 'trip_created', message: 'Aishwarya created the trip "Dubai Luxury" 🏙️', userId: 'p1', timestamp: DateTime(2025, 4, 20)),
      ActivityLog(id: 'al_d2', tripId: 'trip_dubai', type: 'participant_added', message: 'Adithya joined the trip', userId: 'p5', timestamp: DateTime(2025, 4, 20)),
      ActivityLog(id: 'al_d3', tripId: 'trip_dubai', type: 'participant_added', message: 'Kavin joined the trip', userId: 'p6', timestamp: DateTime(2025, 4, 21)),
    ],
    settlements: [],
    createdBy: 'p1',
    createdAt: DateTime(2025, 4, 20),
  );

  // ── Participants ──
  // Bali: Aishwarya, Prathibha, Ramesh Kumar, Sreenithi
  static final _baliParticipants = [
    Participant(id: 'p1', name: 'Aishwarya', email: 'aishwarya@email.com'),
    Participant(id: 'p2', name: 'Prathibha', email: 'prathibha@email.com'),
    Participant(id: 'p3', name: 'Ramesh Kumar', email: 'rameshkumar@email.com'),
    Participant(id: 'p4', name: 'Sreenithi', email: 'sreenithi@email.com'),
  ];

  // Manali: Aishwarya, Adithya, Kavin
  static final _manaliParticipants = [
    Participant(id: 'p1', name: 'Aishwarya', email: 'aishwarya@email.com'),
    Participant(id: 'p5', name: 'Adithya', email: 'adithya@email.com'),
    Participant(id: 'p6', name: 'Kavin', email: 'kavin@email.com'),
  ];

  // Dubai: Aishwarya, Adithya, Kavin
  static final _dubaiParticipants = [
    Participant(id: 'p1', name: 'Aishwarya', email: 'aishwarya@email.com'),
    Participant(id: 'p5', name: 'Adithya', email: 'adithya@email.com'),
    Participant(id: 'p6', name: 'Kavin', email: 'kavin@email.com'),
  ];

  // ── Bali Expenses ──
  static final _baliExpenses = [
    Expense(id: 'e1', tripId: 'trip_bali', paidById: 'p1', description: 'Flight Tickets', amount: 18000, category: 'Transport', splitType: 'equal',
      splits: [ExpenseSplit(participantId: 'p1', amount: 4500), ExpenseSplit(participantId: 'p2', amount: 4500), ExpenseSplit(participantId: 'p3', amount: 4500), ExpenseSplit(participantId: 'p4', amount: 4500)],
      createdAt: DateTime(2025, 3, 15)),
    Expense(id: 'e2', tripId: 'trip_bali', paidById: 'p3', description: 'Villa Booking', amount: 24000, category: 'Stay', splitType: 'equal',
      splits: [ExpenseSplit(participantId: 'p1', amount: 6000), ExpenseSplit(participantId: 'p2', amount: 6000), ExpenseSplit(participantId: 'p3', amount: 6000), ExpenseSplit(participantId: 'p4', amount: 6000)],
      createdAt: DateTime(2025, 3, 15)),
    Expense(id: 'e3', tripId: 'trip_bali', paidById: 'p2', description: 'Dinner at Beach Shack', amount: 4200, category: 'Food', splitType: 'equal',
      splits: [ExpenseSplit(participantId: 'p1', amount: 1050), ExpenseSplit(participantId: 'p2', amount: 1050), ExpenseSplit(participantId: 'p3', amount: 1050), ExpenseSplit(participantId: 'p4', amount: 1050)],
      createdAt: DateTime(2025, 3, 16)),
    Expense(id: 'e4', tripId: 'trip_bali', paidById: 'p4', description: 'Temple Tour Guide', amount: 3200, category: 'Activities', splitType: 'equal',
      splits: [ExpenseSplit(participantId: 'p1', amount: 800), ExpenseSplit(participantId: 'p2', amount: 800), ExpenseSplit(participantId: 'p3', amount: 800), ExpenseSplit(participantId: 'p4', amount: 800)],
      createdAt: DateTime(2025, 3, 17)),
    Expense(id: 'e5', tripId: 'trip_bali', paidById: 'p1', description: 'Souvenirs Shopping', amount: 5500, category: 'Shopping', splitType: 'equal',
      splits: [ExpenseSplit(participantId: 'p1', amount: 1375), ExpenseSplit(participantId: 'p2', amount: 1375), ExpenseSplit(participantId: 'p3', amount: 1375), ExpenseSplit(participantId: 'p4', amount: 1375)],
      createdAt: DateTime(2025, 3, 19)),
  ];

  // ── Manali Expenses ──
  static final _manaliExpenses = [
    Expense(id: 'e6', tripId: 'trip_manali', paidById: 'p1', description: 'Mountain Cabin', amount: 9000, category: 'Stay', splitType: 'equal',
      splits: [ExpenseSplit(participantId: 'p1', amount: 3000), ExpenseSplit(participantId: 'p5', amount: 3000), ExpenseSplit(participantId: 'p6', amount: 3000)],
      createdAt: DateTime(2025, 4, 1)),
    Expense(id: 'e7', tripId: 'trip_manali', paidById: 'p5', description: 'Skiing Equipment', amount: 4500, category: 'Activities', splitType: 'equal',
      splits: [ExpenseSplit(participantId: 'p1', amount: 1500), ExpenseSplit(participantId: 'p5', amount: 1500), ExpenseSplit(participantId: 'p6', amount: 1500)],
      createdAt: DateTime(2025, 4, 2)),
  ];

  // ── Activity Logs ──
  static final _baliLogs = [
    ActivityLog(id: 'al1', tripId: 'trip_bali', type: 'trip_created', message: 'Aishwarya created the trip "Bali Getaway" 🏝️', userId: 'p1', timestamp: DateTime(2025, 2, 20)),
    ActivityLog(id: 'al2', tripId: 'trip_bali', type: 'participant_added', message: 'Prathibha joined the trip', userId: 'p2', timestamp: DateTime(2025, 2, 21)),
    ActivityLog(id: 'al3', tripId: 'trip_bali', type: 'participant_added', message: 'Ramesh Kumar joined the trip', userId: 'p3', timestamp: DateTime(2025, 2, 21)),
    ActivityLog(id: 'al4', tripId: 'trip_bali', type: 'participant_added', message: 'Sreenithi joined the trip', userId: 'p4', timestamp: DateTime(2025, 2, 22)),
    ActivityLog(id: 'al5', tripId: 'trip_bali', type: 'expense_added', message: 'Aishwarya added "Flight Tickets" - ₹18,000', userId: 'p1', timestamp: DateTime(2025, 3, 15)),
    ActivityLog(id: 'al6', tripId: 'trip_bali', type: 'expense_added', message: 'Prathibha added "Dinner at Beach Shack" - ₹4,200', userId: 'p2', timestamp: DateTime(2025, 3, 16)),
    ActivityLog(id: 'al7', tripId: 'trip_bali', type: 'expense_added', message: 'Ramesh Kumar added "Villa Booking" - ₹24,000', userId: 'p3', timestamp: DateTime(2025, 3, 15)),
  ];

  static final _manaliLogs = [
    ActivityLog(id: 'al8', tripId: 'trip_manali', type: 'trip_created', message: 'Aishwarya created the trip "Manali Snow" 🏔️', userId: 'p1', timestamp: DateTime(2025, 3, 10)),
    ActivityLog(id: 'al9', tripId: 'trip_manali', type: 'participant_added', message: 'Adithya joined the trip', userId: 'p5', timestamp: DateTime(2025, 3, 10)),
    ActivityLog(id: 'al10', tripId: 'trip_manali', type: 'participant_added', message: 'Kavin joined the trip', userId: 'p6', timestamp: DateTime(2025, 3, 10)),
    ActivityLog(id: 'al11', tripId: 'trip_manali', type: 'expense_added', message: 'Aishwarya added "Mountain Cabin" - ₹9,000', userId: 'p1', timestamp: DateTime(2025, 4, 1)),
  ];

  // ── Bali Chat ──
  static final _baliChat = [
    ChatMessage(id: 'c1', tripId: 'trip_bali', senderId: 'p1', senderName: 'Aishwarya', message: 'Bali trip is on! 🎉', timestamp: DateTime(2025, 3, 14, 10, 0)),
    ChatMessage(id: 'c2', tripId: 'trip_bali', senderId: 'p2', senderName: 'Prathibha', message: 'Can\'t wait! Packed already 🧳', timestamp: DateTime(2025, 3, 14, 10, 5)),
    ChatMessage(id: 'c3', tripId: 'trip_bali', senderId: 'p3', senderName: 'Ramesh Kumar', message: 'Let\'s visit the temples first!', timestamp: DateTime(2025, 3, 14, 10, 12)),
    ChatMessage(id: 'c4', tripId: 'trip_bali', senderId: 'p4', senderName: 'Sreenithi', message: 'I\'ll handle the souvenirs shopping 🛍️', timestamp: DateTime(2025, 3, 14, 10, 18)),
    ChatMessage(id: 'c5', tripId: 'trip_bali', senderId: 'p1', senderName: 'Aishwarya', message: 'Flight tickets are booked! ✈️', timestamp: DateTime(2025, 3, 14, 11, 0)),
  ];

  // ── Bali Plan Items ──
  static final _baliPlanItems = [
    TripPlanItem(id: 'tp1', tripId: 'trip_bali', date: DateTime(2025, 3, 15), time: '09:00 AM', title: 'Airport Pickup', icon: '✈️', location: 'Ngurah Rai Airport', order: 1),
    TripPlanItem(id: 'tp2', tripId: 'trip_bali', date: DateTime(2025, 3, 15), time: '12:00 PM', title: 'Check-in Resort', icon: '🏨', location: 'Nusa Dua Beach Resort', order: 2),
    TripPlanItem(id: 'tp3', tripId: 'trip_bali', date: DateTime(2025, 3, 15), time: '07:00 PM', title: 'Welcome Dinner', icon: '🍽️', location: 'Jimbaran Bay', order: 3),
    TripPlanItem(id: 'tp4', tripId: 'trip_bali', date: DateTime(2025, 3, 16), time: '08:00 AM', title: 'Sunrise at Ubud', icon: '🌅', location: 'Ubud Rice Terraces', order: 1),
    TripPlanItem(id: 'tp5', tripId: 'trip_bali', date: DateTime(2025, 3, 16), time: '02:00 PM', title: 'Temple Visit', icon: '🛕', location: 'Tanah Lot Temple', order: 2),
  ];

  // ── Explore Destinations ──
  static List<Map<String, dynamic>> get exploreDestinations => [
    {'name': 'Bali', 'country': 'Indonesia', 'region': 'Southeast Asia', 'emoji': '🏝️', 'image': AppConstants.baliImage, 'rating': 4.8, 'temperature': '28°C', 'tags': ['Popular', 'Beach', 'Budget']},
    {'name': 'Santorini', 'country': 'Greece', 'region': 'Europe', 'emoji': '🏛️', 'image': AppConstants.santoriniImage, 'rating': 4.9, 'temperature': '24°C', 'tags': ['Popular', 'Beach', 'City']},
    {'name': 'Maldives', 'country': 'Maldives', 'region': 'South Asia', 'emoji': '🐠', 'image': AppConstants.maldivesImage, 'rating': 4.7, 'temperature': '30°C', 'tags': ['Popular', 'Beach']},
    {'name': 'Positano', 'country': 'Italy', 'region': 'Europe', 'emoji': '🍝', 'image': AppConstants.positanoImage, 'rating': 4.6, 'temperature': '22°C', 'tags': ['Beach', 'Budget']},
    {'name': 'Dubai', 'country': 'UAE', 'region': 'Middle East', 'emoji': '🏙️', 'image': AppConstants.dubaiImage, 'rating': 4.5, 'temperature': '35°C', 'tags': ['Popular', 'City']},
  ];
}
