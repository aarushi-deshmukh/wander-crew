import 'user_profile.dart';
import 'reaction.dart';

class Post {
  final String id;
  final String tripId;
  final String userId;
  final String? caption;
  final List<String> mediaUrls;
  final int? taggedDay;
  final String? taggedLocation;
  final bool isPinned;
  final DateTime createdAt;
  final UserProfile? author;
  final List<Reaction>? reactions;
  final int commentsCount;

  const Post({
    required this.id,
    required this.tripId,
    required this.userId,
    this.caption,
    required this.mediaUrls,
    this.taggedDay,
    this.taggedLocation,
    this.isPinned = false,
    required this.createdAt,
    this.author,
    this.reactions,
    this.commentsCount = 0,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    final rawUrls = json['media_urls'];
    List<String> urls = [];
    if (rawUrls is List) {
      urls = rawUrls.map((e) => e.toString()).toList();
    } else if (rawUrls is String) {
      // Fallback for plain string
      urls = [rawUrls];
    }

    return Post(
      id:              json['id'] as String,
      tripId:          json['trip_id'] as String,
      userId:          json['user_id'] as String,
      caption:         json['caption'] as String?,
      mediaUrls:       urls,
      taggedDay:       json['tagged_day'] as int?,
      taggedLocation:  json['tagged_location'] as String?,
      isPinned:        (json['is_pinned'] as bool?) ?? false,
      createdAt:       DateTime.parse(json['created_at'] as String),
      author:          json['profiles'] != null
          ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
          : null,
      reactions:       (json['reactions'] as List<dynamic>?)
          ?.map((r) => Reaction.fromJson(r as Map<String, dynamic>))
          .toList(),
      commentsCount:   (json['comments_count'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'trip_id':          tripId,
    'user_id':          userId,
    'caption':          caption,
    'media_urls':       mediaUrls,
    'tagged_day':       taggedDay,
    'tagged_location':  taggedLocation,
    'is_pinned':        isPinned,
  };

  // Reaction helpers
  Map<String, int> get reactionCounts {
    final counts = <String, int>{};
    for (final r in reactions ?? []) {
      counts[r.emojiType] = (counts[r.emojiType] ?? 0) + 1;
    }
    return counts;
  }

  bool hasReacted(String userId, String emoji) =>
      reactions?.any((r) => r.userId == userId && r.emojiType == emoji) ?? false;

  int totalReactions() => reactions?.length ?? 0;
}
