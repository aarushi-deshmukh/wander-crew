import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/trip.dart';
import '../../../core/models/trip_member.dart';
import '../../../shared/widgets/wc_avatar.dart';
import '../../../shared/widgets/wc_card.dart';
import '../providers/trips_provider.dart';

class TripDetailScreen extends ConsumerWidget {
  final String tripId;
  const TripDetailScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripAsync = ref.watch(tripDetailProvider(tripId));

    return tripAsync.when(
      loading: () => const _TripDetailShimmer(),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error loading trip: $e')),
      ),
      data: (trip) {
        if (trip == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Trip')),
            body: const Center(child: Text('Trip not found')),
          );
        }
        return _TripDetailContent(trip: trip, tripId: tripId);
      },
    );
  }
}

class _TripDetailContent extends StatelessWidget {
  final Trip trip;
  final String tripId;
  const _TripDetailContent({required this.trip, required this.tripId});

  static final _dateFormatter = DateFormat('MMM d');
  static final _yearFormatter = DateFormat('MMM d, yyyy');

  String get _dateRange {
    final start = _dateFormatter.format(trip.startDate);
    final end = _yearFormatter.format(trip.endDate);
    return '$start – $end';
  }

  @override
  Widget build(BuildContext context) {
    final members = trip.members ?? [];
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Hero SliverAppBar ──────────────────────────────
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.primary,
            leading: GestureDetector(
              onTap: () => context.pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () => context.push('/trip/$tripId/crew'),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.people_rounded, color: Colors.white, size: 20),
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: Container(
                  margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.more_vert_rounded, color: Colors.white, size: 20),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Hero image
                  trip.coverPhoto != null
                      ? CachedNetworkImage(
                          imageUrl: trip.coverPhoto!,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                          ),
                          errorWidget: (_, __, ___) => _buildHeroPlaceholder(),
                        )
                      : _buildHeroPlaceholder(),

                  // Gradient overlay
                  const DecoratedBox(
                    decoration: BoxDecoration(gradient: AppColors.heroGradient),
                  ),

                  // Trip info overlay
                  Positioned(
                    left: AppSizes.pagePadding,
                    right: AppSizes.pagePadding,
                    bottom: AppSizes.lg,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status badge
                        _buildStatusBadge(),
                        const SizedBox(height: AppSizes.sm),
                        Text(
                          trip.tripName,
                          style: AppTypography.displayMd.copyWith(color: Colors.white),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Row(
                          children: [
                            const Icon(Icons.location_on_rounded, color: Colors.white70, size: 16),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                trip.destination,
                                style: AppTypography.onDarkBody,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, color: Colors.white70, size: 14),
                            const SizedBox(width: 4),
                            Text(_dateRange, style: AppTypography.onDarkCaption),
                            const SizedBox(width: AppSizes.md),
                            const Icon(Icons.timelapse_rounded, color: Colors.white70, size: 14),
                            const SizedBox(width: 4),
                            Text('${trip.durationDays} days', style: AppTypography.onDarkCaption),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        // Crew row
                        Row(
                          children: [
                            if (members.isNotEmpty)
                              WCAvatarGroup(
                                imageUrls: members.map((m) => m.profile?.profilePhoto).toList(),
                                initials: members.map((m) => m.profile?.initials ?? '?').toList(),
                                radius: 16,
                                maxShow: 4,
                                totalCount: members.length,
                              ),
                            const SizedBox(width: AppSizes.sm),
                            if (members.isNotEmpty)
                              Text(
                                '${members.length} crew member${members.length != 1 ? 's' : ''}',
                                style: AppTypography.onDarkCaption,
                              ),
                            const Spacer(),
                            // Invite button
                            GestureDetector(
                              onTap: () => context.push('/trip/$tripId/crew'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.md,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.person_add_rounded, color: Colors.white, size: 14),
                                    const SizedBox(width: 4),
                                    Text('Invite +', style: AppTypography.labelSm.copyWith(color: Colors.white)),
                                  ],
                                ),
                              ),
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

          // ── White Content Card ────────────────────────────
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radiusXl)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSizes.lg),

                    // ── Quick Actions Grid ─────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Quick Actions', style: AppTypography.titleLg),
                          const SizedBox(height: AppSizes.md),
                          _buildQuickActionsGrid(context),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),

                    const SizedBox(height: AppSizes.sectionSpacing),

                    // ── Recent Memories ────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Recent Memories', style: AppTypography.titleLg),
                          GestureDetector(
                            onTap: () => context.push('/trip/$tripId/feed'),
                            child: Text(
                              'View all →',
                              style: AppTypography.labelMd.copyWith(color: AppColors.accent),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 150.ms),
                    const SizedBox(height: AppSizes.md),
                    _buildRecentMemories(context),

                    const SizedBox(height: AppSizes.sectionSpacing),

                    // ── Daily Stories ──────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Daily Stories', style: AppTypography.titleLg),
                          GestureDetector(
                            onTap: () => context.push('/trip/$tripId/stories'),
                            child: Text(
                              'View all →',
                              style: AppTypography.labelMd.copyWith(color: AppColors.accent),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                    const SizedBox(height: AppSizes.md),
                    _buildStoriesRow(context, members),
                    const SizedBox(height: AppSizes.xxxl),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroPlaceholder() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: const Center(
        child: Text('🌍', style: TextStyle(fontSize: 80)),
      ),
    );
  }

  Widget _buildStatusBadge() {
    String label;
    Color bg;
    if (trip.isActive) {
      label = '🟢 Active';
      bg = AppColors.success;
    } else if (trip.isUpcoming) {
      label = '🔵 Upcoming';
      bg = AppColors.info;
    } else {
      label = '⚪ Past';
      bg = AppColors.textTertiary;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: 4),
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.2),
        border: Border.all(color: bg.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Text(label, style: AppTypography.labelSm.copyWith(color: Colors.white)),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    final actions = [
      _QuickAction('📸', 'Memories', () => context.push('/trip/$tripId/feed'), AppColors.accent),
      _QuickAction('🗺️', 'Itinerary', () => context.push('/trip/$tripId/itinerary'), AppColors.info),
      _QuickAction('💰', 'Expenses', () => context.push('/trip/$tripId/expenses'), AppColors.success),
      _QuickAction('📁', 'Vault', () => context.push('/trip/$tripId/vault'), AppColors.warning),
      _QuickAction('📝', 'Notes', () => context.push('/trip/$tripId/notes'), AppColors.catActivities),
      _QuickAction('🗺', 'Map', () => context.push('/trip/$tripId/map'), AppColors.catTravel),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSizes.sm,
        crossAxisSpacing: AppSizes.sm,
        childAspectRatio: 1.0,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return GestureDetector(
          onTap: action.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: action.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  ),
                  child: Center(
                    child: Text(action.emoji, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  action.label,
                  style: AppTypography.labelMd.copyWith(color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ).animate(delay: (index * 60).ms).fadeIn(duration: 300.ms).scale(begin: const Offset(0.85, 0.85)),
        );
      },
    );
  }

  Widget _buildRecentMemories(BuildContext context) {
    // Mock recent posts
    final mockPosts = [
      _MockPost(
        author: 'Aarav',
        initials: 'AS',
        caption: 'Sunrise hike to the top! 🌅 Best decision ever.',
        time: '2h ago',
        imageEmoji: '🏔️',
        color: const Color(0xFF6B8CAE),
      ),
      _MockPost(
        author: 'Priya',
        initials: 'PK',
        caption: 'Street food tour — trying everything! 🍜🍢',
        time: '5h ago',
        imageEmoji: '🌮',
        color: const Color(0xFFE07B39),
      ),
    ];

    return SizedBox(
      height: 220,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
        scrollDirection: Axis.horizontal,
        itemCount: mockPosts.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSizes.md),
        itemBuilder: (context, index) {
          final post = mockPosts[index];
          return GestureDetector(
            onTap: () => context.push('/trip/$tripId/feed'),
            child: Container(
              width: 240,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image area
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: post.color.withValues(alpha: 0.15),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSizes.radiusMd)),
                      ),
                      child: Center(
                        child: Text(post.imageEmoji, style: const TextStyle(fontSize: 56)),
                      ),
                    ),
                  ),
                  // Info row
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.sm),
                    child: Row(
                      children: [
                        WCAvatar(initials: post.initials, radius: 14),
                        const SizedBox(width: AppSizes.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(post.author, style: AppTypography.labelMd.copyWith(fontWeight: FontWeight.w600)),
                              Text(
                                post.caption,
                                style: AppTypography.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Text(post.time, style: AppTypography.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate(delay: (index * 80).ms).fadeIn(duration: 300.ms).slideX(begin: 0.2),
          );
        },
      ),
    );
  }

  Widget _buildStoriesRow(BuildContext context, List<TripMember> members) {
    final storyAuthors = members.isEmpty
        ? [
            _StoryItem('You', null, 'YU', 1),
            _StoryItem('Aarav', null, 'AS', 2),
            _StoryItem('Priya', null, 'PK', 3),
          ]
        : members
            .take(6)
            .map((m) => _StoryItem(
                  m.profile?.fullName ?? 'Member',
                  m.profile?.profilePhoto,
                  m.profile?.initials ?? '?',
                  1,
                ))
            .toList();

    return SizedBox(
      height: 96,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
        scrollDirection: Axis.horizontal,
        itemCount: storyAuthors.length + 1, // +1 for "Add Story"
        separatorBuilder: (_, __) => const SizedBox(width: AppSizes.md),
        itemBuilder: (context, index) {
          if (index == 0) {
            return GestureDetector(
              onTap: () => context.push('/trip/$tripId/stories/create'),
              child: Column(
                children: [
                  Container(
                    width: AppSizes.storyRingSize,
                    height: AppSizes.storyRingSize,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border, width: 2),
                    ),
                    child: const Icon(Icons.add_rounded, color: AppColors.accent, size: 28),
                  ),
                  const SizedBox(height: 6),
                  Text('Add Story', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w500)),
                ],
              ),
            );
          }
          final story = storyAuthors[index - 1];
          return GestureDetector(
            onTap: () => context.push('/trip/$tripId/stories'),
            child: Column(
              children: [
                Container(
                  width: AppSizes.storyRingSize + 4,
                  height: AppSizes.storyRingSize + 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: AppColors.storyGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: WCAvatar(
                      imageUrl: story.photoUrl,
                      initials: story.initials,
                      radius: (AppSizes.storyRingSize + 4) / 2 - 3,
                      showBorder: true,
                      borderColor: AppColors.surface,
                      borderWidth: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  story.name.split(' ').first,
                  style: AppTypography.caption.copyWith(fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ).animate(delay: (index * 60).ms).fadeIn(duration: 300.ms),
          );
        },
      ),
    );
  }
}

class _QuickAction {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  final Color color;
  const _QuickAction(this.emoji, this.label, this.onTap, this.color);
}

class _MockPost {
  final String author;
  final String initials;
  final String caption;
  final String time;
  final String imageEmoji;
  final Color color;
  const _MockPost({
    required this.author,
    required this.initials,
    required this.caption,
    required this.time,
    required this.imageEmoji,
    required this.color,
  });
}

class _StoryItem {
  final String name;
  final String? photoUrl;
  final String initials;
  final int dayNumber;
  const _StoryItem(this.name, this.photoUrl, this.initials, this.dayNumber);
}

// ── Shimmer ─────────────────────────────────────────────────────
class _TripDetailShimmer extends StatelessWidget {
  const _TripDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          WCShimmerLoader(height: 320),
          const SizedBox(height: AppSizes.md),
          Padding(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Column(
              children: [
                WCShimmerLoader(height: 28, width: 200),
                const SizedBox(height: AppSizes.sm),
                const WCShimmerLoader(height: 16),
                const SizedBox(height: AppSizes.lg),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: AppSizes.sm,
                    crossAxisSpacing: AppSizes.sm,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: 6,
                  itemBuilder: (_, __) => WCShimmerLoader(height: double.infinity, radius: AppSizes.radiusMd),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
