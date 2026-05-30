import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../providers/trip_provider.dart';
import '../../data/models/trip.dart';
import '../../data/models/participant.dart';
import '../../widgets/common/participant_avatar.dart';

class TripDetailsScreen extends StatefulWidget {
  final String tripId;
  const TripDetailsScreen({super.key, required this.tripId});
  @override
  State<TripDetailsScreen> createState() => _TripDetailsScreenState();
}

class _TripDetailsScreenState extends State<TripDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
          return const Scaffold(
              body: Center(child: Text('Trip not found')));
        }
        final balance = trip.balanceFor(provider.currentUserId);
        final isOwed = balance > 0;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppConstants.primaryPurple,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back_rounded,
                        size: 20, color: Colors.white),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.analytics_rounded,
                          size: 20, color: Colors.white),
                    ),
                    onPressed: () => Navigator.pushNamed(
                        context, '/analytics',
                        arguments: widget.tripId),
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: trip.coverImage,
                        fit: BoxFit.cover,
                        errorWidget: (c, u, e) => Container(
                          decoration: const BoxDecoration(
                              gradient: AppConstants.purplePinkGradient),
                          child: Center(
                              child: Text(trip.emoji,
                                  style: const TextStyle(fontSize: 64))),
                        ),
                      ),
                      Container(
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
                      Positioned(
                        bottom: 60,
                        left: 20,
                        right: 20,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${trip.name} ${trip.emoji}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text(
                              Helpers.formatDateRange(
                                  trip.startDate, trip.endDate),
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Summary cards
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      _summaryCard('Total Spent',
                          Helpers.formatCurrency(trip.totalSpent),
                          AppConstants.primaryPurple),
                      const SizedBox(width: 12),
                      _summaryCard(
                          isOwed ? 'You Get' : 'You Owe',
                          Helpers.formatCurrency(balance.abs()),
                          isOwed
                              ? AppConstants.successGreen
                              : AppConstants.errorRed),
                      const SizedBox(width: 12),
                      _summaryCard(
                          'Settled',
                          '${trip.settlementPercentage.toInt()}%',
                          AppConstants.accentOrange),
                    ],
                  ).animate().fadeIn(duration: 400.ms),
                ),
              ),

              // Tab bar
              SliverToBoxAdapter(
                child: TabBar(
                  controller: _tabController,
                  labelColor: AppConstants.primaryPurple,
                  unselectedLabelColor: AppConstants.textMuted,
                  indicatorColor: AppConstants.primaryPurple,
                  labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                  tabs: const [
                    Tab(text: 'Expenses'),
                    Tab(text: 'People'),
                    Tab(text: 'Settle'),
                    Tab(text: 'Plan'),
                  ],
                ),
              ),

              // Tab content
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildExpensesTab(context, provider, trip),
                    _buildPeopleTab(context, provider, trip),
                    _buildSettleTab(context, provider, trip),
                    _buildPlanTab(context, trip),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: Container(
            decoration: BoxDecoration(
              gradient: AppConstants.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: AppConstants.purpleShadow,
            ),
            child: FloatingActionButton(
              onPressed: () => Navigator.pushNamed(context, '/add-expense',
                  arguments: widget.tripId),
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(Icons.add_rounded,
                  color: Colors.white, size: 28),
            ),
          ),
        );
      },
    );
  }

  Widget _summaryCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: color)),
            ),
          ],
        ),
      ),
    );
  }

  // ── Expenses Tab ──
  Widget _buildExpensesTab(
      BuildContext context, TripProvider provider, Trip trip) {
    final expenses = trip.expenses.where((e) => !e.isDeleted).toList();
    if (expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('💰', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No expenses yet',
                style: TextStyle(
                    color: AppConstants.textMuted, fontSize: 14)),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(
                  context, '/add-expense',
                  arguments: widget.tripId),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Expense'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: expenses.length,
      itemBuilder: (ctx, index) {
        final e = expenses[index];
        final payer =
            provider.getParticipantInTrip(widget.tripId, e.paidById);
        final catColor =
            AppConstants.categoryColors[e.category] ?? Colors.grey;
        final catIcon =
            AppConstants.categoryIcons[e.category] ?? Icons.receipt;
        return Dismissible(
          key: Key(e.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppConstants.errorRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
            ),
            child:
                const Icon(Icons.delete_rounded, color: AppConstants.errorRed),
          ),
          confirmDismiss: (_) async {
            return await showDialog(
              context: context,
              builder: (c) => AlertDialog(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                title: const Text('Delete Expense?'),
                content: Text('Delete "${e.description}"?'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Delete',
                          style: TextStyle(color: AppConstants.errorRed))),
                ],
              ),
            );
          },
          onDismissed: (_) {
            provider.deleteExpense(widget.tripId, e.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('"${e.description}" deleted'),
                action: SnackBarAction(
                    label: 'Undo',
                    onPressed: () => provider.undoDeleteExpense()),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: Theme.of(context).brightness == Brightness.dark ? AppConstants.darkSoftShadow : AppConstants.softShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(catIcon, color: catColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.description,
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14, color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 2),
                      Text('Paid by ${payer?.name ?? "Unknown"}',
                          style: TextStyle(
                              fontSize: 11, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(Helpers.formatCurrency(e.amount),
                        style: TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15, color: Theme.of(context).colorScheme.onSurface)),
                    Text(e.splitType,
                        style: TextStyle(
                            fontSize: 10, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(
              delay: (index * 60).ms, duration: 350.ms),
        );
      },
    );
  }

  // ── People Tab ──
  Widget _buildPeopleTab(
      BuildContext context, TripProvider provider, Trip trip) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Text('${trip.participants.length} Participants',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              const Spacer(),
              TextButton.icon(
                onPressed: () =>
                    _showAddParticipantDialog(context, provider),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('Add',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: trip.participants.length,
            itemBuilder: (ctx, index) {
              final p = trip.participants[index];
              final paid = trip.totalPaidBy(p.id);
              final owed = trip.totalOwedBy(p.id);
              final bal = trip.balanceFor(p.id);
              final isMe = p.id == provider.currentUserId;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: Theme.of(context).brightness == Brightness.dark ? AppConstants.darkSoftShadow : AppConstants.softShadow,
                  border: isMe
                      ? Border.all(
                          color: AppConstants.primaryPurple
                              .withValues(alpha: 0.3),
                          width: 1.5)
                      : null,
                ),
                child: Row(
                  children: [
                    ParticipantAvatar(name: p.name, size: 40),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(p.name,
                                  style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14, color: Theme.of(context).colorScheme.onSurface)),
                              if (isMe)
                                Container(
                                  margin: const EdgeInsets.only(left: 6),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppConstants.primaryPurple
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('You',
                                      style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color:
                                              AppConstants.primaryPurple)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Paid: ${Helpers.formatCurrency(paid)}  •  Share: ${Helpers.formatCurrency(owed)}',
                            style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          bal >= 0
                              ? '+${Helpers.formatCurrency(bal)}'
                              : Helpers.formatCurrency(bal),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: bal >= 0
                                ? AppConstants.successGreen
                                : AppConstants.errorRed,
                          ),
                        ),
                        Text(bal >= 0 ? 'gets back' : 'owes',
                            style: TextStyle(
                                fontSize: 10,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                      ],
                    ),
                    if (!isMe)
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert_rounded,
                            size: 18, color: AppConstants.textMuted),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        onSelected: (val) {
                          if (val == 'edit') {
                            _showEditParticipantDialog(
                                context, provider, p);
                          }
                          if (val == 'remove') {
                            _confirmRemoveParticipant(
                                context, provider, p);
                          }
                        },
                        itemBuilder: (c) => [
                          const PopupMenuItem(
                              value: 'edit', child: Text('Edit')),
                          const PopupMenuItem(
                            value: 'remove',
                            child: Text('Remove',
                                style: TextStyle(
                                    color: AppConstants.errorRed)),
                          ),
                        ],
                      ),
                  ],
                ),
              ).animate().fadeIn(
                  delay: (index * 60).ms, duration: 350.ms);
            },
          ),
        ),
      ],
    );
  }

  void _showAddParticipantDialog(
      BuildContext context, TripProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Add Participant',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Participant name',
            prefixIcon: const Icon(Icons.person_rounded,
                color: AppConstants.primaryPurple),
            filled: true,
            fillColor: AppConstants.surfaceGrey,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                provider.addParticipant(
                  widget.tripId,
                  Participant(
                      id: const Uuid().v4(),
                      name: controller.text.trim()),
                );
                Navigator.pop(c);
              }
            },
            child: const Text('Add',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  void _showEditParticipantDialog(
      BuildContext context, TripProvider provider, Participant p) {
    final controller = TextEditingController(text: p.name);
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Participant'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppConstants.surfaceGrey,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                provider.updateParticipant(
                    widget.tripId,
                    p.copyWith(name: controller.text.trim()));
                Navigator.pop(c);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmRemoveParticipant(
      BuildContext context, TripProvider provider, Participant p) {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Participant?'),
        content: Text('Remove ${p.name} from this trip?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              provider.removeParticipant(widget.tripId, p.id);
              Navigator.pop(c);
            },
            child: const Text('Remove',
                style: TextStyle(color: AppConstants.errorRed)),
          ),
        ],
      ),
    );
  }

  // ── Settle Tab ──
  Widget _buildSettleTab(
      BuildContext context, TripProvider provider, Trip trip) {
    final pending = provider.getPendingSettlements(widget.tripId);
    final settled = provider.getSettledSettlements(widget.tripId);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pending.isEmpty && settled.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    const Text('✅', style: TextStyle(fontSize: 48)),
                    const SizedBox(height: 12),
                    Text(
                      trip.expenses.isEmpty
                          ? 'No expenses to settle'
                          : 'All settled!',
                      style: TextStyle(color: AppConstants.textMuted),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            if (pending.isNotEmpty) ...[
              Row(
                children: [
                  const Text('Pending',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (c) => AlertDialog(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          title: const Text('Settle All?'),
                          content: const Text(
                              'Mark all pending settlements as settled?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(c),
                                child: const Text('Cancel')),
                            TextButton(
                              onPressed: () {
                                provider.settleAllTransactions(
                                    widget.tripId);
                                Navigator.pop(c);
                              },
                              child: const Text('Settle All'),
                            ),
                          ],
                        ),
                      );
                    },
                    child: const Text('Settle All',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              ...pending.map((s) {
                final from = provider.getParticipantInTrip(
                    widget.tripId, s.fromId);
                final to = provider.getParticipantInTrip(
                    widget.tripId, s.toId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: Theme.of(context).brightness == Brightness.dark ? AppConstants.darkSoftShadow : AppConstants.softShadow,
                  ),
                  child: Row(
                    children: [
                      ParticipantAvatar(
                          name: from?.name ?? '?', size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${from?.name ?? "?"} → ${to?.name ?? "?"}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13, color: Theme.of(context).colorScheme.onSurface)),
                            const SizedBox(height: 2),
                            Text(Helpers.formatCurrency(s.amount),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16,
                                    color: AppConstants.errorRed)),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (c) => AlertDialog(
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(20)),
                              title:
                                  const Text('Confirm Settlement'),
                              content: Text(
                                  '${from?.name} pays ${Helpers.formatCurrency(s.amount)} to ${to?.name}?'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(c),
                                    child: const Text('Cancel')),
                                TextButton(
                                  onPressed: () {
                                    provider.settleTransaction(
                                        widget.tripId, s.id);
                                    Navigator.pop(c);
                                  },
                                  child: const Text('Confirm',
                                      style: TextStyle(
                                          fontWeight:
                                              FontWeight.w600)),
                                ),
                              ],
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryPurple,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                        ),
                        child: const Text('Settle',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                );
              }),
            ],
            if (settled.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Settled ✅',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppConstants.successGreen)),
              const SizedBox(height: 8),
              ...settled.map((s) {
                final from = provider.getParticipantInTrip(
                    widget.tripId, s.fromId);
                final to = provider.getParticipantInTrip(
                    widget.tripId, s.toId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppConstants.successGreen
                        .withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppConstants.successGreen, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${from?.name ?? "?"} → ${to?.name ?? "?"}  •  ${Helpers.formatCurrency(s.amount)}',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurface),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }

  // ── Plan Tab ──
  Widget _buildPlanTab(BuildContext context, Trip trip) {
    final theme = Theme.of(context);
    if (trip.planItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('📋', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No itinerary yet',
                style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.5), fontSize: 14)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.pushNamed(
                  context, '/plan',
                  arguments: widget.tripId),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Plan Activities'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${trip.planItems.length} Activities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurface)),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, '/plan', arguments: widget.tripId),
              icon: const Icon(Icons.edit_rounded, size: 16),
              label: const Text('Edit Plan', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...trip.planItems.asMap().entries.map((entry) {
          final i = entry.key;
          final act = entry.value;
          final isLast = i == trip.planItems.length - 1;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(children: [
                  Container(width: 32, height: 32, decoration: BoxDecoration(color: AppConstants.primaryPurple.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: Center(child: Text(act.icon, style: const TextStyle(fontSize: 16)))),
                  if (!isLast) Expanded(child: Container(width: 2, color: theme.colorScheme.outline.withValues(alpha: 0.2))),
                ]),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: theme.brightness == Brightness.dark ? AppConstants.darkSoftShadow : AppConstants.softShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(act.time, style: const TextStyle(color: AppConstants.primaryPurple, fontWeight: FontWeight.w700, fontSize: 13)),
                          if (act.location.isNotEmpty) Row(children: [
                            Icon(Icons.location_on_outlined, size: 12, color: theme.colorScheme.onSurface.withValues(alpha: 0.5)), const SizedBox(width: 2),
                            Text(act.location, style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.5), fontSize: 11)),
                          ]),
                        ]),
                        const SizedBox(height: 6),
                        Text(act.title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: theme.colorScheme.onSurface)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
