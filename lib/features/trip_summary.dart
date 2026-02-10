import 'package:flutter/material.dart';
import '../../constants/colors.dart';

import '../widgets/crew_row.dart';
import '../widgets/memory_card.dart';

class TripSummary extends StatelessWidget {
  const TripSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ✅ HERO HEADER (inline)
            Stack(
              children: [
                Container(
                  height: 320,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: NetworkImage(
                        "https://images.unsplash.com/photo-1549693578-d683be217e58",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                // Overlay using predefined AppColors.overlay
                Container(
                  height: 320,
                  color: AppColors.overlay,
                ),

                // Back Button
                Positioned(
                  top: 50,
                  left: 20,
                  child: CircleAvatar(
                    backgroundColor: AppColors.surface,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      color: AppColors.textPrimary,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),

                // Settings Button
                Positioned(
                  top: 50,
                  right: 20,
                  child: CircleAvatar(
                    backgroundColor: AppColors.surface,
                    child: IconButton(
                      icon: const Icon(Icons.settings),
                      color: AppColors.textPrimary,
                      onPressed: () {},
                    ),
                  ),
                ),

                // Trip Info
                Positioned(
                  bottom: 60,
                  left: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Happening Now",
                        style: TextStyle(
                          color: AppColors.textOnDark,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Kyoto Summer",
                        style: TextStyle(
                          color: AppColors.textOnBrown,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Aug 12 – Aug 24, 2024",
                        style: TextStyle(
                          color: AppColors.textOnDark,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // ✅ MAIN CARD SECTION
            Container(
              transform: Matrix4.translationValues(0, -28, 0),
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Crew Row (separate widget)
                  const CrewRow(),

                  const SizedBox(height: 22),

                  // ✅ ACTION BUTTONS (inline)
                  Row(
                    children: const [
                      _ActionTile(
                        icon: Icons.map_outlined,
                        title: "Itinerary",
                      ),
                      _ActionTile(
                        icon: Icons.paid_outlined,
                        title: "Expenses",
                      ),
                      _ActionTile(
                        icon: Icons.folder_outlined,
                        title: "Vault",
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // Memories Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Trip Memories",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        "View All",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentDark,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Memory Card (separate widget)
                  const MemoryCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ Inline Action Tile (only used here)
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;

  const _ActionTile({
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.khaki),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.accentDark),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
