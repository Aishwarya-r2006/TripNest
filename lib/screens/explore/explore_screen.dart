import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../data/seed_data.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/trip.dart';
import '../../data/models/activity_log.dart';

class ExploreScreen extends StatefulWidget {
  /// Optional callback to switch the bottom nav to Trips tab after planning.
  final VoidCallback? onNavigateToTrips;

  const ExploreScreen({super.key, this.onNavigateToTrips});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _selectedIndex = 0;
  String _activeFilter = 'All';
  String _searchQuery = '';
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _filters = ['All', 'Popular', 'Budget', 'Beach', 'City'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allDestinations = SeedData.exploreDestinations;
    final theme = Theme.of(context);

    // Apply active filter (category)
    var destinations = _activeFilter == 'All'
        ? allDestinations
        : allDestinations.where((d) {
            final tags = (d['tags'] as List<String>?) ?? [];
            return tags.contains(_activeFilter);
          }).toList();

    // Apply search query filter
    if (_searchQuery.isNotEmpty) {
      destinations = destinations.where((d) {
        final name = (d['name'] as String).toLowerCase();
        final country = (d['country'] as String).toLowerCase();
        final region = (d['region'] as String).toLowerCase();
        final q = _searchQuery.toLowerCase();
        return name.contains(q) || country.contains(q) || region.contains(q);
      }).toList();
    }

    // Guard against empty filtered list
    if (destinations.isEmpty) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildFilterChips(context),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🔍', style: TextStyle(fontSize: 48)),
                      const SizedBox(height: 12),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'No destinations match "$_searchQuery"'
                            : 'No destinations match this filter',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                      if (_searchQuery.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              _searchQuery = '';
                              _searchController.clear();
                              _isSearching = false;
                            });
                          },
                          icon: const Icon(Icons.clear_all_rounded, color: Colors.white),
                          label: const Text('Clear Search', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Clamp selected index
    if (_selectedIndex >= destinations.length) {
      _selectedIndex = 0;
    }
    final selected = destinations[_selectedIndex];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(context),

            const SizedBox(height: 12),

            // Filter chips (replaces 3D/Map toggle)
            _buildFilterChips(context),

            const SizedBox(height: 16),

            // Large destination preview
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Destination image
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
                          return Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.center,
                            children: <Widget>[
                              ...previousChildren,
                              ?currentChild,
                            ],
                          );
                        },
                        child: SizedBox.expand(
                          key: ValueKey(selected['image']),
                          child: CachedNetworkImage(
                            imageUrl: selected['image'] as String,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              decoration: const BoxDecoration(
                                gradient: AppConstants.purplePinkGradient,
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              decoration: const BoxDecoration(
                                gradient: AppConstants.oceanGradient,
                              ),
                              child: Center(
                                child: Text(selected['emoji'] as String, style: const TextStyle(fontSize: 64)),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Gradient overlay
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 200,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.7),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),

                      // Destination info card
                      Positioned(
                        bottom: 20,
                        left: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    selected['emoji'] as String,
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${selected['name']}, ${selected['country']}',
                                          style: const TextStyle(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          selected['region'] as String,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.white.withValues(alpha: 0.7),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  _infoBadge(Icons.star_rounded, '${selected['rating']}', Colors.amber),
                                  const SizedBox(width: 10),
                                  _infoBadge(Icons.thermostat_rounded, selected['temperature'] as String, AppConstants.accentOrange),
                                  const Spacer(),
                                  GestureDetector(
                                    onTap: () => _planTrip(context, selected),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        gradient: AppConstants.primaryGradient,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Plan Trip',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 500.ms).scale(begin: const Offset(0.95, 0.95), curve: Curves.easeOut),
              ),
            ),

            const SizedBox(height: 20),

            // Horizontal destination carousel
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: destinations.length,
                itemBuilder: (context, index) {
                  final dest = destinations[index];
                  final isSelected = index == _selectedIndex;

                  return GestureDetector(
                    onTap: () => setState(() => _selectedIndex = index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 80,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? AppConstants.primaryPurple : Colors.transparent,
                          width: 2.5,
                        ),
                        boxShadow: isSelected ? AppConstants.purpleShadow : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CachedNetworkImage(
                              imageUrl: dest['image'] as String,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(color: AppConstants.surfaceGrey),
                              errorWidget: (context, url, error) => Container(
                                color: AppConstants.surfaceGrey,
                                child: Center(child: Text(dest['emoji'] as String)),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.5)],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              left: 8,
                              right: 8,
                              child: Text(
                                dest['name'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: (index * 100).ms, duration: 400.ms)
                      .slideY(begin: 0.2, curve: Curves.easeOut);
                },
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        child: SizedBox(
          height: 48,
          child: _isSearching
              ? Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search_rounded, color: AppConstants.primaryPurple, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                autofocus: true,
                                style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w500),
                                decoration: InputDecoration(
                                  hintText: 'Search destinations...',
                                  hintStyle: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.5), fontSize: 13),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                                onChanged: (val) {
                                  setState(() {
                                    _searchQuery = val;
                                    _selectedIndex = 0;
                                  });
                                },
                              ),
                            ),
                            if (_searchQuery.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _searchController.clear();
                                  });
                                },
                                child: Icon(Icons.clear_rounded, color: theme.colorScheme.onSurface.withValues(alpha: 0.5), size: 18),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isSearching = false;
                          _searchQuery = '';
                          _searchController.clear();
                        });
                      },
                      child: Text('Cancel', style: TextStyle(color: AppConstants.primaryPurple, fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Text(
                      'Explore',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _isSearching = true;
                        });
                      },
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.search_rounded, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildFilterChips(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _activeFilter == filter;
          return GestureDetector(
            onTap: () => setState(() {
              _activeFilter = filter;
              _selectedIndex = 0;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppConstants.primaryPurple : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                boxShadow: isSelected ? AppConstants.purpleShadow : null,
              ),
              child: Center(
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _planTrip(BuildContext context, Map<String, dynamic> destination) {
    final provider = Provider.of<TripProvider>(context, listen: false);
    final tripId = const Uuid().v4();
    final destName = destination['name'] as String;
    final destCountry = destination['country'] as String;
    final destEmoji = destination['emoji'] as String;

    final trip = Trip(
      id: tripId,
      name: '$destName Trip',
      emoji: destEmoji,
      description: 'Trip to $destName, $destCountry',
      coverImage: destination['image'] as String,
      startDate: DateTime.now().add(const Duration(days: 14)),
      endDate: DateTime.now().add(const Duration(days: 21)),
      participants: [provider.currentUser],
      createdBy: provider.currentUserId,
      createdAt: DateTime.now(),
      activityLogs: [
        ActivityLog(
          id: const Uuid().v4(),
          tripId: tripId,
          type: 'trip_created',
          message: '${provider.currentUserName} planned a trip to $destName $destEmoji',
          userId: provider.currentUserId,
          timestamp: DateTime.now(),
        ),
      ],
    );

    provider.addTrip(trip);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$destEmoji Added to TripNest'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppConstants.successGreen,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );

    // Navigate to Trips tab
    if (widget.onNavigateToTrips != null) {
      widget.onNavigateToTrips!();
    }
  }

  Widget _infoBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 15),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
