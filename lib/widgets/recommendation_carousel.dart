import 'package:flutter/material.dart';
import 'recommendation_card.dart';

class RecommendationCarousel extends StatefulWidget {
  const RecommendationCarousel({super.key});

  @override
  State<RecommendationCarousel> createState() => _RecommendationCarouselState();
}

class _RecommendationCarouselState extends State<RecommendationCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.75);

  int currentIndex = 0;

  final List<Map<String, String>> recommendations = [
    {
      "title": "Sunset Beach",
      "subtitle": "Best golden hour spot",
      "location": "Goa",
      "likes": "Saved by 12 friends",
      "imageUrl": "",
      "tag": "Popular",
    },
    {
      "title": "Night Market",
      "subtitle": "Street food + vibes",
      "location": "Bangkok",
      "likes": "Bookmarked 20 times",
      "imageUrl": "",
      "tag": "Trending",
    },
    {
      "title": "Mountain Escape",
      "subtitle": "Peaceful cabins",
      "location": "Manali",
      "likes": "Saved by 8 friends",
      "imageUrl": "",
      "tag": "Hidden Gem",
    },
  ];

  void _goToNext() {
    if (currentIndex < recommendations.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPrevious() {
    if (currentIndex > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Row(
        children: [
          // ✅ Left Arrow
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: _goToPrevious,
          ),

          // ✅ PageView (no scrollbar, snaps to center)
          Expanded(
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                scrollbars: false, // ✅ disables thumb indicator
              ),
              child: PageView.builder(
                controller: _controller,
                physics: const PageScrollPhysics(),
                itemCount: recommendations.length,
                onPageChanged: (index) {
                  setState(() => currentIndex = index);
                },
                itemBuilder: (context, index) {
                  final item = recommendations[index];

                  return AnimatedScale(
                    scale: index == currentIndex ? 1.0 : 0.92,
                    duration: const Duration(milliseconds: 300),
                    child: RecommendationCard(
                      title: item["title"]!,
                      subtitle: item["subtitle"]!,
                      location: item["location"]!,
                      likes: item["likes"]!,
                      imageUrl: item["imageUrl"]!,
                      tag: item["tag"],
                    ),
                  );
                },
              ),
            ),
          ),

          // ✅ Right Arrow
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: _goToNext,
          ),
        ],
      ),
    );
  }
}
