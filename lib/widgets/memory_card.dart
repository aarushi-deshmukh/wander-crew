import 'package:flutter/material.dart';
import '../../../constants/colors.dart';

class MemoryCard extends StatelessWidget {
  const MemoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppColors.lightBeige,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: const [
              CircleAvatar(
                radius: 18,
                backgroundImage: NetworkImage(
                  "https://randomuser.me/api/portraits/women/65.jpg",
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Yuki Tanaka\n2h ago",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(Icons.more_horiz, color: AppColors.textSecondary),
            ],
          ),

          const SizedBox(height: 12),

          const Text(
            "Found the best ramen spot in Gion! 🍜 We need to come back here tomorrow.",
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(height: 14),

          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.network(
              "https://images.unsplash.com/photo-1604908554162-45f89c9186b5",
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          )
        ],
      ),
    );
  }
}
