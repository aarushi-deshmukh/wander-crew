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

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final tripsAsync = ref.watch(tripsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: userAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (_, __) => _buildProfile(context, ref, null, []),
        data: (user) => tripsAsync.when(
          loading: () => _buildProfile(context, ref, user, []),
          error: (_, __) => _buildProfile(context, ref, user, []),
          data: (trips) => _buildProfile(context, ref, user, trips),
        ),
      ),
    );
  }

  Widget _buildProfile(
    BuildContext context,
    WidgetRef ref,
    dynamic user,
    List<Trip> trips,
  ) {
    // Mock user fallback
    final displayName = user?.fullName ?? 'Aarushi Deshmukh';
    final username = user?.username ?? '@aarushi.wanders';
    final bio = user?.bio ?? 'Adventure seeker 🌍 | Collecting passport stamps ✈️';
    final photoUrl = user?.profilePhoto;
    final initials = user?.initials ?? 'AD';
    final tripsCount = user?.tripsCompleted ?? trips.where((t) => t.isPast).length;
    final countries = user?.countriesVisited ?? 12;
    final memories = user?.memoriesShared ?? 48;

    final recentTrips = trips.isEmpty
        ? _mockRecentTrips()
        : (trips.length > 3 ? trips.sublist(0, 3) : trips);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Sliver App Bar ───────────────────────────────────────
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: AppColors.primary,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: Colors.white),
              onPressed: () => context.push('/settings'),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Stack(
              children: [
                // Gradient background
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF7D5A44), Color(0xFF5A3D21)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                // Decorative circles
                Positioned(
                  top: -40,
                  right: -40,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 40,
                  left: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
                // Profile content
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Column(
                    children: [
                      WCAvatar(
                        imageUrl: photoUrl,
                        initials: initials,
                        radius: 52,
                        showBorder: true,
                        borderColor: Colors.white,
                        borderWidth: 3,
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Text(
                        displayName,
                        style: AppTypography.onDarkTitle.copyWith(fontSize: 22),
                      ),
                      Text(
                        '@$username',
                        style: AppTypography.onDarkCaption,
                      ),
                      const SizedBox(height: AppSizes.md),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ── Bio ──────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding, AppSizes.md, AppSizes.pagePadding, 0),
            child: Column(
              children: [
                Text(
                  bio,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd
                      .copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.md),
                // Edit Profile & Settings buttons
                Row(
                  children: [
                    Expanded(
                      child: WCButton(
                        label: 'Edit Profile',
                        onPressed: () => context.push('/profile/edit'),
                        variant: WCButtonVariant.outline,
                        icon: Icons.edit_outlined,
                        height: 44,
                      ),
                    ),
                    const SizedBox(width: AppSizes.sm),
                    WCButton(
                      label: 'Settings',
                      onPressed: () => context.push('/settings'),
                      variant: WCButtonVariant.ghost,
                      icon: Icons.settings_outlined,
                      fullWidth: false,
                      height: 44,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(delay: 100.ms, duration: 400.ms),
        ),

        // ── Stats Row ────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Row(
              children: [
                Expanded(
                  child: _ProfileStatBox(
                    value: '$tripsCount',
                    label: 'Trips',
                    emoji: '🧳',
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: _ProfileStatBox(
                    value: '$countries',
                    label: 'Countries',
                    emoji: '🌍',
                  ),
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: _ProfileStatBox(
                    value: '$memories',
                    label: 'Memories',
                    emoji: '📸',
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 150.ms, duration: 400.ms).slideY(begin: 0.1, end: 0),
        ),

        // ── Trip History ─────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding, 0, AppSizes.pagePadding, AppSizes.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Trip History', style: AppTypography.headlineSm),
                GestureDetector(
                  onTap: () => context.push('/trips'),
                  child: Text(
                    'View all',
                    style: AppTypography.labelMd
                        .copyWith(color: AppColors.accent),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
        ),

        SliverList(
          delegate: SliverChildBuilderDelegate(
            (ctx, i) {
              final trip = recentTrips[i];
              return Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSizes.pagePadding, 0, AppSizes.pagePadding, AppSizes.sm),
                child: _RecentTripRow(trip: trip)
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 230 + 60 * i), duration: 400.ms)
                    .slideX(begin: 0.1, end: 0),
              );
            },
            childCount: recentTrips.length,
          ),
        ),

        // ── Sign Out ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: WCButton(
              label: 'Sign Out',
              onPressed: () => _confirmSignOut(context, ref),
              variant: WCButtonVariant.danger,
              icon: Icons.logout_rounded,
            ),
          ).animate().fadeIn(delay: 400.ms, duration: 400.ms),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: AppSizes.lg)),
      ],
    );
  }

  List<Trip> _mockRecentTrips() {
    return [
      Trip(
        id: 'mock-1',
        creatorId: 'u1',
        tripName: 'Tokyo Dreams',
        destination: 'Tokyo, Japan',
        coverPhoto:
            'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=800',
        startDate: DateTime.now().subtract(const Duration(days: 30)),
        endDate: DateTime.now().subtract(const Duration(days: 22)),
        createdAt: DateTime.now().subtract(const Duration(days: 40)),
      ),
      Trip(
        id: 'mock-2',
        creatorId: 'u1',
        tripName: 'Santorini Escape',
        destination: 'Santorini, Greece',
        coverPhoto:
            'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?w=800',
        startDate: DateTime.now().subtract(const Duration(days: 90)),
        endDate: DateTime.now().subtract(const Duration(days: 82)),
        createdAt: DateTime.now().subtract(const Duration(days: 100)),
      ),
      Trip(
        id: 'mock-3',
        creatorId: 'u1',
        tripName: 'Bali Bliss',
        destination: 'Bali, Indonesia',
        coverPhoto:
            'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800',
        startDate: DateTime.now().add(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 18)),
        createdAt: DateTime.now(),
      ),
    ];
  }

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Sign Out', style: AppTypography.headlineSm),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppTypography.labelLg
                    .copyWith(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Sign Out',
                style:
                    AppTypography.labelLg.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
    }
  }
}

// ── Profile Stat Box ──────────────────────────────────────────────────────────
class _ProfileStatBox extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;

  const _ProfileStatBox({
    required this.value,
    required this.label,
    required this.emoji,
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
          Text(
            value,
            style: AppTypography.headlineMd.copyWith(color: AppColors.primary),
          ),
          Text(label, style: AppTypography.caption),
        ],
      ),
    );
  }
}

// ── Recent Trip Row ───────────────────────────────────────────────────────────
class _RecentTripRow extends StatelessWidget {
  final Trip trip;
  const _RecentTripRow({required this.trip});

  @override
  Widget build(BuildContext context) {
    final statusColor = trip.isActive
        ? AppColors.success
        : trip.isUpcoming
            ? AppColors.info
            : AppColors.textTertiary;
    final statusLabel =
        trip.isActive ? 'Active' : trip.isUpcoming ? 'Upcoming' : 'Past';

    return WCCard(
      onTap: () => context.push('/trip/${trip.id}'),
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppSizes.radiusLg),
              bottomLeft: Radius.circular(AppSizes.radiusLg),
            ),
            child: SizedBox(
              width: 80,
              height: 72,
              child: trip.coverPhoto != null
                  ? CachedNetworkImage(
                      imageUrl: trip.coverPhoto!,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: AppColors.khaki),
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
          ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md, vertical: AppSizes.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    trip.tripName,
                    style: AppTypography.titleMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    trip.destination,
                    style: AppTypography.bodyXs,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.15),
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                        ),
                        child: Text(
                          statusLabel,
                          style: AppTypography.caption.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${trip.durationDays} days',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: AppSizes.sm),
            child: Icon(Icons.chevron_right_rounded,
                color: AppColors.textTertiary, size: 20),
          ),
        ],
      ),
    );
  }
}
