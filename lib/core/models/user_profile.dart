class UserProfile {
  final String id;
  final String username;
  final String fullName;
  final String? profilePhoto;
  final String? bio;
  final int countriesVisited;
  final int tripsCompleted;
  final int memoriesShared;
  final String? fcmToken;
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.username,
    required this.fullName,
    this.profilePhoto,
    this.bio,
    this.countriesVisited = 0,
    this.tripsCompleted = 0,
    this.memoriesShared = 0,
    this.fcmToken,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id:               json['id'] as String,
    username:         json['username'] as String,
    fullName:         json['full_name'] as String,
    profilePhoto:     json['profile_photo'] as String?,
    bio:              json['bio'] as String?,
    countriesVisited: (json['countries_visited'] as int?) ?? 0,
    tripsCompleted:   (json['trips_completed'] as int?) ?? 0,
    memoriesShared:   (json['memories_shared'] as int?) ?? 0,
    fcmToken:         json['fcm_token'] as String?,
    createdAt:        DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id':                id,
    'username':          username,
    'full_name':         fullName,
    'profile_photo':     profilePhoto,
    'bio':               bio,
    'countries_visited': countriesVisited,
    'trips_completed':   tripsCompleted,
    'memories_shared':   memoriesShared,
    'fcm_token':         fcmToken,
    'created_at':        createdAt.toIso8601String(),
  };

  UserProfile copyWith({
    String? username,
    String? fullName,
    String? profilePhoto,
    String? bio,
    int? countriesVisited,
    int? tripsCompleted,
    int? memoriesShared,
    String? fcmToken,
  }) => UserProfile(
    id:               id,
    username:         username ?? this.username,
    fullName:         fullName ?? this.fullName,
    profilePhoto:     profilePhoto ?? this.profilePhoto,
    bio:              bio ?? this.bio,
    countriesVisited: countriesVisited ?? this.countriesVisited,
    tripsCompleted:   tripsCompleted ?? this.tripsCompleted,
    memoriesShared:   memoriesShared ?? this.memoriesShared,
    fcmToken:         fcmToken ?? this.fcmToken,
    createdAt:        createdAt,
  );

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts.isNotEmpty && parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }
}
