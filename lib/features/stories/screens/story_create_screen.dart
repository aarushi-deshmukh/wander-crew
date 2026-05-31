import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/models/models.dart';
import '../../../shared/widgets/wc_button.dart';
import '../../../shared/widgets/wc_text_field.dart';
import '../providers/stories_provider.dart';

class StoryCreateScreen extends ConsumerStatefulWidget {
  final String tripId;
  const StoryCreateScreen({super.key, required this.tripId});

  @override
  ConsumerState<StoryCreateScreen> createState() => _StoryCreateScreenState();
}

class _StoryCreateScreenState extends ConsumerState<StoryCreateScreen> {
  final _answerController = TextEditingController();
  String? _selectedPrompt;
  int _selectedDay = 1;
  bool _isSharing = false;

  final List<String> _mockStoryImages = [
    'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=600',
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=600',
    'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=600',
    'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=600',
  ];
  
  String? _selectedImage;

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _shareStory() async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a photo for your story 📸')),
      );
      return;
    }
    if (_selectedPrompt == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a prompt 💬')),
      );
      return;
    }
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write your answer to the prompt 📝')),
      );
      return;
    }

    setState(() => _isSharing = true);

    try {
      final answerText = '$_selectedPrompt\n${_answerController.text.trim()}';
      await ref.read(storiesProvider(widget.tripId).notifier).addStory(
            mediaUrl: _selectedImage!,
            promptAnswer: answerText,
            dayNumber: _selectedDay,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Story shared with your crew! ✈️🌟')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSharing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share story: $e')),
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
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: AppSizes.iconSm, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Add Daily Story', style: AppTypography.titleLg),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image selection area
            Text('Select Story Photo', style: AppTypography.titleMd),
            const SizedBox(height: AppSizes.sm),
            _selectedImage == null
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedImage = _mockStoryImages[0];
                      });
                    },
                    child: Container(
                      height: 220,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(color: AppColors.border, width: 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.camera_alt_outlined, size: 48, color: AppColors.textTertiary),
                          const SizedBox(height: AppSizes.sm),
                          Text(
                            'Tap to take or choose photo',
                            style: AppTypography.bodyMd.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                            child: Image.network(
                              _selectedImage!,
                              height: 240,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedImage = null),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 20, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.sm),
                      SizedBox(
                        height: 60,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _mockStoryImages.length,
                          separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                          itemBuilder: (context, index) {
                            final img = _mockStoryImages[index];
                            final isSel = _selectedImage == img;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedImage = img),
                              child: Container(
                                width: 60,
                                decoration: BoxDecoration(
                                  border: isSel ? Border.all(color: AppColors.accent, width: 3) : null,
                                  borderRadius: BorderRadius.circular(AppSizes.radiusXs),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(AppSizes.radiusXs - 2),
                                  child: Image.network(img, fit: BoxFit.cover),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: AppSizes.lg),

            // Prompt chips selector
            Text('Choose a Story Prompt', style: AppTypography.titleMd),
            const SizedBox(height: AppSizes.sm),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: StoryMemory.prompts.map((prompt) {
                final isSelected = _selectedPrompt == prompt;
                return ChoiceChip(
                  label: Text(prompt),
                  selected: isSelected,
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  labelStyle: AppTypography.labelSm.copyWith(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                  onSelected: (selected) {
                    setState(() {
                      _selectedPrompt = selected ? prompt : null;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: AppSizes.lg),

            // Prompt Answer
            if (_selectedPrompt != null) ...[
              Text('Your Answer', style: AppTypography.titleMd),
              const SizedBox(height: AppSizes.sm),
              WCTextField(
                controller: _answerController,
                hint: 'Share it here with the crew...',
                maxLines: 3,
              ),
              const SizedBox(height: AppSizes.lg),
            ],

            // Day Number Selector
            Text('Trip Day', style: AppTypography.titleMd),
            const SizedBox(height: AppSizes.sm),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 10,
                separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
                itemBuilder: (context, index) {
                  final dayNum = index + 1;
                  final isSelected = _selectedDay == dayNum;
                  return ChoiceChip(
                    label: Text('Day $dayNum'),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    labelStyle: AppTypography.labelSm.copyWith(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedDay = dayNum);
                      }
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: AppSizes.xl),

            WCButton(
              label: 'Share Story ✈️✨',
              isLoading: _isSharing,
              onPressed: _shareStory,
            ),
          ],
        ),
      ),
    );
  }
}
