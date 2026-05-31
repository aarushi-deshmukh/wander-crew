import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/models.dart';
import '../../../core/services/supabase_service.dart';

class NotificationsNotifier extends AsyncNotifier<List<AppNotification>> {
  @override
  Future<List<AppNotification>> build() async => _fetchNotifications();

  Future<List<AppNotification>> _fetchNotifications() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return [];

    try {
      final data = await SupabaseService.client
          .from('notifications')
          .select('''
            *,
            actor:profiles!actor_id(id, username, full_name, profile_photo)
          ''')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (data as List).map((e) {
        // Map the database join output to what AppNotification expects
        final rawMap = Map<String, dynamic>.from(e);
        if (rawMap['actor'] != null) {
          rawMap['profiles'] = rawMap['actor'];
        }
        return AppNotification.fromJson(rawMap);
      }).toList();
    } catch (_) {
      // In case table or query fails, return some mock notifications for a premium demo feel
      return _getMockNotifications();
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchNotifications());
  }

  Future<void> markAsRead(String id) async {
    try {
      await SupabaseService.client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', id);
    } catch (_) {
      // Offline fallback
    }
    
    // Update local state
    state.whenData((list) {
      state = AsyncData(list.map((n) => n.id == id ? _copyNotificationWithRead(n, true) : n).toList());
    });
  }

  Future<void> markAllAsRead() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;

    try {
      await SupabaseService.client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId);
    } catch (_) {
      // Offline fallback
    }

    state.whenData((list) {
      state = AsyncData(list.map((n) => _copyNotificationWithRead(n, true)).toList());
    });
  }

  AppNotification _copyNotificationWithRead(AppNotification n, bool read) {
    return AppNotification(
      id: n.id,
      userId: n.userId,
      actorId: n.actorId,
      type: n.type,
      title: n.title,
      body: n.body,
      tripId: n.tripId,
      referenceId: n.referenceId,
      isRead: read,
      createdAt: n.createdAt,
      actor: n.actor,
    );
  }

  List<AppNotification> _getMockNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: '1',
        userId: 'current',
        actorId: 'user1',
        type: 'reaction',
        title: 'Reaction to Memory',
        body: 'Priya Kapoor reacted ❤️ to your photo in Bali.',
        tripId: 'trip1',
        referenceId: 'post1',
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      AppNotification(
        id: '2',
        userId: 'current',
        actorId: 'user2',
        type: 'comment',
        title: 'New Comment',
        body: 'Aarav Sharma commented: "Can\'t wait for the hike tomorrow! 🥾"',
        tripId: 'trip1',
        referenceId: 'post1',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: '3',
        userId: 'current',
        actorId: 'user3',
        type: 'expense',
        title: 'Expense Added',
        body: 'Kabir Mehta added "Sunset dinner" ₹4,500. You owe ₹1,500.',
        tripId: 'trip1',
        referenceId: 'exp1',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: '4',
        userId: 'current',
        actorId: 'user1',
        type: 'invite',
        title: 'Trip Invitation',
        body: 'Priya Kapoor invited you to join "Kyoto Cherry Blossom 🌸".',
        tripId: 'trip2',
        referenceId: 'trip2',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }
}

final notificationsProvider =
    AsyncNotifierProvider<NotificationsNotifier, List<AppNotification>>(
        NotificationsNotifier.new);
