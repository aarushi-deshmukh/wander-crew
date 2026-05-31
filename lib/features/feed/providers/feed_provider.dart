import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/post.dart';
import '../../../core/models/comment.dart';
import '../../../core/models/reaction.dart';
import '../../../core/services/supabase_service.dart';

// ── Feed Posts ────────────────────────────────────────────────
class FeedNotifier extends FamilyAsyncNotifier<List<Post>, String> {
  @override
  Future<List<Post>> build(String tripId) async => _fetchFeed(tripId);

  Future<List<Post>> _fetchFeed(String tripId) async {
    final data = await SupabaseService.client
        .from('posts')
        .select('''
          *,
          profiles(id, username, full_name, profile_photo),
          reactions(id, post_id, user_id, emoji_type, created_at)
        ''')
        .eq('trip_id', tripId)
        .order('created_at', ascending: false);

    return data.map((e) => Post.fromJson(e)).toList();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchFeed(arg));
  }

  Future<void> createPost({
    required List<String> mediaUrls,
    String? caption,
    int? taggedDay,
    String? taggedLocation,
  }) async {
    final userId = SupabaseService.currentUserId!;
    await SupabaseService.client.from('posts').insert({
      'trip_id':          arg,
      'user_id':          userId,
      'caption':          caption,
      'media_urls':       mediaUrls,
      'tagged_day':       taggedDay,
      'tagged_location':  taggedLocation,
    });
    refresh();
  }

  Future<void> toggleReaction({
    required String postId,
    required String emoji,
  }) async {
    final userId = SupabaseService.currentUserId!;
    // Check if already reacted
    final existing = await SupabaseService.client
        .from('reactions')
        .select()
        .eq('post_id', postId)
        .eq('user_id', userId)
        .eq('emoji_type', emoji)
        .maybeSingle();

    if (existing != null) {
      await SupabaseService.client
          .from('reactions')
          .delete()
          .eq('id', existing['id'] as String);
    } else {
      await SupabaseService.client.from('reactions').insert({
        'post_id':    postId,
        'user_id':    userId,
        'emoji_type': emoji,
      });
    }
    refresh();
  }

  Future<void> deletePost(String postId) async {
    await SupabaseService.client.from('posts').delete().eq('id', postId);
    refresh();
  }
}

final feedProvider =
    AsyncNotifierProviderFamily<FeedNotifier, List<Post>, String>(
        FeedNotifier.new);

// ── Comments ──────────────────────────────────────────────────
class CommentsNotifier extends FamilyAsyncNotifier<List<Comment>, String> {
  @override
  Future<List<Comment>> build(String postId) async => _fetchComments(postId);

  Future<List<Comment>> _fetchComments(String postId) async {
    final data = await SupabaseService.client
        .from('comments')
        .select('''
          *,
          profiles(id, username, full_name, profile_photo)
        ''')
        .eq('post_id', postId)
        .isFilter('parent_comment_id', null)
        .order('created_at', ascending: true);

    return data.map((e) => Comment.fromJson(e)).toList();
  }

  Future<void> addComment({
    required String content,
    String? parentCommentId,
  }) async {
    final userId = SupabaseService.currentUserId!;
    await SupabaseService.client.from('comments').insert({
      'post_id':           arg,
      'user_id':           userId,
      'content':           content,
      'parent_comment_id': parentCommentId,
    });
    ref.invalidateSelf();
  }
}

final commentsProvider =
    AsyncNotifierProviderFamily<CommentsNotifier, List<Comment>, String>(
        CommentsNotifier.new);
