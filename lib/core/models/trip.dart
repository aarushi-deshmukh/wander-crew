import 'trip_member.dart';

class Trip {
  final String id;
  final String creatorId;
  final String tripName;
  final String destination;
  final String? description;
  final String? coverPhoto;
  final DateTime startDate;
  final DateTime endDate;
  final String privacyType;
  final DateTime createdAt;
  final List<TripMember>? members;

  const Trip({
    required this.id,
    required this.creatorId,
    required this.tripName,
    required this.destination,
    this.description,
    this.coverPhoto,
    required this.startDate,
    required this.endDate,
    this.privacyType = 'private',
    required this.createdAt,
    this.members,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id:          json['id'] as String,
    creatorId:   json['creator_id'] as String,
    tripName:    json['trip_name'] as String,
    destination: json['destination'] as String,
    description: json['description'] as String?,
    coverPhoto:  json['cover_photo'] as String?,
    startDate:   DateTime.parse(json['start_date'] as String),
    endDate:     DateTime.parse(json['end_date'] as String),
    privacyType: (json['privacy_type'] as String?) ?? 'private',
    createdAt:   DateTime.parse(json['created_at'] as String),
    members:     (json['trip_members'] as List<dynamic>?)
        ?.map((m) => TripMember.fromJson(m as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'creator_id':   creatorId,
    'trip_name':    tripName,
    'destination':  destination,
    'description':  description,
    'cover_photo':  coverPhoto,
    'start_date':   startDate.toIso8601String().split('T')[0],
    'end_date':     endDate.toIso8601String().split('T')[0],
    'privacy_type': privacyType,
  };

  Trip copyWith({
    String? tripName,
    String? destination,
    String? description,
    String? coverPhoto,
    DateTime? startDate,
    DateTime? endDate,
    List<TripMember>? members,
  }) => Trip(
    id:          id,
    creatorId:   creatorId,
    tripName:    tripName ?? this.tripName,
    destination: destination ?? this.destination,
    description: description ?? this.description,
    coverPhoto:  coverPhoto ?? this.coverPhoto,
    startDate:   startDate ?? this.startDate,
    endDate:     endDate ?? this.endDate,
    privacyType: privacyType,
    createdAt:   createdAt,
    members:     members ?? this.members,
  );

  bool get isUpcoming => startDate.isAfter(DateTime.now());
  bool get isActive   => DateTime.now().isAfter(startDate) && DateTime.now().isBefore(endDate.add(const Duration(days: 1)));
  bool get isPast     => endDate.isBefore(DateTime.now());

  int get durationDays => endDate.difference(startDate).inDays + 1;
  int get memberCount  => members?.length ?? 0;

  int get daysUntilStart => startDate.difference(DateTime.now()).inDays;
}
