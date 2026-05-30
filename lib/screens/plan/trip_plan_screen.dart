import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/trip_plan_item.dart';

class TripPlanScreen extends StatefulWidget {
  final String tripId;
  const TripPlanScreen({super.key, required this.tripId});
  @override
  State<TripPlanScreen> createState() => _TripPlanScreenState();
}

class _TripPlanScreenState extends State<TripPlanScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  int _selectedDayIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(() { setState(() { _selectedDayIndex = _tabController.index; }); });
  }

  @override
  void dispose() { _tabController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<TripProvider>(builder: (context, provider, _) {
      final trip = provider.getTripById(widget.tripId);
      if (trip == null) return const Scaffold(body: Center(child: Text('Trip not found')));

      final totalDays = trip.endDate.difference(trip.startDate).inDays + 1;
      final dates = List.generate(totalDays, (i) => trip.startDate.add(Duration(days: i)));

      if (_tabController.length != totalDays) {
        _tabController.dispose();
        _tabController = TabController(length: totalDays, vsync: this);
        _tabController.addListener(() { setState(() { _selectedDayIndex = _tabController.index; }); });
      }

      final selectedDate = dates[_selectedDayIndex];
      final dayActivities = trip.planItems.where((item) =>
        item.date.year == selectedDate.year && item.date.month == selectedDate.month && item.date.day == selectedDate.day).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(backgroundColor: theme.scaffoldBackgroundColor, elevation: 0,
          leading: IconButton(icon: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest, shape: BoxShape.circle),
            child: Icon(Icons.arrow_back_rounded, size: 20, color: theme.colorScheme.onSurface)), onPressed: () => Navigator.pop(context)),
          title: Column(children: [
            Text('Itinerary Plan', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: theme.colorScheme.onSurface)),
            Text(trip.name, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
          ]), centerTitle: true),
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Day tabs
          Container(height: 70, padding: const EdgeInsets.symmetric(vertical: 8),
            child: TabBar(controller: _tabController, isScrollable: true, dividerColor: Colors.transparent,
              indicator: const BoxDecoration(), tabAlignment: TabAlignment.start, padding: const EdgeInsets.symmetric(horizontal: 16),
              tabs: dates.asMap().entries.map((entry) {
                final isSelected = entry.key == _selectedDayIndex;
                return Tab(child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(color: isSelected ? AppConstants.primaryPurple : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16), boxShadow: isSelected ? AppConstants.purpleShadow : null),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('Day ${entry.key + 1}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isSelected ? Colors.white : theme.colorScheme.onSurface)),
                    const SizedBox(height: 2),
                    Text(Helpers.formatDate(entry.value), style: TextStyle(fontSize: 11, color: isSelected ? Colors.white.withValues(alpha: 0.8) : theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                  ])));
              }).toList())),

          const SizedBox(height: 8),

          // Summary header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('Activities Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface)),
              Text('${dayActivities.length} events', style: const TextStyle(fontSize: 13, color: AppConstants.primaryPurple, fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(height: 16),

          Expanded(child: SingleChildScrollView(physics: const BouncingScrollPhysics(), padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (dayActivities.isEmpty)
                Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 40), child: Column(children: [
                  const Text('📋', style: TextStyle(fontSize: 48)), const SizedBox(height: 12),
                  Text('No activities planned for this day.', style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.5))),
                ])))
              else
                ListView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: dayActivities.length,
                  itemBuilder: (c, i) {
                    final act = dayActivities[i]; final isLast = i == dayActivities.length - 1;
                    return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Column(children: [
                        Container(width: 32, height: 32, decoration: BoxDecoration(color: AppConstants.primaryPurple.withValues(alpha: 0.12), shape: BoxShape.circle),
                          child: Center(child: Text(act.icon, style: const TextStyle(fontSize: 16)))),
                        if (!isLast) Expanded(child: Container(width: 2, color: theme.colorScheme.outline.withValues(alpha: 0.2))),
                      ]),
                      const SizedBox(width: 16),
                      Expanded(child: Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: theme.colorScheme.surface, borderRadius: BorderRadius.circular(18), boxShadow: isDark ? AppConstants.darkSoftShadow : AppConstants.softShadow),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text(act.time, style: const TextStyle(color: AppConstants.primaryPurple, fontWeight: FontWeight.w700, fontSize: 13)),
                            if (act.location.isNotEmpty) Row(children: [
                              Icon(Icons.location_on_outlined, size: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)), const SizedBox(width: 2),
                              Text(act.location, style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.5), fontSize: 11)),
                            ]),
                          ]),
                          const SizedBox(height: 6),
                          Text(act.title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: theme.colorScheme.onSurface)),
                          if (act.description.isNotEmpty) ...[const SizedBox(height: 4),
                            Text(act.description, style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 13))],
                        ])).animate().fadeIn(delay: (i * 80).ms, duration: 400.ms).slideX(begin: 0.05)),
                    ]));
                  }),
              const SizedBox(height: 80),
            ]))),
        ]),
        bottomSheet: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: theme.colorScheme.surface, boxShadow: isDark ? AppConstants.darkSoftShadow : AppConstants.mediumShadow),
          child: SizedBox(width: double.infinity, height: 52, child: Container(
            decoration: BoxDecoration(gradient: AppConstants.primaryGradient, borderRadius: BorderRadius.circular(16), boxShadow: AppConstants.purpleShadow),
            child: ElevatedButton.icon(
              onPressed: () => _showAddActivityDialog(context, provider, selectedDate),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Add Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))))))),
      );
    });
  }

  void _showAddActivityDialog(BuildContext context, TripProvider provider, DateTime date) {
    final theme = Theme.of(context);
    final titleC = TextEditingController();
    final timeC = TextEditingController();
    final locationC = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppConstants.borderLight, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('Add Plan Activity', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface)),
              const SizedBox(height: 20),
              TextField(
                controller: titleC,
                decoration: InputDecoration(
                  hintText: 'Activity title (e.g. Scuba Diving)',
                  prefixIcon: const Icon(Icons.star_outline_rounded, color: AppConstants.primaryPurple),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: timeC,
                      decoration: InputDecoration(
                        hintText: 'Time (e.g. 10:00 AM)',
                        prefixIcon: const Icon(Icons.access_time_rounded, color: AppConstants.primaryPurple),
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerHighest,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: locationC,
                      decoration: InputDecoration(
                        hintText: 'Location',
                        prefixIcon: const Icon(Icons.location_on_outlined, color: AppConstants.primaryPurple),
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerHighest,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: Container(
                  decoration: BoxDecoration(gradient: AppConstants.primaryGradient, borderRadius: BorderRadius.circular(16), boxShadow: AppConstants.purpleShadow),
                  child: ElevatedButton(
                    onPressed: () {
                      if (titleC.text.trim().isNotEmpty) {
                        provider.addPlanItem(widget.tripId, TripPlanItem(
                          id: const Uuid().v4(), tripId: widget.tripId, date: date,
                          time: timeC.text.trim().isEmpty ? '12:00 PM' : timeC.text.trim(),
                          title: titleC.text.trim(), location: locationC.text.trim(),
                          order: 99, icon: '📍'));
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('Add to Itinerary', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
