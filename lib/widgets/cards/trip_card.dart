import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/helpers.dart';
import '../../data/models/trip.dart';
import '../../widgets/common/participant_avatar.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final String currentUserId;
  final VoidCallback onTap;

  const TripCard({
    super.key,
    required this.trip,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final balance = trip.balanceFor(currentUserId);
    final isOwed = balance > 0;
    final settlementPercent = trip.settlementPercentage;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        boxShadow: isDark ? AppConstants.darkSoftShadow : AppConstants.softShadow,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover Image
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppConstants.radiusXL),
                ),
                child: Stack(
                  children: [
                    SizedBox(
                      height: 160,
                      width: double.infinity,
                      child: CachedNetworkImage(
                        imageUrl: trip.coverImage,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppConstants.surfaceGrey,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          decoration: const BoxDecoration(
                            gradient: AppConstants.purplePinkGradient,
                          ),
                          child: Center(
                            child: Text(
                              trip.emoji,
                              style: const TextStyle(fontSize: 48),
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
                      height: 60,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.4),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                    // Date badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          Helpers.formatDateRange(trip.startDate, trip.endDate),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    // Trip name on image
                    Positioned(
                      bottom: 10,
                      left: 16,
                      child: Text(
                        '${trip.name} ${trip.emoji}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          shadows: [
                            Shadow(blurRadius: 8, color: Colors.black54),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Details section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Avatars and total
                    Row(
                      children: [
                        AvatarStack(
                          names: trip.participants.map((p) => p.name).toList(),
                          avatarSize: 30,
                          overlap: 8,
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Total Spent',
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              Helpers.formatCurrency(trip.totalSpent),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Balance and settlement
                    Row(
                      children: [
                        // You owe / You get
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isOwed
                                ? AppConstants.successGreen.withValues(alpha: 0.1)
                                : AppConstants.errorRed.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isOwed ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                size: 14,
                                color: isOwed ? AppConstants.successGreen : AppConstants.errorRed,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isOwed
                                    ? 'You get ${Helpers.formatCurrency(balance.abs())}'
                                    : 'You owe ${Helpers.formatCurrency(balance.abs())}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isOwed ? AppConstants.successGreen : AppConstants.errorRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),

                        // Settlement percentage
                        Row(
                          children: [
                            SizedBox(
                              width: 32,
                              height: 32,
                              child: Stack(
                                children: [
                                  CircularProgressIndicator(
                                    value: settlementPercent / 100,
                                    strokeWidth: 3,
                                    backgroundColor: AppConstants.surfaceGrey,
                                    valueColor: AlwaysStoppedAnimation(
                                      settlementPercent == 100
                                          ? AppConstants.successGreen
                                          : AppConstants.primaryPurple,
                                    ),
                                  ),
                                  Center(
                                    child: Text(
                                      '${settlementPercent.toInt()}%',
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w700,
                                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Settled',
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
