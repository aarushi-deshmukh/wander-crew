import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/itinerary_item.dart';
import '../../../core/services/supabase_service.dart';

class ItineraryNotifier extends FamilyAsyncNotifier<List<ItineraryItem>, String> {
  @override
  Future<List<ItineraryItem>> build(String tripId) async =>
      _fetchItinerary(tripId);

  Future<List<ItineraryItem>> _fetchItinerary(String tripId) async {
    final data = await SupabaseService.client
        .from('itinerary')
        .select('''
          *,
          itinerary_votes(id, itinerary_item_id, user_id, vote_type)
        ''')
        .eq('trip_id', tripId)
        .order('day_number', ascending: true)
        .order('start_time', ascending: true);

    return data.map((e) => ItineraryItem.fromJson(e)).toList();
  }

  Future<void> addActivity({
    required int dayNumber,
    required String activityName,
    String? description,
    String? location,
    String? startTime,
    String? endTime,
    String? bookingLink,
  }) async {
    final userId = SupabaseService.currentUserId!;
    await SupabaseService.client.from('itinerary').insert({
      'trip_id':       arg,
      'day_number':    dayNumber,
      'activity_name': activityName,
      'description':   description,
      'location':      location,
      'start_time':    startTime,
      'end_time':      endTime,
      'booking_link':  bookingLink,
      'created_by':    userId,
    });
    ref.invalidateSelf();
  }

  Future<void> vote({
    required String itemId,
    required String voteType,
  }) async {
    final userId = SupabaseService.currentUserId!;
    final existing = await SupabaseService.client
        .from('itinerary_votes')
        .select()
        .eq('itinerary_item_id', itemId)
        .eq('user_id', userId)
        .maybeSingle();

    if (existing != null) {
      if (existing['vote_type'] == voteType) {
        // Remove vote (toggle)
        await SupabaseService.client
            .from('itinerary_votes')
            .delete()
            .eq('id', existing['id'] as String);
      } else {
        // Change vote type
        await SupabaseService.client
            .from('itinerary_votes')
            .update({'vote_type': voteType})
            .eq('id', existing['id'] as String);
      }
    } else {
      await SupabaseService.client.from('itinerary_votes').insert({
        'itinerary_item_id': itemId,
        'user_id':           userId,
        'vote_type':         voteType,
      });
    }
    ref.invalidateSelf();
  }

  Future<void> deleteActivity(String itemId) async {
    await SupabaseService.client.from('itinerary').delete().eq('id', itemId);
    ref.invalidateSelf();
  }
}

final itineraryProvider =
    AsyncNotifierProviderFamily<ItineraryNotifier, List<ItineraryItem>, String>(
        ItineraryNotifier.new);

// Days grouped
final itineraryByDayProvider = Provider.family<Map<int, List<ItineraryItem>>, List<ItineraryItem>>((ref, items) {
  final map = <int, List<ItineraryItem>>{};
  for (final item in items) {
    map.putIfAbsent(item.dayNumber, () => []).add(item);
  }
  return map;
});
