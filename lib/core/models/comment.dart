import 'user_profile.dart';

class Comment {
  final String id;
  final String postId;
  final String userId;
  final String? parentCommentId;
  final String content;
  final DateTime createdAt;
  final UserProfile? author;
  final List<Comment>? replies;

  const Comment({
    required this.id,
    required this.postId,
    required this.userId,
    this.parentCommentId,
    required this.content,
    required this.createdAt,
    this.author,
    this.replies,
  });

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id:              json['id'] as String,
    postId:          json['post_id'] as String,
    userId:          json['user_id'] as String,
    parentCommentId: json['parent_comment_id'] as String?,
    content:         json['content'] as String,
    createdAt:       DateTime.parse(json['created_at'] as String),
    author:          json['profiles'] != null
        ? UserProfile.fromJson(json['profiles'] as Map<String, dynamic>)
        : null,
    replies:         (json['replies'] as List<dynamic>?)
        ?.map((r) => Comment.fromJson(r as Map<String, dynamic>))
        .toList(),
  );

  bool get isReply => parentCommentId != null;
}
