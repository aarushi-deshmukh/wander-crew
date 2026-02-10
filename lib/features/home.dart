import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../widgets/trip_card.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/tab_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final PageController _recommendationController = PageController(
    viewportFraction: 0.78,
  );

  int _currentRecommendation = 0;

  @override
  void dispose() {
    _recommendationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true,
      // Allow content to extend under the nav bar
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.flight_takeoff, color: AppColors.primary, size: 28),
            const SizedBox(width: 8),
            Text(
              'WanderCrew',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.notifications_outlined),
              color: AppColors.textPrimary,
              onPressed: () {},
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Your Trips Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your Trips',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'View history',
                      style: TextStyle(
                        color: AppColors.accentDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Recent Trip Card
              const TripCard(
                title: 'Bali Getaway 2024',
                dateRange: 'Oct 12 - Oct 20',
                duration: '8 days',
                imageUrl: 'assets/bali_beach.jpg',
                tag: 'Recent Trip',
              ),

              const SizedBox(height: 32),

              // Recommended Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recommended for your crew',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'See all',
                      style: TextStyle(
                        color: AppColors.accentDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Recommendations Carousel
              SizedBox(
                height: 280,
                child: Stack(
                  children: [
                    // ✅ PageView with scrollbar removed
                    ScrollConfiguration(
                      behavior: const _NoGlowScrollBehavior(),
                      child: PageView(
                        controller: _recommendationController,
                        onPageChanged: (index) {
                          setState(() {
                            _currentRecommendation = index;
                          });
                        },
                        children: const [
                          RecommendationCard(
                            title: 'Sunset Beach Bars',
                            subtitle: 'Matched to your past evening hangouts.',
                            location: 'Bali',
                            likes: '4 friends liked this',
                            imageUrl: 'assets/beach_bars.jpg',
                            tag: 'Wandercrew',
                          ),
                          RecommendationCard(
                            title: 'Night Markets',
                            subtitle: 'Based on your frequent late-night stops',
                            location: 'Taiwan',
                            likes: '18 saved spots',
                            imageUrl: 'assets/night_market.jpg',
                          ),
                          RecommendationCard(
                            title: 'Historic Temples',
                            subtitle: 'You loved cultural experiences',
                            location: 'Kyoto',
                            likes: '12 friends visited',
                            imageUrl: 'assets/temples.jpg',
                          ),
                        ],
                      ),
                    ),
                    // Navigation Arrows
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.chevron_left),
                            color: AppColors.accentDark,
                            onPressed: () {
                              if (_currentRecommendation > 0) {
                                _recommendationController.previousPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.chevron_right),
                            color: AppColors.accentDark,
                            onPressed: () {
                              if (_currentRecommendation < 2) {
                                _recommendationController.nextPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Progress Indicator
              Center(
                child: Container(
                  width: 200,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.progressBackground,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.progressForeground,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}
class _NoGlowScrollBehavior extends ScrollBehavior {
  const _NoGlowScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
      BuildContext context,
      Widget child,
      ScrollableDetails details,
      ) {
    return child; // ✅ Removes the glow/indicator completely
  }

  @override
  Widget buildScrollbar(
      BuildContext context,
      Widget child,
      ScrollableDetails details,
      ) {
    return child; // ✅ Removes scrollbar completely
  }
}
