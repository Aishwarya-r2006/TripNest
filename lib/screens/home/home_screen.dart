import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/trip.dart';
import '../../data/models/participant.dart';
import '../../data/models/activity_log.dart';
import '../../widgets/cards/trip_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(
      builder: (context, provider, _) {
        final user = provider.currentUser;
        
        // Filter trips dynamically based on search query
        final trips = provider.trips.where((trip) {
          final query = _searchQuery.toLowerCase();
          final matchesName = trip.name.toLowerCase().contains(query);
          final matchesDesc = trip.description.toLowerCase().contains(query);
          return matchesName || matchesDesc;
        }).toList();

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Greeting row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${Helpers.getGreeting()} 👋',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ).animate().fadeIn(duration: 400.ms),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Hi, ${user.name}',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Theme.of(context).colorScheme.onSurface,
                                      letterSpacing: -0.5,
                                    ),
                                  ).animate().fadeIn(delay: 100.ms, duration: 400.ms)
                                      .slideX(begin: -0.1, curve: Curves.easeOut),
                                ],
                              ),
                            ),
                            // Profile avatar
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: AppConstants.primaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppConstants.primaryPurple.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                  child: Text(
                                    user.initials,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ).animate().fadeIn(delay: 200.ms).scale(
                              begin: const Offset(0.8, 0.8),
                              curve: Curves.easeOutBack,
                              duration: 500.ms,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Search bar
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
                              width: 0.5,
                            ),
                          ),
                          child: TextField(
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Search trips, destinations...',
                              hintStyle: TextStyle(
                                color: AppConstants.textMuted,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: AppConstants.textMuted,
                                  size: 20,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                          ),
                        ).animate().fadeIn(delay: 300.ms, duration: 400.ms)
                            .slideY(begin: 0.2, curve: Curves.easeOut),

                        const SizedBox(height: 28),

                        // Section title
                        Row(
                          children: [
                            Text(
                              trips.isEmpty ? 'Your Trips' : 'Upcoming Trips',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppConstants.primaryPurple.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${trips.length} trips',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppConstants.primaryPurple,
                                ),
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // Empty state or trip cards
                if (trips.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
                      child: Column(
                        children: [
                          const Text('✈️', style: TextStyle(fontSize: 64)),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isEmpty ? 'No trips yet' : 'No matching trips',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _searchQuery.isEmpty 
                                ? 'Create your first trip and start\ntracking expenses together!'
                                : 'Try searching for something else.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                              height: 1.5,
                            ),
                          ),
                          if (_searchQuery.isEmpty) ...[
                            const SizedBox(height: 24),
                            SizedBox(
                              width: 200,
                              height: 48,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: AppConstants.primaryGradient,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: AppConstants.purpleShadow,
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () => _showCreateTripSheet(context),
                                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                                  label: const Text('Create Trip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ).animate().fadeIn(delay: 500.ms, duration: 600.ms),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return TripCard(
                            trip: trips[index],
                            currentUserId: provider.currentUserId,
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/trip-details',
                                arguments: trips[index].id,
                              );
                            },
                          ).animate()
                              .fadeIn(delay: (500 + index * 100).ms, duration: 500.ms)
                              .slideY(begin: 0.15, curve: Curves.easeOut);
                        },
                        childCount: trips.length,
                      ),
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 100),
                ),
              ],
            ),
          ),
          floatingActionButton: Container(
            decoration: BoxDecoration(
              gradient: AppConstants.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: AppConstants.purpleShadow,
            ),
            child: FloatingActionButton(
              onPressed: () {
                _showCreateTripSheet(context);
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            ),
          ).animate().fadeIn(delay: 800.ms).scale(
            begin: const Offset(0, 0),
            curve: Curves.elasticOut,
            duration: 800.ms,
          ),
        );
      },
    );
  }

  void _showCreateTripSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const _CreateTripSheet(),
      ),
    );
  }
}

class _CreateTripSheet extends StatefulWidget {
  const _CreateTripSheet();

  @override
  State<_CreateTripSheet> createState() => _CreateTripSheetState();
}

class _CreateTripSheetState extends State<_CreateTripSheet> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _participantController = TextEditingController();
  final List<String> _tempParticipantNames = [];
  String _selectedEmoji = '✈️';
  DateTime _startDate = DateTime.now().add(const Duration(days: 7));
  DateTime _endDate = DateTime.now().add(const Duration(days: 14));

  final List<String> _emojis = ['✈️', '🏖️', '🏔️', '🏙️', '🌴', '🗺️', '🚗', '🏕️', '🎿', '🚢'];

  final List<Map<String, String>> _coverImages = [
    {'name': 'Beach', 'url': AppConstants.beachImage},
    {'name': 'Mountain', 'url': AppConstants.mountainImage},
    {'name': 'City', 'url': AppConstants.cityImage},
    {'name': 'Bali', 'url': AppConstants.baliImage},
    {'name': 'Santorini', 'url': AppConstants.santoriniImage},
  ];
  int _selectedCoverIndex = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _participantController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle bar
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppConstants.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Row(
              children: [
                const Text(
                  'Create New Trip',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Form content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  // Trip Name
                  const Text('Trip Name *', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'e.g., Goa Weekend, Europe Trip',
                      prefixIcon: const Icon(Icons.flight_takeoff_rounded, color: AppConstants.primaryPurple),
                      filled: true,
                      fillColor: AppConstants.surfaceGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  const Text('Description', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _descController,
                    decoration: InputDecoration(
                      hintText: 'A short description of the trip',
                      prefixIcon: const Icon(Icons.description_rounded, color: AppConstants.primaryPurple),
                      filled: true,
                      fillColor: AppConstants.surfaceGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Add Participants Section
                  const Text('Add Participants', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _participantController,
                          decoration: InputDecoration(
                            hintText: 'Participant name (e.g., Sneha)',
                            prefixIcon: const Icon(Icons.person_add_rounded, color: AppConstants.primaryPurple),
                            filled: true,
                            fillColor: AppConstants.surfaceGrey,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onSubmitted: (_) => _addParticipant(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          gradient: AppConstants.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: AppConstants.purpleShadow,
                        ),
                        child: IconButton(
                          onPressed: _addParticipant,
                          icon: const Icon(Icons.add_rounded, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_tempParticipantNames.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _tempParticipantNames.map((name) {
                        return Chip(
                          label: Text(
                            name,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          backgroundColor: AppConstants.primaryPurple.withValues(alpha: 0.08),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          deleteIcon: const Icon(Icons.close_rounded, size: 16),
                          onDeleted: () {
                            setState(() {
                              _tempParticipantNames.remove(name);
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // Emoji selector
                  const Text('Trip Emoji', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 50,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _emojis.length,
                      itemBuilder: (context, index) {
                        final emoji = _emojis[index];
                        final isSelected = emoji == _selectedEmoji;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedEmoji = emoji),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 50,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppConstants.primaryPurple.withValues(alpha: 0.12)
                                  : AppConstants.surfaceGrey,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppConstants.primaryPurple : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: Text(emoji, style: const TextStyle(fontSize: 24)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Cover image selector
                  const Text('Cover Image', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _coverImages.length,
                      itemBuilder: (context, index) {
                        final isSelected = index == _selectedCoverIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCoverIndex = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 100,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppConstants.primaryPurple : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Container(
                                    decoration: const BoxDecoration(
                                      gradient: AppConstants.purplePinkGradient,
                                    ),
                                    child: Center(
                                      child: Text(
                                        _coverImages[index]['name']!,
                                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Date selectors
                  Row(
                    children: [
                      Expanded(
                        child: _dateField(
                          label: 'Start Date',
                          date: _startDate,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: DateTime.now().subtract(const Duration(days: 30)),
                              lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                            );
                            if (picked != null) setState(() => _startDate = picked);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _dateField(
                          label: 'End Date',
                          date: _endDate,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _endDate,
                              firstDate: _startDate,
                              lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                            );
                            if (picked != null) setState(() => _endDate = picked);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          // Create button
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: SizedBox(
              width: double.infinity,
              height: 56,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppConstants.purpleShadow,
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _createTrip(context),
                  icon: const Icon(Icons.check_rounded, color: Colors.white),
                  label: const Text(
                    'Create Trip',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateField({required String label, required DateTime date, required VoidCallback onTap}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppConstants.surfaceGrey,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 16, color: AppConstants.primaryPurple),
                const SizedBox(width: 8),
                Text(
                  Helpers.formatDate(date),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _addParticipant() {
    final name = _participantController.text.trim();
    if (name.isNotEmpty && !_tempParticipantNames.contains(name)) {
      setState(() {
        _tempParticipantNames.add(name);
        _participantController.clear();
      });
    }
  }

  void _createTrip(BuildContext context) {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter a trip name'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final provider = Provider.of<TripProvider>(context, listen: false);
    final tripId = const Uuid().v4();

    // Map temp participant names into standard Participant objects
    final List<Participant> tripParticipants = [
      provider.currentUser,
      ..._tempParticipantNames.map((pName) => Participant(
        id: const Uuid().v4(),
        name: pName,
        email: '${pName.toLowerCase().replaceAll(' ', '')}@example.com',
      )),
    ];

    final trip = Trip(
      id: tripId,
      name: name,
      emoji: _selectedEmoji,
      description: _descController.text.trim(),
      coverImage: _coverImages[_selectedCoverIndex]['url']!,
      startDate: _startDate,
      endDate: _endDate,
      participants: tripParticipants,
      createdBy: provider.currentUserId,
      createdAt: DateTime.now(),
      activityLogs: [
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'trip_created',
          message: '${provider.currentUserName} created the trip "$name" $_selectedEmoji',
          userId: provider.currentUserId,
          timestamp: DateTime.now(),
        ),
        ..._tempParticipantNames.map((pName) => ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'participant_added',
          message: '$pName joined the trip',
          userId: provider.currentUserId,
          timestamp: DateTime.now(),
        )),
      ],
    );

    provider.addTrip(trip);
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Trip "$name" created! 🎉'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: AppConstants.successGreen,
      ),
    );
  }
}
