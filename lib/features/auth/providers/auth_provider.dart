import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/services/supabase_service.dart';

// ── Auth State ────────────────────────────────────────────────
final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseService.auth.onAuthStateChange;
});

final currentUserProvider = FutureProvider<UserProfile?>((ref) async {
  final userId = SupabaseService.currentUserId;
  if (userId == null) return null;
  try {
    final data = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return data != null ? UserProfile.fromJson(data) : null;
  } catch (_) {
    return null;
  }
});

// ── Auth Notifier ─────────────────────────────────────────────
class AuthNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    return _fetchCurrentUser();
  }

  Future<UserProfile?> _fetchCurrentUser() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return null;
    try {
      final data = await SupabaseService.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return data != null ? UserProfile.fromJson(data) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      await SupabaseService.auth.signInWithPassword(
        email: email,
        password: password,
      );
      state = AsyncData(await _fetchCurrentUser());
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String username,
    required String fullName,
  }) async {
    state = const AsyncLoading();
    try {
      await SupabaseService.auth.signUp(
        email: email,
        password: password,
        data: {'username': username, 'full_name': fullName},
      );
      state = AsyncData(await _fetchCurrentUser());
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> signInWithOtp({required String phone}) async {
    await SupabaseService.auth.signInWithOtp(phone: phone);
  }

  Future<void> verifyOtp({
    required String phone,
    required String token,
  }) async {
    state = const AsyncLoading();
    try {
      await SupabaseService.auth.verifyOTP(
        phone: phone,
        token: token,
        type: OtpType.sms,
      );
      state = AsyncData(await _fetchCurrentUser());
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> signOut() async {
    await SupabaseService.auth.signOut();
    state = const AsyncData(null);
  }

  Future<void> updateProfile({
    String? username,
    String? fullName,
    String? bio,
    String? profilePhoto,
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;

    final updates = <String, dynamic>{};
    if (username != null)    updates['username']      = username;
    if (fullName != null)    updates['full_name']     = fullName;
    if (bio != null)         updates['bio']           = bio;
    if (profilePhoto != null) updates['profile_photo'] = profilePhoto;

    await SupabaseService.client.from('profiles').update(updates).eq('id', userId);
    ref.invalidateSelf();
  }
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, UserProfile?>(AuthNotifier.new);
