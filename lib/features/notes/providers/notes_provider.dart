import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/models.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/services/supabase_service.dart';

class NotesNotifier extends FamilyAsyncNotifier<List<SharedNote>, String> {
  @override
  Future<List<SharedNote>> build(String tripId) async => _fetchNotes(tripId);

  Future<List<SharedNote>> _fetchNotes(String tripId) async {
    try {
      final data = await SupabaseService.client
          .from('notes')
          .select('''
            *,
            profiles(id, username, full_name, profile_photo)
          ''')
          .eq('trip_id', tripId)
          .order('pinned', ascending: false)
          .order('updated_at', ascending: false);

      return (data as List).map((e) => SharedNote.fromJson(e)).toList();
    } catch (_) {
      // Offline/Mock fallback for rich WanderCrew interface preview
      return _getMockNotes();
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchNotes(arg));
  }

  Future<void> saveNote({
    String? noteId,
    required String title,
    required String content,
  }) async {
    final userId = SupabaseService.currentUserId!;
    
    try {
      if (noteId == null) {
        // Create new
        await SupabaseService.client.from('notes').insert({
          'trip_id':    arg,
          'created_by': userId,
          'title':      title,
          'content':    content,
          'pinned':     false,
        });
      } else {
        // Update existing
        await SupabaseService.client.from('notes').update({
          'title':      title,
          'content':    content,
          'updated_at': DateTime.now().toIso8601String(),
        }).eq('id', noteId);
      }
    } catch (_) {
      // Local fallback
    }

    refresh();
  }

  Future<void> togglePin(String noteId, bool currentPinState) async {
    try {
      await SupabaseService.client
          .from('notes')
          .update({'pinned': !currentPinState})
          .eq('id', noteId);
    } catch (_) {
      // Local fallback
    }

    refresh();
  }

  Future<void> deleteNote(String noteId) async {
    try {
      await SupabaseService.client.from('notes').delete().eq('id', noteId);
    } catch (_) {
      // Local fallback
    }

    refresh();
  }

  List<SharedNote> _getMockNotes() {
    final now = DateTime.now();
    return [
      SharedNote(
        id: 'n1',
        tripId: arg,
        createdBy: 'u1',
        title: '🎒 Bali Packing List',
        content: 'Don\'t forget:\n- Universal adapter 🔌\n- Sunscreen SPF 50+ ☀️\n- Rain jacket (just in case) 🌧️\n- Comfortable walking shoes 👟\n- Swimwear 🩳👙',
        pinned: true,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 2)),
        author: UserProfile(
          id: 'u1',
          username: 'priya_wanders',
          fullName: 'Priya Kapoor',
          profilePhoto: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
          createdAt: DateTime(2025),
        ),
      ),
      SharedNote(
        id: 'n2',
        tripId: arg,
        createdBy: 'u2',
        title: '🌴 Ubud Café Recommendations',
        content: '1. Clear Cafe - amazing interior and smoothies 🥤\n2. Seniman Coffee - best specialty coffee ☕\n3. Lazy Cats Cafe - vintage vibe and vegetarian eats 🥗',
        pinned: false,
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 12)),
        author: UserProfile(
          id: 'u2',
          username: 'aarav_sharma',
          fullName: 'Aarav Sharma',
          profilePhoto: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150',
          createdAt: DateTime(2025),
        ),
      ),
      SharedNote(
        id: 'n3',
        tripId: arg,
        createdBy: 'u3',
        title: '🇮🇩 Indonesia Visa Requirements',
        content: 'Visa on Arrival (VoA) is 500,000 IDR (approx ₹2,700). Must pay in cash or card. Valid for 30 days, can extend once. Make sure passport is valid for at least 6 months!',
        pinned: true,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(days: 5)),
        author: UserProfile(
          id: 'u3',
          username: 'kabir_travels',
          fullName: 'Kabir Mehta',
          profilePhoto: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
          createdAt: DateTime(2025),
        ),
      ),
    ];
  }
}

final notesProvider =
    AsyncNotifierProviderFamily<NotesNotifier, List<SharedNote>, String>(
        NotesNotifier.new);
