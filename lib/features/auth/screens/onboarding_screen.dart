import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_typography.dart';
import '../../../shared/widgets/wc_button.dart';

// Slide data model
class _OnboardingSlide {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> gradientColors;

  const _OnboardingSlide({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradientColors,
  });
}

const List<_OnboardingSlide> _slides = [
  _OnboardingSlide(
    emoji: '✈️',
    title: 'Plan Together',
    subtitle:
        'Coordinate trips, build itineraries, and collaborate in real-time with your crew.',
    gradientColors: [Color(0xFFE07B39), Color(0xFF5A3D21)],
  ),
  _OnboardingSlide(
    emoji: '📸',
    title: 'Share Memories',
    subtitle:
        'Capture moments, react to photos, and build a shared memory capsule forever.',
    gradientColors: [Color(0xFFAB7A44), Color(0xFF2D1B11)],
  ),
  _OnboardingSlide(
    emoji: '💰',
    title: 'Split Fairly',
    subtitle:
        'Track expenses, auto-calculate who owes what, and settle up in one tap.',
    gradientColors: [Color(0xFF7D5A44), Color(0xFF4A342A)],
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _gradientController;
  late Animation<double> _gradientAnimation;

  @override
  void initState() {
    super.initState();
    _gradientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _gradientAnimation = CurvedAnimation(
      parent: _gradientController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _gradientController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() => _currentPage = page);
    _gradientController.forward(from: 0);
  }

  void _navigateToLogin() => context.go('/auth/login');

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final slide = _slides[_currentPage];

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: slide.gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background decorative circles
              Positioned(
                top: -60,
                right: -60,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: -80,
                left: -40,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.05),
                  ),
                ),
              ),

              // Skip button
              if (_currentPage < 2)
                Positioned(
                  top: AppSizes.sm,
                  right: AppSizes.pagePadding,
                  child: TextButton(
                    onPressed: _navigateToLogin,
                    child: Text(
                      'Skip',
                      style: AppTypography.labelLg.copyWith(
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms),
                ),

              // PageView
              PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(
                    slide: _slides[index],
                    screenHeight: size.height,
                  );
                },
              ),

              // Bottom controls
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSizes.xxl,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.pagePadding,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Dot indicators
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _slides.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: i == _currentPage ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _currentPage
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSizes.lg),

                      // Get Started button on last slide
                      if (_currentPage == 2)
                        WCButton(
                          label: 'Get Started',
                          onPressed: _navigateToLogin,
                          variant: WCButtonVariant.primary,
                        )
                            .animate()
                            .fadeIn(duration: 400.ms)
                            .slideY(begin: 0.3, end: 0)
                      else
                        // Next arrow button
                        GestureDetector(
                          onTap: () {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          },
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.2),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.5),
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 300.ms)
                            .scale(begin: const Offset(0.85, 0.85)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingSlide slide;
  final double screenHeight;

  const _OnboardingPage({
    required this.slide,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: screenHeight * 0.08),

          // Large emoji
          Text(
            slide.emoji,
            style: const TextStyle(fontSize: 100),
          )
              .animate()
              .fadeIn(duration: 500.ms, delay: 100.ms)
              .scale(
                begin: const Offset(0.6, 0.6),
                end: const Offset(1.0, 1.0),
                curve: Curves.elasticOut,
                duration: 700.ms,
                delay: 100.ms,
              ),

          const SizedBox(height: AppSizes.xl),

          // Title
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: AppTypography.displayMd.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          )
              .animate()
              .fadeIn(duration: 500.ms, delay: 200.ms)
              .slideY(begin: 0.3, end: 0, delay: 200.ms),

          const SizedBox(height: AppSizes.md),

          // Subtitle
          Text(
            slide.subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLg.copyWith(
              color: Colors.white.withOpacity(0.8),
              height: 1.6,
            ),
          )
              .animate()
              .fadeIn(duration: 500.ms, delay: 300.ms)
              .slideY(begin: 0.3, end: 0, delay: 300.ms),

          // Spacer for bottom controls
          SizedBox(height: screenHeight * 0.28),
        ],
      ),
    );
  }
}
