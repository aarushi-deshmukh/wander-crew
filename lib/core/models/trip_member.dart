import 'user_profile.dart';

class TripMember {
  final String id;
  final String tripId;
  final String userId;
  final String role; // 'owner', 'admin', 'member'
  final DateTime joinedAt;
  final UserProfile? profile;

  const TripMember({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.profile,
  });

  factory TripMember.fromJson(Map<String, dynamic> json) => TripMember(
    id:       json['id'] as String,
    tripId:   json['trip_id'] as String,
    userId:   json['user_id'] as String,
    role:     (json['role'] as String?) ?? 'member',
    joinedAt: DateTime.parse((json['joined_at'] as String?) ?? DateTime.now().toIso8601String()),
    profile:  json['profiles'] != null
        ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
        : null,
  );

  bool get isOwner => role == 'owner';
  bool get isAdmin => role == 'admin' || role == 'owner';
}
