import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/wc_avatar.dart';
import '../providers/stories_provider.dart';

class StoryViewerScreen extends ConsumerStatefulWidget {
  final String tripId;
  const StoryViewerScreen({super.key, required this.tripId});

  @override
  ConsumerState<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends ConsumerState<StoryViewerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int _currentIndex = 0;
  List<StoryMemory> _stories = [];
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _animController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startStoryTimer(List<StoryMemory> stories) {
    _timer?.cancel();
    _animController.stop();
    _animController.reset();
    
    if (stories.isEmpty) return;
    
    _animController.duration = const Duration(seconds: 5);
    _animController.forward().then((_) {
      _nextStory();
    });
  }

  void _nextStory() {
    if (_currentIndex < _stories.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _startStoryTimer(_stories);
    } else {
      context.pop();
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _startStoryTimer(_stories);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storiesAsync = ref.watch(storiesProvider(widget.tripId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: storiesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
        error: (e, _) => Center(child: Text('Error loading stories: $e', style: const TextStyle(color: Colors.white))),
        data: (stories) {
          if (stories.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.pop();
            });
            return const SizedBox.shrink();
          }

          if (_stories.isEmpty) {
            _stories = stories;
            _startStoryTimer(_stories);
          }

          final story = _stories[_currentIndex];

          return GestureDetector(
            onVerticalDragUpdate: (details) {
              if (details.delta.dy > 10) {
                context.pop();
              }
            },
            child: Stack(
              children: [
                // ── Story Image Background ─────────────────────
                Positioned.fill(
                  child: story.storyMedia.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: story.storyMedia.first,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey[900],
                            child: const Center(child: Text('📷', style: TextStyle(fontSize: 48))),
                          ),
                        )
                      : Container(
                          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                        ),
                ),

                // Dark vignetting overlay
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black54, Colors.transparent, Colors.transparent, Colors.black87],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),

                // ── Interactive Navigation Zones ──────────────
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _previousStory,
                          behavior: HitTestBehavior.translucent,
                          child: const SizedBox.expand(),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: _nextStory,
                          behavior: HitTestBehavior.translucent,
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Safe Top Area Content ──────────────────────
                Positioned(
                  top: MediaQuery.of(context).padding.top + AppSizes.sm,
                  left: AppSizes.md,
                  right: AppSizes.md,
                  child: Column(
                    children: [
                      // Linear progress bars
                      Row(
                        children: List.generate(_stories.length, (index) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(1),
                                child: AnimatedBuilder(
                                  animation: _animController,
                                  builder: (context, child) {
                                    double val = 0.0;
                                    if (index < _currentIndex) {
                                      val = 1.0;
                                    } else if (index == _currentIndex) {
                                      val = _animController.value;
                                    }
                                    return LinearProgressIndicator(
                                      value: val,
                                      minHeight: 3,
                                      backgroundColor: Colors.white24,
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                    );
                                  },
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: AppSizes.md),

                      // User profile row & close button
                      Row(
                        children: [
                          WCAvatar(
                            initials: story.author?.initials ?? '?',
                            imageUrl: story.author?.profilePhoto,
                            radius: 18,
                            showBorder: true,
                            borderColor: Colors.white,
                            borderWidth: 1.5,
                          ),
                          const SizedBox(width: AppSizes.sm),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                story.author?.fullName ?? 'Crew Member',
                                style: AppTypography.titleMd.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'Day ${story.dayNumber}',
                                style: AppTypography.caption.copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white, size: 28),
                            onPressed: () => context.pop(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ── Prompt & Prompt Answer Card (Bottom) ──────
                if (story.promptAnswer != null)
                  Positioned(
                    left: AppSizes.pagePadding,
                    right: AppSizes.pagePadding,
                    bottom: MediaQuery.of(context).padding.bottom + AppSizes.xl,
                    child: Container(
                      padding: const EdgeInsets.all(AppSizes.md),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: Colors.white24, width: 1),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(AppSizes.radiusXs),
                            ),
                            child: Text(
                              'Story Prompt 💬',
                              style: AppTypography.labelSm.copyWith(color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: AppSizes.sm),
                          Text(
                            story.promptAnswer!,
                            style: AppTypography.bodyLg.copyWith(
                              color: Colors.white,
                              height: 1.4,
                              fontWeight: FontWeight.w500,
                              shadows: [
                                const Shadow(
                                  color: Colors.black54,
                                  offset: Offset(0, 1.5),
                                  blurRadius: 4.0,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
