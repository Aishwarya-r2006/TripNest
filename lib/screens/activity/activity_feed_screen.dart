import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/common/participant_avatar.dart';

class ActivityFeedScreen extends StatefulWidget {
  final String tripId;
  const ActivityFeedScreen({super.key, required this.tripId});
  @override
  State<ActivityFeedScreen> createState() => _ActivityFeedScreenState();
}

class _ActivityFeedScreenState extends State<ActivityFeedScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Expenses', 'Members', 'System'];

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(builder: (context, provider, _) {
      // If tripId is empty, show all activity across all trips
      final isGlobal = widget.tripId.isEmpty;
      var logs = isGlobal ? provider.getAllActivityLogs() : (provider.getTripById(widget.tripId)?.activityLogs.toList() ?? []);
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      if (_selectedFilter == 'Expenses') {
        logs = logs.where((l) => l.type.contains('expense')).toList();
      } else if (_selectedFilter == 'Members') {
        logs = logs.where((l) => l.type.contains('participant')).toList();
      } else if (_selectedFilter == 'System') {
        logs = logs.where((l) => l.type.contains('trip') || l.type.contains('settlement') || l.type.contains('premium')).toList();
      }

      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: isGlobal ? null : AppBar(backgroundColor: Theme.of(context).scaffoldBackgroundColor, elevation: 0,
          leading: IconButton(icon: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: AppConstants.surfaceGrey, shape: BoxShape.circle),
            child: const Icon(Icons.arrow_back_rounded, size: 20)), onPressed: () => Navigator.pop(context)),
          title: const Text('Activity Feed', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)), centerTitle: true),
        body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (isGlobal) Padding(padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Text('Activity', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)).animate().fadeIn(duration: 400.ms)),

          // Filter chips
          Container(height: 50, margin: const EdgeInsets.only(bottom: 12), child: ListView.builder(
            scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: _filters.length,
            itemBuilder: (c, i) {
              final filter = _filters[i]; final isSelected = _selectedFilter == filter;
              return GestureDetector(onTap: () => setState(() => _selectedFilter = filter),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200), margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: isSelected ? AppConstants.primaryPurple : Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12), boxShadow: isSelected ? AppConstants.purpleShadow : null),
                  child: Center(child: Text(filter, style: TextStyle(color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), fontWeight: FontWeight.w600, fontSize: 13)))));
            })),

          // Timeline
          Expanded(child: logs.isEmpty
            ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('📭', style: TextStyle(fontSize: 48)), const SizedBox(height: 12),
                Text('No activities yet', style: TextStyle(color: AppConstants.textMuted, fontSize: 14))]))
            : ListView.builder(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), physics: const BouncingScrollPhysics(),
                itemCount: logs.length, itemBuilder: (c, i) {
                  final log = logs[i]; final isLast = i == logs.length - 1;
                  final user = provider.getParticipantById(log.userId);
                  return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Column(children: [_buildBullet(log.type), if (!isLast) Expanded(child: Container(width: 2, color: AppConstants.borderLight))]),
                    const SizedBox(width: 16),
                    Expanded(child: Container(margin: const EdgeInsets.only(bottom: 20), padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20), boxShadow: Theme.of(context).brightness == Brightness.dark ? AppConstants.darkSoftShadow : AppConstants.softShadow),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          ParticipantAvatar(name: user?.name ?? 'System', size: 24), const SizedBox(width: 8),
                          Text(user?.name ?? 'System', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const Spacer(),
                          Text(Helpers.timeAgo(log.timestamp), style: TextStyle(fontSize: 11, color: AppConstants.textMuted)),
                        ]),
                        const SizedBox(height: 10),
                        Text(log.message, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        if (isGlobal) ...[const SizedBox(height: 4),
                          Text(_getTripName(provider, log.tripId), style: TextStyle(fontSize: 11, color: AppConstants.primaryPurple, fontWeight: FontWeight.w500))],
                        if (log.type == 'expense_deleted') ...[const SizedBox(height: 12),
                          Align(alignment: Alignment.centerRight, child: TextButton.icon(
                            onPressed: () { provider.undoDeleteExpense(); ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: const Text('Expense restored!'), behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))); },
                            icon: const Icon(Icons.undo_rounded, size: 14), label: const Text('Undo', style: TextStyle(fontWeight: FontWeight.w600)),
                            style: TextButton.styleFrom(foregroundColor: AppConstants.primaryPurple, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              backgroundColor: AppConstants.primaryPurple.withValues(alpha: 0.08), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)))))],
                      ])).animate().fadeIn(delay: (i * 60).ms, duration: 400.ms).slideX(begin: 0.05)),
                  ]));
                })),
        ])),
      );
    });
  }

  String _getTripName(TripProvider provider, String tripId) {
    final trip = provider.getTripById(tripId);
    return trip != null ? '${trip.emoji} ${trip.name}' : '';
  }

  Widget _buildBullet(String type) {
    IconData icon; Color color;
    switch (type) {
      case 'expense_added': icon = Icons.add_shopping_cart_rounded; color = AppConstants.successGreen; break;
      case 'expense_deleted': icon = Icons.delete_outline_rounded; color = AppConstants.errorRed; break;
      case 'participant_added': case 'participant_removed': icon = Icons.person_add_alt_1_rounded; color = AppConstants.infoBlue; break;
      case 'settlement': icon = Icons.handshake_rounded; color = AppConstants.accentOrange; break;
      case 'trip_created': icon = Icons.flight_takeoff_rounded; color = AppConstants.primaryPurple; break;
      case 'premium_upgraded': icon = Icons.star_rounded; color = AppConstants.warningAmber; break;
      case 'message_sent': icon = Icons.chat_bubble_rounded; color = AppConstants.infoBlue; break;
      default: icon = Icons.notifications_none_rounded; color = AppConstants.textSecondary;
    }
    return Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
      child: Center(child: Icon(icon, color: color, size: 16)));
  }
}
