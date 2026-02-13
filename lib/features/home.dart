import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../widgets/trip_card.dart';
import '../widgets/recommendation_card.dart';
import 'past_trips.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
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

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "WanderCrew",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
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
              // Upcoming Schedule Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Left Icon
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.02),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.calendar_month,
                        color: AppColors.primary,
                        size: 26,
                      ),
                    ),

                    const SizedBox(width: 14),

                    // Schedule Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Upcoming Schedule",
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            "Swiss Alps Adventure ✈️",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            "Starts in 5 days • Nov 3 - Nov 8",
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Arrow
                    Icon(Icons.chevron_right, color: AppColors.textSecondary),
                  ],
                ),
              ),

              const SizedBox(height: 32),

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
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TripHistoryPage(),
                        ),
                      );
                    },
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
                imageUrl: 'assets/bali.jpg',
                tag: 'Recent Trip',
              ),

              const SizedBox(height: 32),

              // Recommended Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recommended for you',
                    style: TextStyle(
                      fontSize: 22,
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
                            tag: 'WanderCrew',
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
                            imageUrl: 'assets/bali.jpg',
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

              const SizedBox(height: 90),
            ],
          ),
        ),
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
