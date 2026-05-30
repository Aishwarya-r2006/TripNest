import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/common/participant_avatar.dart';
import '../../widgets/cards/glass_card.dart';

class SettlementsScreen extends StatefulWidget {
  final String tripId;
  const SettlementsScreen({super.key, required this.tripId});
  @override
  State<SettlementsScreen> createState() => _SettlementsScreenState();
}

class _SettlementsScreenState extends State<SettlementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(
      builder: (context, provider, _) {
        final trip = provider.getTripById(widget.tripId);
        if (trip == null) {
          return const Scaffold(body: Center(child: Text('Trip not found')));
        }
        final pending = provider.getPendingSettlements(widget.tripId);
        final settled = provider.getSettledSettlements(widget.tripId);
        final pendingAmount = trip.totalPendingSettlement;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            elevation: 0,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppConstants.surfaceGrey,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_rounded, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text('Settlements',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
            centerTitle: true,
          ),
          body: Column(
            children: [
              // Summary Card
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: GlassCard(
                  gradient: AppConstants.primaryGradient,
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Pending Settlement',
                                style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500)),
                            const SizedBox(height: 4),
                            Text(Helpers.formatCurrency(pendingAmount),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${trip.settlementPercentage.toInt()}% settled',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Center(
                            child:
                                Text('🤝', style: TextStyle(fontSize: 28))),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 400.ms),
              ),

              // Tabs
              TabBar(
                controller: _tabController,
                labelColor: AppConstants.primaryPurple,
                unselectedLabelColor: AppConstants.textMuted,
                indicatorColor: AppConstants.primaryPurple,
                labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14),
                tabs: [
                  Tab(text: 'Pending (${pending.length})'),
                  Tab(text: 'Settled (${settled.length})'),
                ],
              ),

              // Tab content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPendingTab(context, provider, pending),
                    _buildSettledTab(context, provider, settled),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPendingTab(
      BuildContext context, TripProvider provider, List pending) {
    if (pending.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('✅', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No pending settlements!',
                style: TextStyle(color: AppConstants.textMuted)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: pending.length + 1,
      itemBuilder: (c, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppConstants.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: AppConstants.purpleShadow,
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _settleAll(context, provider),
                  icon: const Icon(Icons.check_circle_rounded,
                      color: Colors.white, size: 18),
                  label: const Text('Settle All',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),
          );
        }
        final s = pending[i - 1];
        final from =
            provider.getParticipantInTrip(widget.tripId, s.fromId);
        final to =
            provider.getParticipantInTrip(widget.tripId, s.toId);
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppConstants.cardWhite,
            borderRadius: BorderRadius.circular(18),
            boxShadow: AppConstants.softShadow,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  ParticipantAvatar(name: from?.name ?? '?', size: 36),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded,
                      size: 16, color: AppConstants.textMuted),
                  const SizedBox(width: 8),
                  ParticipantAvatar(name: to?.name ?? '?', size: 36),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${from?.name} pays ${to?.name}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(Helpers.formatCurrency(s.amount),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                                color: AppConstants.errorRed)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 40,
                child: ElevatedButton(
                  onPressed: () => _settleOne(
                      context, provider, s.id, from?.name, to?.name, s.amount),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.successGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Mark as Settled',
                      style: TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: (i * 60).ms, duration: 350.ms);
      },
    );
  }

  Widget _buildSettledTab(
      BuildContext context, TripProvider provider, List settled) {
    if (settled.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📋', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No settlement history yet',
                style: TextStyle(color: AppConstants.textMuted)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: settled.length,
      itemBuilder: (c, i) {
        final s = settled[i];
        final from =
            provider.getParticipantInTrip(widget.tripId, s.fromId);
        final to =
            provider.getParticipantInTrip(widget.tripId, s.toId);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppConstants.successGreen.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppConstants.successGreen, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${from?.name} → ${to?.name}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    Text(Helpers.formatCurrency(s.amount),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppConstants.successGreen)),
                    if (s.settledAt != null)
                      Text('Settled ${Helpers.timeAgo(s.settledAt!)}',
                          style: TextStyle(
                              fontSize: 10, color: AppConstants.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: (i * 60).ms, duration: 350.ms);
      },
    );
  }

  void _settleOne(BuildContext context, TripProvider provider, String id,
      String? from, String? to, double amount) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirm Settlement',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content:
            Text('$from pays ${Helpers.formatCurrency(amount)} to $to?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              provider.settleTransaction(widget.tripId, id);
              Navigator.pop(c);
            },
            child: const Text('Confirm',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppConstants.successGreen)),
          ),
        ],
      ),
    );
  }

  void _settleAll(BuildContext context, TripProvider provider) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Settle All?',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Mark all pending settlements as completed?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              provider.settleAllTransactions(widget.tripId);
              Navigator.pop(c);
            },
            child: const Text('Settle All',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppConstants.successGreen)),
          ),
        ],
      ),
    );
  }
}
