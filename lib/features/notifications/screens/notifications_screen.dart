import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/wc_avatar.dart';
import '../../../shared/widgets/wc_empty_state.dart';
import '../../../shared/widgets/wc_shimmer_loader.dart';
import '../providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: AppSizes.iconSm, color: AppColors.textPrimary),
                onPressed: () => context.pop(),
              )
            : null,
        title: Text(
          'Activity',
          style: AppTypography.headlineMd.copyWith(color: AppColors.textPrimary),
        ),
        actions: [
          notificationsAsync.maybeWhen(
            data: (list) {
              final hasUnread = list.any((n) => !n.isRead);
              if (!hasUnread) return const SizedBox.shrink();
              return TextButton(
                onPressed: () {
                  ref.read(notificationsProvider.notifier).markAllAsRead();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All notifications marked as read! 🧹')),
                  );
                },
                child: Text(
                  'Mark all read',
                  style: AppTypography.labelMd.copyWith(color: AppColors.accent),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const _NotificationsShimmer(),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Failed to load notifications: $err', style: AppTypography.bodyMd),
              const SizedBox(height: AppSizes.md),
              ElevatedButton(
                onPressed: () => ref.refresh(notificationsProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (notifications) {
          if (notifications.isEmpty) {
            return const WCEmptyState(
              emoji: '🔔',
              title: 'All caught up!',
              subtitle: 'No new activity or notifications at the moment.',
            );
          }

          // Group notifications by date
          final today = <AppNotification>[];
          final yesterday = <AppNotification>[];
          final earlier = <AppNotification>[];

          final now = DateTime.now();
          final todayStart = DateTime(now.year, now.month, now.day);
          final yesterdayStart = todayStart.subtract(const Duration(days: 1));

          for (final n in notifications) {
            if (n.createdAt.isAfter(todayStart)) {
              today.add(n);
            } else if (n.createdAt.isAfter(yesterdayStart)) {
              yesterday.add(n);
            } else {
              earlier.add(n);
            }
          }

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref.refresh(notificationsProvider.future),
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
              children: [
                if (today.isNotEmpty) ...[
                  _buildSectionHeader('Today'),
                  ...today.map((n) => _NotificationTile(notification: n)),
                ],
                if (yesterday.isNotEmpty) ...[
                  _buildSectionHeader('Yesterday'),
                  ...yesterday.map((n) => _NotificationTile(notification: n)),
                ],
                if (earlier.isNotEmpty) ...[
                  _buildSectionHeader('Earlier'),
                  ...earlier.map((n) => _NotificationTile(notification: n)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.pagePadding, AppSizes.md, AppSizes.pagePadding, AppSizes.sm),
      child: Text(
        title,
        style: AppTypography.labelLg.copyWith(
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  final AppNotification notification;
  const _NotificationTile({required this.notification});

  String _formatTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('MMM d').format(time);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final emoji = AppNotification.iconForType(notification.type);
    final timeStr = _formatTimeAgo(notification.createdAt);

    return InkWell(
      onTap: () {
        if (!notification.isRead) {
          ref.read(notificationsProvider.notifier).markAsRead(notification.id);
        }
        
        // Handle routing based on type
        if (notification.tripId != null) {
          if (notification.type == 'expense') {
            context.push('/trip/${notification.tripId}/expenses');
          } else if (notification.type == 'reaction' || notification.type == 'comment') {
            context.push('/trip/${notification.tripId}/feed');
          } else {
            context.push('/trip/${notification.tripId}');
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.pagePadding,
          vertical: AppSizes.md,
        ),
        color: notification.isRead ? Colors.transparent : AppColors.accentLight.withValues(alpha: 0.15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar stack with type emoji icon indicator overlay
            Stack(
              clipBehavior: Clip.none,
              children: [
                WCAvatar(
                  initials: notification.actor?.initials ?? '?',
                  imageUrl: notification.actor?.profilePhoto,
                  radius: 22,
                ),
                Positioned(
                  bottom: -2,
                  right: -2,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        emoji,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSizes.md),
            
            // Notification Body
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: AppTypography.bodyMd.copyWith(color: AppColors.textPrimary),
                      children: [
                        TextSpan(
                          text: notification.title,
                          style: AppTypography.labelLg.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const TextSpan(text: ' \u2014 '),
                        TextSpan(text: notification.body),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    timeStr,
                    style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
            
            // Unread dot
            if (!notification.isRead) ...[
              const SizedBox(width: AppSizes.sm),
              Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 250.ms);
  }
}

class _NotificationsShimmer extends StatelessWidget {
  const _NotificationsShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
      itemCount: 6,
      itemBuilder: (_, index) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.pagePadding,
          vertical: AppSizes.md,
        ),
        child: Row(
          children: [
            const WCShimmerLoader(height: 44, width: 44, radius: 22),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WCShimmerLoader(height: 16, width: index.isEven ? 180 : 240),
                  const SizedBox(height: 6),
                  const WCShimmerLoader(height: 12, width: 60),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
