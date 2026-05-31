import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/trip.dart';
import '../../../features/trips/providers/trips_provider.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_card.dart';

class TripsListScreen extends ConsumerStatefulWidget {
  const TripsListScreen({super.key});

  @override
  ConsumerState<TripsListScreen> createState() => _TripsListScreenState();
}

class _TripsListScreenState extends ConsumerState<TripsListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tripsAsync = ref.watch(tripsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('My Trips', style: AppTypography.headlineMd),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: AppColors.textPrimary),
            onPressed: () {},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: TabBar(
              controller: _tabController,
              indicatorSize: TabBarIndicatorSize.tab,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              labelStyle: AppTypography.labelLg.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              unselectedLabelStyle: AppTypography.labelLg.copyWith(
                color: AppColors.textSecondary,
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              dividerColor: Colors.transparent,
              tabs: const [
                Tab(text: 'Active'),
                Tab(text: 'Upcoming'),
                Tab(text: 'Past'),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/trip/create'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text('New Trip',
            style: AppTypography.buttonMd.copyWith(color: Colors.white)),
      ).animate().scale(delay: 300.ms, duration: 400.ms, curve: Curves.elasticOut),
      body: tripsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('😕', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              Text('Failed to load trips', style: AppTypography.bodyMd),
              const SizedBox(height: 12),
              WCButton(
                label: 'Retry',
                onPressed: () => ref.invalidate(tripsProvider),
                fullWidth: false,
                variant: WCButtonVariant.outline,
              ),
            ],
          ),
        ),
        data: (trips) {
          final active = trips.where((t) => t.isActive).toList();
          final upcoming = trips.where((t) => t.isUpcoming).toList();
          final past = trips.where((t) => t.isPast).toList();

          // Use mock data if empty
          if (trips.isEmpty) {
            final mockTrips = _buildMockTrips();
            final mockActive = mockTrips.where((t) => t.isActive).toList();
            final mockUpcoming = mockTrips.where((t) => t.isUpcoming).toList();
            final mockPast = mockTrips.where((t) => t.isPast).toList();
            return _buildTabView(mockActive, mockUpcoming, mockPast);
          }

          return _buildTabView(active, upcoming, past);
        },
      ),
    );
  }

  List<Trip> _buildMockTrips() {
    return [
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
  }

  Widget _buildTabView(
    List<Trip> active,
    List<Trip> upcoming,
    List<Trip> past,
  ) {
    return TabBarView(
      controller: _tabController,
      children: [
        _TripTabList(
          trips: active,
          emptyEmoji: '🏄',
          emptyTitle: 'No active trips',
          emptySubtitle: 'Start a trip to see it here!',
          onDelete: _deleteTrip,
        ),
        _TripTabList(
          trips: upcoming,
          emptyEmoji: '📅',
          emptyTitle: 'No upcoming trips',
          emptySubtitle: 'Plan your next adventure.',
          onDelete: _deleteTrip,
        ),
        _TripTabList(
          trips: past,
          emptyEmoji: '🗂️',
          emptyTitle: 'No past trips',
          emptySubtitle: 'Your completed trips will appear here.',
          onDelete: _deleteTrip,
        ),
      ],
    );
  }

  Future<void> _deleteTrip(Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Delete Trip', style: AppTypography.headlineSm),
        content: Text(
          'Are you sure you want to delete "${trip.tripName}"? This cannot be undone.',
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
            child: Text('Delete',
                style: AppTypography.labelLg.copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.invalidate(tripsProvider);
    }
  }
}

// ── Tab List ──────────────────────────────────────────────────────────────────
class _TripTabList extends StatelessWidget {
  final List<Trip> trips;
  final String emptyEmoji;
  final String emptyTitle;
  final String emptySubtitle;
  final Future<void> Function(Trip) onDelete;

  const _TripTabList({
    required this.trips,
    required this.emptyEmoji,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (trips.isEmpty) {
      return WCEmptyState(
        emoji: emptyEmoji,
        title: emptyTitle,
        subtitle: emptySubtitle,
        actionLabel: 'Create Trip',
        onAction: () => context.push('/trip/create'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      physics: const BouncingScrollPhysics(),
      itemCount: trips.length,
      itemBuilder: (ctx, i) {
        final trip = trips[i];
        return Dismissible(
          key: ValueKey(trip.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => onDelete(trip).then((_) => false),
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: AppSizes.lg),
            margin: const EdgeInsets.only(bottom: AppSizes.md),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            ),
            child: const Icon(Icons.delete_outline_rounded,
                color: Colors.white, size: 28),
          ),
          child: _TripListCard(trip: trip)
              .animate()
              .fadeIn(delay: Duration(milliseconds: 60 * i), duration: 400.ms)
              .slideX(begin: 0.1, end: 0),
        );
      },
    );
  }
}

// ── Trip List Card (large format) ─────────────────────────────────────────────
class _TripListCard extends StatelessWidget {
  final Trip trip;
  const _TripListCard({required this.trip});

  @override
  Widget build(BuildContext context) {
    final statusColor = trip.isActive
        ? AppColors.success
        : trip.isUpcoming
            ? AppColors.info
            : AppColors.textTertiary;
    final statusLabel =
        trip.isActive ? '🟢 Active' : trip.isUpcoming ? '📅 Upcoming' : '✅ Past';

    return GestureDetector(
      onTap: () => context.push('/trip/${trip.id}'),
      child: Container(
        height: 160,
        margin: const EdgeInsets.only(bottom: AppSizes.md),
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
              // Background image
              SizedBox.expand(
                child: trip.coverPhoto != null
                    ? CachedNetworkImage(
                        imageUrl: trip.coverPhoto!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.khaki),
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
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x22000000), Color(0xDD000000)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              // Content
              Positioned(
                left: AppSizes.md,
                right: AppSizes.md,
                bottom: AppSizes.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.85),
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
                        const Spacer(),
                        const Icon(Icons.chevron_right_rounded,
                            color: Colors.white70, size: 20),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      trip.tripName,
                      style: AppTypography.onDarkTitle.copyWith(fontSize: 18),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: Colors.white70, size: 13),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            trip.destination,
                            style: AppTypography.onDarkBody.copyWith(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.calendar_today_outlined,
                            color: Colors.white60, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '${trip.durationDays}d',
                          style: AppTypography.caption
                              .copyWith(color: Colors.white60),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.people_outline,
                            color: Colors.white60, size: 12),
                        const SizedBox(width: 4),
                        Text(
                          '${trip.memberCount}',
                          style: AppTypography.caption
                              .copyWith(color: Colors.white60),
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
