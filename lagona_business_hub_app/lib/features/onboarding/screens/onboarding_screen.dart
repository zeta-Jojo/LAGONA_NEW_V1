import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../widgets/onboarding_page.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLastPage = false;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'Welcome to LAGONA\nBusiness Hub',
      description: 'Manage your territory, loading stations, and merchants with ease. Take control of your municipality\'s delivery ecosystem.',
      imagePath: 'assets/images/onboarding_1.png',
      gradientColors: [
        AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
        AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.1),
      ],
    ),
    OnboardingPageData(
      title: 'Territory\nManagement',
      description: 'Define and manage your geographic territory. Monitor all merchants and delivery operations within your municipality boundaries.',
      imagePath: 'assets/images/onboarding_2.png',
      gradientColors: [
        AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.1),
        AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
      ],
    ),
    OnboardingPageData(
      title: 'Loading Station\nControl',
      description: 'Create and oversee loading stations in your area. Generate QR codes and manage station operations seamlessly.',
      imagePath: 'assets/images/onboarding_3.png',
      gradientColors: [
        AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
        AppTheme.success.withValues(alpha: 0.1),
      ],
    ),
    OnboardingPageData(
      title: 'Earn Commission\n& Bonuses',
      description: 'Receive 50% commission on all deliveries in your territory. Plus, enjoy exclusive top-up bonuses for your loading stations.',
      imagePath: 'assets/images/onboarding_4.png',
      gradientColors: [
        AppTheme.success.withValues(alpha: 0.1),
        AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.1),
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
      _isLastPage = page == _pages.length - 1;
    });
  }

  void _nextPage() {
    if (_isLastPage) {
      _completeOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  Future<void> _completeOnboarding() async {
    try {
      // Mark onboarding as completed
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.keyOnboardingCompleted, true);
      
      // Navigate to login screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const LoginScreen(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                )),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        context.showError('Failed to complete onboarding: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lagonaPureWhite,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [
            // Header with skip button
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 24.w,
                vertical: 16.h,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Logo
                  Row(
                    children: [
                      const LagonaLogoSmall(
                        variant: LogoVariant.withBackground,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'LAGONA',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                    ],
                  ),
                  
                  // Skip button
                  if (!_isLastPage)
                    LagonaTextButton(
                      text: 'Skip',
                      onPressed: _skipOnboarding,
                      size: ButtonSize.small,
                    ),
                ],
              ),
            ),
            
            // Page indicator
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Row(
                children: List.generate(_pages.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: EdgeInsets.only(right: 8.w),
                    width: _currentPage == index ? 24.w : 8.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2.r),
                      color: _currentPage == index
                          ? AppTheme.lagonaPrimaryOrange
                          : AppTheme.neutral300,
                    ),
                  );
                }),
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return OnboardingPage(data: _pages[index]);
                },
              ),
            ),
            
            // Bottom navigation
            Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                children: [
                  // Main action button
                  SizedBox(
                    width: double.infinity,
                    child: LagonaPrimaryButton(
                      text: _isLastPage ? 'Get Started' : 'Continue',
                      onPressed: _nextPage,
                      size: ButtonSize.large,
                      trailingIcon: _isLastPage 
                          ? Icons.check_circle_outline
                          : Icons.arrow_forward,
                    ),
                  ),
                  
                  if (!_isLastPage && _currentPage > 0) ...[
                    SizedBox(height: 12.h),
                    
                    // Previous button
                    SizedBox(
                      width: double.infinity,
                      child: LagonaOutlinedButton(
                        text: 'Previous',
                        onPressed: _currentPage > 0
                            ? () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                        size: ButtonSize.large,
                        leadingIcon: Icons.arrow_back,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data model for onboarding pages
class OnboardingPageData {
  final String title;
  final String description;
  final String imagePath;
  final List<Color> gradientColors;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.imagePath,
    required this.gradientColors,
  });
}