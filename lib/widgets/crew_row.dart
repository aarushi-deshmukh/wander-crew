import 'package:flutter/material.dart';
import '../../../constants/colors.dart';

class CrewRow extends StatelessWidget {
  const CrewRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Avatars
        Row(
          children: [
            _avatar(),
            _avatar(),
            _avatar(),
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.khaki,
              child: const Text(
                "+2",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),

        // Invite Button
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentLight,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () {},
          icon: const Icon(
            Icons.person_add,
            color: AppColors.espresso,
          ),
          label: const Text(
            "Invite",
            style: TextStyle(
              color: AppColors.espresso,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _avatar() {
    return const Padding(
      padding: EdgeInsets.only(right: 6),
      child: CircleAvatar(
        radius: 18,
        backgroundImage: NetworkImage(
          "https://randomuser.me/api/portraits/women/44.jpg",
        ),
      ),
    );
  }
}
