import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_text_field.dart';
import '../providers/feed_provider.dart';

class PostCreateScreen extends ConsumerStatefulWidget {
  final String tripId;
  const PostCreateScreen({super.key, required this.tripId});

  @override
  ConsumerState<PostCreateScreen> createState() => _PostCreateScreenState();
}

class _PostCreateScreenState extends ConsumerState<PostCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _captionController = TextEditingController();
  final _locationController = TextEditingController();
  
  int _selectedDay = 1;
  bool _isPosting = false;
  double _uploadProgress = 0.0;
  
  // Mock image picker list
  final List<String> _mockImages = [
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=500',
    'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=500',
    'https://images.unsplash.com/photo-1476514525535-07fb3b4ae5f1?w=500',
    'https://images.unsplash.com/photo-1506929562872-bb421503ef21?w=500',
  ];
  
  final List<String> _selectedImages = [];

  @override
  void dispose() {
    _captionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _handlePost() async {
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one photo 📸')),
      );
      return;
    }

    setState(() {
      _isPosting = true;
      _uploadProgress = 0.1;
    });

    // Simulate upload progress
    for (int i = 2; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      setState(() {
        _uploadProgress = i / 10.0;
      });
    }

    try {
      await ref.read(feedProvider(widget.tripId).notifier).createPost(
        mediaUrls: _selectedImages,
        caption: _captionController.text.trim(),
        taggedDay: _selectedDay,
        taggedLocation: _locationController.text.trim().isEmpty 
            ? null 
            : _locationController.text.trim(),
      );
      if (mounted) {
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPosting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('New Memory', style: AppTypography.titleLg),
        centerTitle: true,
        actions: [
          if (!_isPosting)
            TextButton(
              onPressed: _handlePost,
              child: Text(
                'Post',
                style: AppTypography.labelLg.copyWith(color: AppColors.accent),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Selected images preview / upload area
                  if (_selectedImages.isEmpty)
                    GestureDetector(
                      onTap: () {
                        // Automatically select the first mock image
                        setState(() {
                          _selectedImages.add(_mockImages[0]);
                        });
                      },
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                          border: Border.all(
                            color: AppColors.border,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 40,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(height: AppSizes.sm),
                            Text(
                              'Tap to select memory photos',
                              style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 120,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _selectedImages.length + 1,
                            separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                            itemBuilder: (context, index) {
                              if (index == _selectedImages.length) {
                                return GestureDetector(
                                  onTap: () {
                                    final nextIndex = _selectedImages.length % _mockImages.length;
                                    setState(() {
                                      _selectedImages.add(_mockImages[nextIndex]);
                                    });
                                  },
                                  child: Container(
                                    width: 120,
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: const Center(
                                      child: Icon(Icons.add_a_photo_outlined, color: AppColors.textTertiary),
                                    ),
                                  ),
                                );
                              }
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                                    child: Image.network(
                                      _selectedImages[index],
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedImages.removeAt(index);
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close, size: 16, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: AppSizes.lg),

                  // Caption TextField
                  Text('Caption', style: AppTypography.titleMd),
                  const SizedBox(height: AppSizes.sm),
                  WCTextField(
                    controller: _captionController,
                    hint: 'Share a story about this memory...',
                    maxLines: 4,
                  ),

                  const SizedBox(height: AppSizes.lg),

                  // Tag Location
                  Text('Location', style: AppTypography.titleMd),
                  const SizedBox(height: AppSizes.sm),
                  WCTextField(
                    controller: _locationController,
                    hint: 'Where was this taken?',
                    prefixIcon: Icons.location_on_outlined,
                  ),

                  const SizedBox(height: AppSizes.lg),

                  // Day Selector
                  Text('Trip Day', style: AppTypography.titleMd),
                  const SizedBox(height: AppSizes.sm),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 7,
                      separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                      itemBuilder: (context, index) {
                        final dayNum = index + 1;
                        final isSelected = _selectedDay == dayNum;
                        return ChoiceChip(
                          label: Text('Day $dayNum'),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedDay = dayNum);
                            }
                          },
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          labelStyle: AppTypography.labelMd.copyWith(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: AppSizes.xxl),

                  if (!_isPosting)
                    WCButton(
                      label: 'Share Memory 📸',
                      onPressed: _handlePost,
                    ),
                ],
              ),
            ),
          ),
          if (_isPosting)
            Container(
              color: Colors.black26,
              child: Center(
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: AppSizes.xl),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: AppColors.accent),
                        const SizedBox(height: AppSizes.md),
                        Text(
                          'Uploading memory...',
                          style: AppTypography.titleMd,
                        ),
                        const SizedBox(height: AppSizes.sm),
                        LinearProgressIndicator(
                          value: _uploadProgress,
                          backgroundColor: AppColors.disabledBg,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text('${(_uploadProgress * 100).toInt()}%'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
