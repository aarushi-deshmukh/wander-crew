import 'user_profile.dart';

class VaultDocument {
  final String id;
  final String tripId;
  final String uploadedBy;
  final String fileUrl;
  final String category;
  final String title;
  final Map<String, dynamic>? extractedDetails;
  final bool isPinned;
  final DateTime uploadedAt;
  final UserProfile? uploader;

  const VaultDocument({
    required this.id,
    required this.tripId,
    required this.uploadedBy,
    required this.fileUrl,
    required this.category,
    required this.title,
    this.extractedDetails,
    this.isPinned = false,
    required this.uploadedAt,
    this.uploader,
  });

  factory VaultDocument.fromJson(Map<String, dynamic> json) => VaultDocument(
    id:               json['id'] as String,
    tripId:           json['trip_id'] as String,
    uploadedBy:       json['uploaded_by'] as String,
    fileUrl:          json['file_url'] as String,
    category:         json['category'] as String,
    title:            json['title'] as String,
    extractedDetails: json['extracted_details'] as Map<String, dynamic>?,
    isPinned:         (json['is_pinned'] as bool?) ?? false,
    uploadedAt:       DateTime.parse(json['uploaded_at'] as String),
    uploader:         json['profiles'] != null
        ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
        : null,
  );

  static const List<String> categories = [
    'flight', 'hotel', 'transport', 'activity', 'visa', 'insurance', 'other',
  ];

  static String categoryEmoji(String category) {
    switch (category) {
      case 'flight':    return '✈️';
      case 'hotel':     return '🏨';
      case 'transport': return '🚆';
      case 'activity':  return '🎟️';
      case 'visa':      return '📄';
      case 'insurance': return '🛡️';
      default:          return '📋';
    }
  }
}

class SharedNote {
  final String id;
  final String tripId;
  final String createdBy;
  final String title;
  final String content;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  final UserProfile? author;

  const SharedNote({
    required this.id,
    required this.tripId,
    required this.createdBy,
    required this.title,
    required this.content,
    this.pinned = false,
    required this.createdAt,
    required this.updatedAt,
    this.author,
  });

  factory SharedNote.fromJson(Map<String, dynamic> json) => SharedNote(
    id:        json['id'] as String,
    tripId:    json['trip_id'] as String,
    createdBy: json['created_by'] as String,
    title:     json['title'] as String,
    content:   json['content'] as String,
    pinned:    (json['pinned'] as bool?) ?? false,
    createdAt: DateTime.parse(json['created_at'] as String),
    updatedAt: DateTime.parse((json['updated_at'] as String?) ?? json['created_at'] as String),
    author:    json['profiles'] != null
        ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
        : null,
  );
}

class StoryMemory {
  final String id;
  final String tripId;
  final String userId;
  final List<String> storyMedia;
  final String? promptAnswer;
  final int dayNumber;
  final DateTime createdAt;
  final UserProfile? author;

  const StoryMemory({
    required this.id,
    required this.tripId,
    required this.userId,
    required this.storyMedia,
    this.promptAnswer,
    required this.dayNumber,
    required this.createdAt,
    this.author,
  });

  factory StoryMemory.fromJson(Map<String, dynamic> json) {
    final rawMedia = json['story_media'];
    List<String> media = [];
    if (rawMedia is List) {
      media = rawMedia.map((e) => e.toString()).toList();
    }

    return StoryMemory(
      id:           json['id'] as String,
      tripId:       json['trip_id'] as String,
      userId:       json['user_id'] as String,
      storyMedia:   media,
      promptAnswer: json['prompt_answer'] as String?,
      dayNumber:    json['day_number'] as int,
      createdAt:    DateTime.parse(json['created_at'] as String),
      author:       json['profiles'] != null
          ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
          : null,
    );
  }

  static const List<String> prompts = [
    'Best moment today? 🌟',
    'Funniest thing that happened? 😂',
    'Something new we learned? 🧠',
    'Best food we tried? 🍜',
    'Unexpected adventure? 🎲',
  ];
}

class MapMemory {
  final String id;
  final String tripId;
  final String? postId;
  final double latitude;
  final double longitude;
  final String? locationName;
  final DateTime createdAt;

  const MapMemory({
    required this.id,
    required this.tripId,
    this.postId,
    required this.latitude,
    required this.longitude,
    this.locationName,
    required this.createdAt,
  });

  factory MapMemory.fromJson(Map<String, dynamic> json) => MapMemory(
    id:           json['id'] as String,
    tripId:       json['trip_id'] as String,
    postId:       json['post_id'] as String?,
    latitude:     (json['latitude'] as num).toDouble(),
    longitude:    (json['longitude'] as num).toDouble(),
    locationName: json['location_name'] as String?,
    createdAt:    DateTime.parse(json['created_at'] as String),
  );
}

class AppNotification {
  final String id;
  final String userId;
  final String? actorId;
  final String type;
  final String title;
  final String body;
  final String? tripId;
  final String? referenceId;
  final bool isRead;
  final DateTime createdAt;
  final UserProfile? actor;

  const AppNotification({
    required this.id,
    required this.userId,
    this.actorId,
    required this.type,
    required this.title,
    required this.body,
    this.tripId,
    this.referenceId,
    this.isRead = false,
    required this.createdAt,
    this.actor,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id:          json['id'] as String,
        userId:      json['user_id'] as String,
        actorId:     json['actor_id'] as String?,
        type:        json['type'] as String,
        title:       json['title'] as String,
        body:        json['body'] as String,
        tripId:      json['trip_id'] as String?,
        referenceId: json['reference_id'] as String?,
        isRead:      (json['is_read'] as bool?) ?? false,
        createdAt:   DateTime.parse(json['created_at'] as String),
        actor:       json['actor'] != null
            ? UserProfile.fromJson(json['actor'] as Map<String, dynamic>)
            : null,
      );

  static String iconForType(String type) {
    switch (type) {
      case 'reaction':   return '❤️';
      case 'comment':    return '💬';
      case 'expense':    return '💰';
      case 'itinerary':  return '🗺️';
      case 'invite':     return '✉️';
      case 'upload':     return '📸';
      default:           return '🔔';
    }
  }
}
