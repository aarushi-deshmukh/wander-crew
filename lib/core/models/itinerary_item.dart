import 'user_profile.dart';

class ItineraryItem {
  final String id;
  final String tripId;
  final int dayNumber;
  final String activityName;
  final String? description;
  final String? location;
  final String? startTime;
  final String? endTime;
  final String? bookingLink;
  final String createdBy;
  final DateTime createdAt;
  final int upvotes;
  final int downvotes;
  final String? userVote; // 'upvote', 'downvote', or null

  const ItineraryItem({
    required this.id,
    required this.tripId,
    required this.dayNumber,
    required this.activityName,
    this.description,
    this.location,
    this.startTime,
    this.endTime,
    this.bookingLink,
    required this.createdBy,
    required this.createdAt,
    this.upvotes = 0,
    this.downvotes = 0,
    this.userVote,
  });

  factory ItineraryItem.fromJson(Map<String, dynamic> json) {
    final votes = (json['itinerary_votes'] as List<dynamic>?) ?? [];
    final upvotes   = votes.where((v) => v['vote_type'] == 'upvote').length;
    final downvotes = votes.where((v) => v['vote_type'] == 'downvote').length;

    return ItineraryItem(
      id:           json['id'] as String,
      tripId:       json['trip_id'] as String,
      dayNumber:    json['day_number'] as int,
      activityName: json['activity_name'] as String,
      description:  json['description'] as String?,
      location:     json['location'] as String?,
      startTime:    json['start_time'] as String?,
      endTime:      json['end_time'] as String?,
      bookingLink:  json['booking_link'] as String?,
      createdBy:    json['created_by'] as String,
      createdAt:    DateTime.parse(json['created_at'] as String),
      upvotes:      upvotes,
      downvotes:    downvotes,
    );
  }

  Map<String, dynamic> toJson() => {
    'trip_id':       tripId,
    'day_number':    dayNumber,
    'activity_name': activityName,
    'description':   description,
    'location':      location,
    'start_time':    startTime,
    'end_time':      endTime,
    'booking_link':  bookingLink,
    'created_by':    createdBy,
  };

  int get netVotes => upvotes - downvotes;

  ItineraryItem copyWith({
    String? userVote,
    int? upvotes,
    int? downvotes,
  }) => ItineraryItem(
    id:           id,
    tripId:       tripId,
    dayNumber:    dayNumber,
    activityName: activityName,
    description:  description,
    location:     location,
    startTime:    startTime,
    endTime:      endTime,
    bookingLink:  bookingLink,
    createdBy:    createdBy,
    createdAt:    createdAt,
    upvotes:      upvotes ?? this.upvotes,
    downvotes:    downvotes ?? this.downvotes,
    userVote:     userVote ?? this.userVote,
  );
}
