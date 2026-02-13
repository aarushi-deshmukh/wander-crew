import 'package:flutter/material.dart';
import '../../constants/colors.dart';

class TripMemoryPostCard extends StatelessWidget {
  final String name;
  final String timeAgo;
  final String caption;
  final String imageUrl;
  final int likes;
  final int comments;

  const TripMemoryPostCard({
    super.key,
    required this.name,
    required this.timeAgo,
    required this.caption,
    required this.imageUrl,
    required this.likes,
    required this.comments,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            offset: Offset(0, 6),
            color: AppColors.shadow,
          ),
        ],
        border: Border.all(
          color: AppColors.khaki,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 👤 Header Row
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.accentLight,
                child: Text(
                  name[0],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.espresso,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      timeAgo,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.more_horiz,
                color: AppColors.textTertiary,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 📝 Caption
          Text(
            caption,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 14),

          // 🖼 Image
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.network(
              imageUrl,
              height: 190,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 14),

          // ❤️ Footer Actions
          Row(
            children: [
              Icon(
                Icons.favorite_border,
                size: 20,
                color: AppColors.accentDark,
              ),
              const SizedBox(width: 6),
              Text(
                "$likes",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(width: 18),

              Icon(
                Icons.chat_bubble_outline,
                size: 20,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                "$comments",
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
