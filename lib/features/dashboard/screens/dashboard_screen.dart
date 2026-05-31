import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/trip.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../../features/trips/providers/trips_provider.dart';
import '../../../shared/widgets/wc_avatar.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_card.dart';

// ── Mock data for shimmer fallback ────────────────────────────────────────────
final _mockTrips = [
  Trip(
    id: 'mock-1',
    creatorId: 'u1',
    tripName: 'Bali Bliss',
    destination: 'Bali, Indonesia',
    coverPhoto:
        'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
    startDate: DateTime.now().add(const Duration(days: 10)),
    endDate: DateTime.now().add(const Duration(days: 18)),
    createdAt: DateTime.now(),
  ),
  Trip(
    id: 'mock-2',
    creatorId: 'u1',
    tripName: 'Tokyo Dreams',
    destination: 'Tokyo, Japan',
    coverPhoto:
        'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800',
    startDate: DateTime.now().subtract(const Duration(days: 30)),
    endDate: DateTime.now().subtract(const Duration(days: 22)),
    createdAt: DateTime.now().subtract(const Duration(days: 40)),
  ),
];

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tripsAsync = ref.watch(tripsProvider);
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/trip/create'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add_rounded, size: 28),
      ).animate().scale(delay: 500.ms, duration: 400.ms, curve: Curves.elasticOut),
      body: SafeArea(
        child: tripsAsync.when(
          loading: () => _buildBody(
            context: context,
            ref: ref,
            trips: _mockTrips,
            userAsync: userAsync,
            isLoading: true,
          ),
          error: (_, __) => _buildBody(
            context: context,
            ref: ref,
            trips: _mockTrips,
            userAsync: userAsync,
            isLoading: false,
          ),
          data: (trips) => _buildBody(
            context: context,
            ref: ref,
            trips: trips.isEmpty ? _mockTrips : trips,
            userAsync: userAsync,
            isLoading: false,
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required WidgetRef ref,
    required List<Trip> trips,
    required AsyncValue userAsync,
    required bool isLoading,
  }) {
    final activeTrip = trips.where((t) => t.isActive).firstOrNull;
    final upcomingTrip = trips.where((t) => t.isUpcoming).firstOrNull;
    final featuredTrip = activeTrip ?? upcomingTrip;

    final user = userAsync.valueOrNull;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Top App Bar ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.pagePadding,
              AppSizes.md,
              AppSizes.pagePadding,
              AppSizes.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WanderCrew',
                        style: AppTypography.displayMd.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Your travel crew',
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => context.push('/notifications'),
                  child: Container(
                    padding: const EdgeInsets.all(10),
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
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0),
        ),

        // ── Active / Upcoming Trip Banner ───────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.pagePadding,
              vertical: AppSizes.sm,
            ),
            child: featuredTrip != null
                ? _ActiveTripBanner(trip: featuredTrip)
                : _NoTripCard(onTap: () => context.push('/trip/create')),
          ).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),
        ),

        // ── Section: Your Trips ─────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.pagePadding,
              AppSizes.lg,
              AppSizes.pagePadding,
              AppSizes.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Your Trips', style: AppTypography.headlineSm),
                GestureDetector(
                  onTap: () => context.push('/trips'),
                  child: Text(
                    'See all',
                    style: AppTypography.labelMd
                        .copyWith(color: AppColors.accent),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
        ),

        SliverToBoxAdapter(
          child: trips.isEmpty
              ? WCEmptyState(
                  emoji: '🗺️',
                  title: 'No trips yet',
                  subtitle: 'Create your first trip and start exploring!',
                  actionLabel: 'Create Trip',
                  onAction: () => context.push('/trip/create'),
                )
              : SizedBox(
                  height: 200,
                  child: PageView.builder(
                    controller: PageController(viewportFraction: 0.85),
                    padEnds: false,
                    physics: const BouncingScrollPhysics(),
                    itemCount: trips.length,
                    itemBuilder: (ctx, i) => Padding(
                      padding: EdgeInsets.only(
                        left: i == 0 ? AppSizes.pagePadding : 8,
                        right: i == trips.length - 1 ? AppSizes.pagePadding : 0,
                      ),
                      child: isLoading
                          ? const WCShimmerLoader(height: 200)
                          : _TripCard(trip: trips[i]),
                    ),
                  ),
                ).animate().fadeIn(delay: 250.ms, duration: 400.ms),
        ),

        // ── Section: Quick Stats ─────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.pagePadding,
              AppSizes.lg,
              AppSizes.pagePadding,
              AppSizes.sm,
            ),
            child: Text('Quick Stats', style: AppTypography.headlineSm),
          ).animate().fadeIn(delay: 300.ms, duration: 400.ms),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.pagePadding,
              vertical: AppSizes.xs,
            ),
            child: userAsync.when(
              loading: () => _buildStatsRow(
                tripsCompleted: 0,
                countriesVisited: 0,
                memoriesShared: 0,
                isLoading: true,
              ),
              error: (_, __) => _buildStatsRow(
                tripsCompleted: trips.where((t) => t.isPast).length,
                countriesVisited: 5,
                memoriesShared: 24,
                isLoading: false,
              ),
              data: (u) => _buildStatsRow(
                tripsCompleted: u?.tripsCompleted ?? trips.where((t) => t.isPast).length,
                countriesVisited: u?.countriesVisited ?? 5,
                memoriesShared: u?.memoriesShared ?? 24,
                isLoading: false,
              ),
            ),
          ).animate().fadeIn(delay: 350.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xxxl)),
      ],
    );
  }

  Widget _buildStatsRow({
    required int tripsCompleted,
    required int countriesVisited,
    required int memoriesShared,
    required bool isLoading,
  }) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            value: isLoading ? '—' : '$tripsCompleted',
            label: 'Trips',
            emoji: '🧳',
            isLoading: isLoading,
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: _StatBox(
            value: isLoading ? '—' : '$countriesVisited',
            label: 'Countries',
            emoji: '🌍',
            isLoading: isLoading,
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Expanded(
          child: _StatBox(
            value: isLoading ? '—' : '$memoriesShared',
            label: 'Memories',
            emoji: '📸',
            isLoading: isLoading,
          ),
        ),
      ],
    );
  }
}

// ── Active Trip Banner ────────────────────────────────────────────────────────
class _ActiveTripBanner extends StatelessWidget {
  final Trip trip;
  const _ActiveTripBanner({required this.trip});

  @override
  Widget build(BuildContext context) {
    final isActive = trip.isActive;
    final memberPhotoUrls =
        (trip.members ?? []).map((m) => m.profile?.profilePhoto).toList();
    final memberInitials =
        (trip.members ?? []).map((m) => m.profile?.initials ?? '?').toList();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusXl),
      child: Stack(
        children: [
          // Background image
          SizedBox(
            height: 200,
            width: double.infinity,
            child: trip.coverPhoto != null
                ? CachedNetworkImage(
                    imageUrl: trip.coverPhoto!,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: AppColors.khaki,
                    ),
                    errorWidget: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                      ),
                    ),
                  )
                : Container(
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                    ),
                  ),
          ),
          // Gradient overlay
          Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x44000000), Color(0xDD000000)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // Content
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isActive ? AppColors.accent : AppColors.info,
                          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                        ),
                        child: Text(
                          isActive ? '🟢 Active' : '📅 Upcoming',
                          style: AppTypography.labelSm.copyWith(
                            color: Colors.white,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.xs),
                  Text(
                    trip.tripName,
                    style: AppTypography.onDarkTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        trip.destination,
                        style: AppTypography.onDarkBody,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.sm),
                  Row(
                    children: [
                      Expanded(
                        child: WCAvatarGroup(
                          imageUrls: memberPhotoUrls,
                          initials: memberInitials,
                          radius: 14,
                          maxShow: 4,
                          totalCount: trip.memberCount,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.push('/trip/${trip.id}'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusMd),
                          ),
                          child: Text(
                            'View Trip',
                            style: AppTypography.labelMd.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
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
    );
  }
}

// ── No Trip Card ──────────────────────────────────────────────────────────────
class _NoTripCard extends StatelessWidget {
  final VoidCallback onTap;
  const _NoTripCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFAE5D3), Color(0xFFF5F1EA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusXl),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('✈️', style: TextStyle(fontSize: 36)),
              const SizedBox(height: 8),
              Text(
                'No active trip — Start planning!',
                style: AppTypography.titleMd
                    .copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap to create your next adventure',
                style: AppTypography.bodyXs
                    .copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Trip Card (Horizontal PageView) ──────────────────────────────────────────
class _TripCard extends StatelessWidget {
  final Trip trip;
  const _TripCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final start =
        '${trip.startDate.day} ${_month(trip.startDate.month)}';
    final end =
        '${trip.endDate.day} ${_month(trip.endDate.month)} ${trip.endDate.year}';
    final statusColor = trip.isActive
        ? AppColors.success
        : trip.isUpcoming
            ? AppColors.info
            : AppColors.textTertiary;
    final statusLabel =
        trip.isActive ? 'Active' : trip.isUpcoming ? 'Upcoming' : 'Past';

    return GestureDetector(
      onTap: () => context.push('/trip/${trip.id}'),
      child: Container(
        margin: const EdgeInsets.only(right: 12, bottom: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          child: Stack(
            children: [
              // Background
              SizedBox.expand(
                child: trip.coverPhoto != null
                    ? CachedNetworkImage(
                        imageUrl: trip.coverPhoto!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: AppColors.khaki,
                        ),
                        errorWidget: (_, __, ___) => Container(
                          decoration: const BoxDecoration(
                            gradient: AppColors.primaryGradient,
                          ),
                        ),
                      )
                    : Container(
                        decoration:
                            const BoxDecoration(gradient: AppColors.primaryGradient),
                      ),
              ),
              // Gradient overlay
              Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                ),
              ),
              // Info
              Positioned(
                left: AppSizes.md,
                right: AppSizes.md,
                bottom: AppSizes.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.9),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                      ),
                      child: Text(
                        statusLabel,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      trip.tripName,
                      style: AppTypography.titleLg.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      trip.destination,
                      style: AppTypography.bodyXs.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            color: Colors.white60, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '$start – $end',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white60,
                          ),
                        ),
                        const Spacer(),
                        const Icon(Icons.people_outline,
                            color: Colors.white60, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '${trip.memberCount}',
                          style: AppTypography.caption.copyWith(
                            color: Colors.white60,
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
    );
  }

  String _month(int m) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[m];
  }
}

// ── Stat Box ─────────────────────────────────────────────────────────────────
class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;
  final bool isLoading;

  const _StatBox({
    required this.value,
    required this.label,
    required this.emoji,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return WCCard(
      padding: const EdgeInsets.symmetric(
          vertical: AppSizes.md, horizontal: AppSizes.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 4),
          isLoading
              ? const WCShimmerLoader(width: 40, height: 24)
              : Text(
                  value,
                  style: AppTypography.headlineMd
                      .copyWith(color: AppColors.primary),
                ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}
