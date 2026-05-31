class Reaction {
  final String id;
  final String postId;
  final String userId;
  final String emojiType;
  final DateTime createdAt;

  const Reaction({
    required this.id,
    required this.postId,
    required this.userId,
    required this.emojiType,
    required this.createdAt,
  });

  factory Reaction.fromJson(Map<String, dynamic> json) => Reaction(
    id:        json['id'] as String,
    postId:    json['post_id'] as String,
    userId:    json['user_id'] as String,
    emojiType: json['emoji_type'] as String,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  static const List<String> supportedEmojis = ['❤️', '😂', '🔥', '😭', '😍'];
}
