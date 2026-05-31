import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/itinerary_item.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_empty_state.dart';
import '../../../shared/widgets/wc_shimmer_loader.dart';
import '../providers/itinerary_provider.dart';

class ItineraryScreen extends ConsumerStatefulWidget {
  final String tripId;
  const ItineraryScreen({super.key, required this.tripId});

  @override
  ConsumerState<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends ConsumerState<ItineraryScreen> {
  int _selectedDay = 1;

  @override
  Widget build(BuildContext context) {
    final itineraryAsync = ref.watch(itineraryProvider(widget.tripId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Itinerary',
          style: AppTypography.headlineMd.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.accent, size: 28),
            onPressed: () => context.push('/trip/${widget.tripId}/itinerary/add'),
          ),
        ],
      ),
      body: itineraryAsync.when(
        loading: () => const _ItineraryShimmer(),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (items) {
          // Group items by day
          final groupedItems = ref.watch(itineraryByDayProvider(items));
          final maxDay = groupedItems.keys.isEmpty ? 1 : groupedItems.keys.reduce((a, b) => a > b ? a : b);
          
          // Ensure we have at least 5 days showing to pick, or maxDay
          final totalDays = maxDay < 5 ? 5 : maxDay;

          final currentDayActivities = groupedItems[_selectedDay] ?? [];

          return Column(
            children: [
              // ── Day Selection Tabs (Top) ───────────────────
              Container(
                color: AppColors.surface,
                height: 60,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding, vertical: 8),
                  scrollDirection: Axis.horizontal,
                  itemCount: totalDays,
                  separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                  itemBuilder: (context, index) {
                    final dayNum = index + 1;
                    final isSelected = _selectedDay == dayNum;
                    
                    return ChoiceChip(
                      label: Text('Day $dayNum'),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surfaceVariant,
                      labelStyle: AppTypography.labelMd.copyWith(
                        color: isSelected ? Colors.white : AppColors.textPrimary,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedDay = dayNum);
                        }
                      },
                    );
                  },
                ),
              ),

              // ── Day Activities List ────────────────────────
              Expanded(
                child: currentDayActivities.isEmpty
                    ? WCEmptyState(
                        emoji: '🗺️',
                        title: 'No plans for Day $_selectedDay',
                        subtitle: 'Tap the "+" button to add sights, eats, or activities to this day.',
                        actionLabel: 'Add Activity',
                        onActionPressed: () => context.push('/trip/${widget.tripId}/itinerary/add'),
                      )
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () => ref.refresh(itineraryProvider(widget.tripId).future),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(AppSizes.pagePadding),
                          itemCount: currentDayActivities.length,
                          separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
                          itemBuilder: (context, index) {
                            final activity = currentDayActivities[index];
                            return _ActivityCard(
                              activity: activity,
                              tripId: widget.tripId,
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActivityCard extends ConsumerWidget {
  final ItineraryItem activity;
  final String tripId;
  const _ActivityCard({required this.activity, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If an activity has > 2 net upvotes, give it a subtle gold border/highlight
    final isHighlyVoted = activity.netVotes >= 2;
    
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(
          color: isHighlyVoted ? AppColors.accent : AppColors.border,
          width: isHighlyVoted ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: isHighlyVoted 
                ? AppColors.accent.withValues(alpha: 0.08) 
                : AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Time Column (Left) ─────────────────────────────
          Container(
            padding: const EdgeInsets.all(AppSizes.md),
            decoration: BoxDecoration(
              color: isHighlyVoted 
                  ? AppColors.accentLight.withValues(alpha: 0.3) 
                  : AppColors.surfaceVariant,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSizes.radiusMd - 1),
                bottomLeft: Radius.circular(AppSizes.radiusMd - 1),
              ),
            ),
            width: 80,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textSecondary),
                const SizedBox(height: 4),
                Text(
                  activity.startTime ?? 'TBD',
                  style: AppTypography.labelSm.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                if (activity.endTime != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    activity.endTime!,
                    style: AppTypography.caption.copyWith(fontSize: 10),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),

          // ── Activity Info (Center) ─────────────────────────
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          activity.activityName,
                          style: AppTypography.titleMd.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (activity.bookingLink != null && activity.bookingLink!.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.confirmation_num_outlined, size: 18, color: AppColors.accent),
                          onPressed: () async {
                            final uri = Uri.parse(activity.bookingLink!);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                            }
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                  if (activity.location != null && activity.location!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            activity.location!,
                            style: AppTypography.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (activity.description != null && activity.description!.isNotEmpty) ...[
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      activity.description!,
                      style: AppTypography.bodySm,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Voting Controls (Right) ────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(0, AppSizes.md, AppSizes.md, AppSizes.md),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    ref.read(itineraryProvider(tripId).notifier).vote(
                          itemId: activity.id,
                          voteType: 'upvote',
                        );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: activity.userVote == 'upvote' 
                          ? Colors.green.withValues(alpha: 0.15) 
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.thumb_up_alt_rounded, 
                      size: 16, 
                      color: activity.userVote == 'upvote' ? Colors.green : AppColors.textTertiary,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: activity.netVotes > 0 
                        ? AppColors.accent.withValues(alpha: 0.15)
                        : Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${activity.netVotes}',
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.bold,
                      color: activity.netVotes > 0 ? AppColors.accent : AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                GestureDetector(
                  onTap: () {
                    ref.read(itineraryProvider(tripId).notifier).vote(
                          itemId: activity.id,
                          voteType: 'downvote',
                        );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: activity.userVote == 'downvote' 
                          ? Colors.red.withValues(alpha: 0.15) 
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.thumb_down_alt_rounded, 
                      size: 16, 
                      color: activity.userVote == 'downvote' ? Colors.red : AppColors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _ItineraryShimmer extends StatelessWidget {
  const _ItineraryShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const WCShimmerLoader(height: 60),
        const SizedBox(height: AppSizes.md),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(height: AppSizes.md),
            itemBuilder: (_, __) => const WCShimmerLoader(height: 100, radius: AppSizes.radiusMd),
          ),
        ),
      ],
    );
  }
}
