import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/trip.dart';
import '../../../core/models/trip_member.dart';
import '../../../core/services/supabase_service.dart';

// ── Trips List Provider ───────────────────────────────────────
class TripsNotifier extends AsyncNotifier<List<Trip>> {
  @override
  Future<List<Trip>> build() async => _fetchTrips();

  Future<List<Trip>> _fetchTrips() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return [];

    final data = await SupabaseService.client
        .from('trips')
        .select('''
          *,
          trip_members!inner(
            id, trip_id, user_id, role, joined_at,
            profiles(id, username, full_name, profile_photo)
          )
        ''')
        .eq('trip_members.user_id', userId)
        .order('created_at', ascending: false);

    return data.map((e) => Trip.fromJson(e)).toList();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetchTrips);
  }

  Future<Trip> createTrip({
    required String tripName,
    required String destination,
    String? description,
    String? coverPhoto,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final userId = SupabaseService.currentUserId!;
    final data = await SupabaseService.client
        .from('trips')
        .insert({
          'creator_id':   userId,
          'trip_name':    tripName,
          'destination':  destination,
          'description':  description,
          'cover_photo':  coverPhoto,
          'start_date':   startDate.toIso8601String().split('T')[0],
          'end_date':     endDate.toIso8601String().split('T')[0],
          'privacy_type': 'private',
        })
        .select()
        .single();

    final trip = Trip.fromJson(data);
    ref.invalidateSelf();
    return trip;
  }
}

final tripsProvider =
    AsyncNotifierProvider<TripsNotifier, List<Trip>>(TripsNotifier.new);

// ── Single Trip Detail ────────────────────────────────────────
final tripDetailProvider =
    FutureProvider.family<Trip?, String>((ref, tripId) async {
  final data = await SupabaseService.client
      .from('trips')
      .select('''
        *,
        trip_members(
          id, trip_id, user_id, role, joined_at,
          profiles(id, username, full_name, profile_photo)
        )
      ''')
      .eq('id', tripId)
      .maybeSingle();

  return data != null ? Trip.fromJson(data) : null;
});

// ── Active Trip ID ────────────────────────────────────────────
final activeTripIdProvider = StateProvider<String?>((ref) => null);

// ── Members ───────────────────────────────────────────────────
final tripMembersProvider =
    FutureProvider.family<List<TripMember>, String>((ref, tripId) async {
  final data = await SupabaseService.client
      .from('trip_members')
      .select('''
        id, trip_id, user_id, role, joined_at,
        profiles(id, username, full_name, profile_photo, bio)
      ''')
      .eq('trip_id', tripId);

  return data.map((m) => TripMember.fromJson(m)).toList();
});
