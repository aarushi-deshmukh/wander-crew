import 'package:flutter/material.dart';
import '../../constants/colors.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accentDark,
        onPressed: () {},
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔍 Search Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      blurRadius: 10,
                      color: AppColors.shadow,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    icon: Icon(Icons.search),
                    hintText: "Search destinations, hotels...",
                    border: InputBorder.none,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // 🏷 Category Chips
              Row(
                children: const [
                  ExploreChip(title: "All", selected: true),
                  SizedBox(width: 10),
                  ExploreChip(title: "Beaches"),
                  SizedBox(width: 10),
                  ExploreChip(title: "Mountains"),
                ],
              ),

              const SizedBox(height: 26),

              // 🔥 Trending Now Header
              SectionHeader(
                title: "Trending Now 🔥",
                action: "See All",
              ),

              const SizedBox(height: 14),

              // Trending Cards Horizontal
              SizedBox(
                height: 220,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    TrendingCard(
                      title: "Venice",
                      country: "Italy",
                      rating: "4.9",
                      imageUrl:
                      "https://images.unsplash.com/photo-1502602898657-3e91760cbb34",
                    ),
                    SizedBox(width: 14),
                    TrendingCard(
                      title: "Bali",
                      country: "Indonesia",
                      rating: "4.8",
                      imageUrl:
                      "https://images.unsplash.com/photo-1501785888041-af3ef285b470",
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // 💎 Hidden Gems Header
              SectionHeader(
                title: "Hidden Gems 💎",
                action: "See All",
              ),

              const SizedBox(height: 14),

              // Hidden Gems Grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.82,
                  children: const [
                    GemCard(
                      title: "Cinque Terre",
                      country: "Italy",
                      imageUrl:
                      "https://images.unsplash.com/photo-1502784444187-359ac186c5bb",
                    ),
                    GemCard(
                      title: "Cappadocia",
                      country: "Turkey",
                      imageUrl:
                      "https://images.unsplash.com/photo-1527838832700-5059252407fa",
                    ),
                    GemCard(
                      title: "Banff",
                      country: "Canada",
                      imageUrl:
                      "https://images.unsplash.com/photo-1500043357865-c6b8827edf7a",
                    ),
                    GemCard(
                      title: "Tokyo",
                      country: "Japan",
                      imageUrl:
                      "https://images.unsplash.com/photo-1549692520-acc6669e2f0c",
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String action;

  const SectionHeader({
    super.key,
    required this.title,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          action,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.accentDark,
          ),
        ),
      ],
    );
  }
}

class TrendingCard extends StatelessWidget {
  final String title;
  final String country;
  final String rating;
  final String imageUrl;

  const TrendingCard({
    super.key,
    required this.title,
    required this.country,
    required this.rating,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        children: [
          Image.network(
            imageUrl,
            height: 220,
            width: 160,
            fit: BoxFit.cover,
          ),

          Container(
            height: 220,
            width: 160,
            color: AppColors.primary,
          ),

          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text("⭐ $rating"),
            ),
          ),

          Positioned(
            bottom: 16,
            left: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  country,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class GemCard extends StatelessWidget {
  final String title;
  final String country;
  final String imageUrl;

  const GemCard({
    super.key,
    required this.title,
    required this.country,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            color: AppColors.shadow,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(18),
            ),
            child: Image.network(
              imageUrl,
              height: 110,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  country,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class ExploreChip extends StatelessWidget {
  final String title;
  final bool selected;

  const ExploreChip({
    super.key,
    required this.title,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.accentDark : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.khaki),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textPrimary,
        ),
      ),
    );
  }
}
