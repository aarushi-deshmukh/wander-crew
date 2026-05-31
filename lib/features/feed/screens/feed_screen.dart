import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';

class FeedScreen extends ConsumerWidget {
  final String tripId;
  const FeedScreen({super.key, required this.tripId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              size: AppSizes.iconSm, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Feed', style: AppTypography.titleLg),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📸', style: TextStyle(fontSize: 64)),
            const SizedBox(height: AppSizes.md),
            Text('Trip Feed', style: AppTypography.headlineMd),
            const SizedBox(height: AppSizes.sm),
            Text('Photos & memories from your crew.',
                style: AppTypography.bodyMd
                    .copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
