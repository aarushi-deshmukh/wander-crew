import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../widgets/memory_card.dart';
import 'trip_vault.dart';


class TripSummary extends StatelessWidget {
  const TripSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HERO HEADER (inline)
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
                // Trip Header Info (MATCHING DESIGN)
                Positioned(
                  bottom: 35,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Date Range
                      const Text(
                        "OCT 12 – OCT 20",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Trip Title
                      const Text(
                        "Bali Getaway 2024",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          height: 1.1,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Crew + Invite Row
                      Row(
                        children: [
                          // Crew Avatars Overlap
                          SizedBox(
                            width: 150,
                            height: 42,
                            child: Stack(
                              children: [
                                _crewAvatar("https://randomuser.me/api/portraits/women/44.jpg", 0),
                                _crewAvatar("https://randomuser.me/api/portraits/men/32.jpg", 30),
                                _crewAvatar("https://randomuser.me/api/portraits/women/65.jpg", 60),

                                // +2 bubble
                                Positioned(
                                  left: 90,
                                  child: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.primary,
                                    child: const Text(
                                      "+2",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Spacer(),

                          // Invite Button Pill
                          Container(
                              margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              children: const [
                                Icon(
                                  Icons.person_add_alt_1,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Invite",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),


              ],
            ),

            // MAIN CARD SECTION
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
                  // ACTION BUTTONS (inline)
                  Row(
                    children: [
                      _ActionTile(
                        icon: Icons.map_outlined,
                        title: "Itinerary",
                        onTap: () {},
                      ),
                      _ActionTile(
                        icon: Icons.paid_outlined,
                        title: "Expenses",
                        onTap: () {},
                      ),

                      ///  VAULT NAVIGATION
                      _ActionTile(
                        icon: Icons.folder_outlined,
                        title: "Vault",
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TripVaultPage(),
                            ),
                          );
                        },
                      ),

                      _ActionTile(
                        icon: Icons.list_alt,
                        title: "Notes",
                        onTap: () {},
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
              Column(
                children: const [
                  TripMemoryPostCard(
                    name: "Yuki Tanaka",
                    timeAgo: "2h ago",
                    caption: "Best ramen ever 🍜",
                    imageUrl: "assets/bali.jpg",
                    likes: 14,
                    comments: 3,
                  ),
                  SizedBox(height: 18),
                  TripMemoryPostCard(
                    name: "Yuma",
                    timeAgo: "Yesterday",
                    caption: "Kyoto sunsets are unreal 🌅",
                    imageUrl: "https://images.unsplash.com/photo-1549693578-d683be217e58",
                    likes: 22,
                    comments: 5,
                  ),
                ],
              )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Inline Action Tile (only used here)
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              height: 58,
              width: 58,
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                icon,
                color: AppColors.accentDark,
                size: 26,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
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


Positioned _crewAvatar(String url, double left) {
  return Positioned(
    left: left,
    child: CircleAvatar(
      radius: 18,
      backgroundColor: Colors.white,
      child: CircleAvatar(
        radius: 16,
        backgroundImage: NetworkImage(url),
      ),
    ),
  );
}
