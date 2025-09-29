import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_colors.dart';
import 'role_selection_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int currentPage = 0;
  

  final List<OnboardingData> onboardingData = [
    OnboardingData(
      imageUrl: 'assets/images/order_from_favorites.jpg',
      title: 'Order from Favorites',
      description: 'Browse hundreds of restaurants, view menus, and order your favorite meals with just a few taps.',
      color: AppColors.customerAccent,
    ),
    OnboardingData(
      imageUrl: 'assets/images/money_delivering.jpg',
      title: 'Earn Money Delivering',
      description: 'Join our fleet of riders and earn money on your schedule. Flexible hours, instant payments.',
      color: AppColors.riderAccent,
    ),
    OnboardingData(
      imageUrl: 'assets/images/grow_your_business.jpg',
      title: 'Grow Your Business',
      description: 'Expand your restaurant business by joining our platform and reaching thousands of hungry customers.',
      color: AppColors.merchantAccent,
    ),
    OnboardingData(
      imageUrl: 'assets/images/choose_your_role.jpg',
      title: 'Choose Your Role',
      description: 'Select whether you want to order food, deliver orders, or partner with us as a merchant.',
      color: AppColors.primaryOrange,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (currentPage < onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _goToRoleSelection();
    }
  }

  void _goToRoleSelection() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const RoleSelectionScreen(),
      ),
    );
  }

  void _skipOnboarding() {
    _goToRoleSelection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Full-screen page content
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                currentPage = index;
              });
            },
            itemCount: onboardingData.length,
            itemBuilder: (context, index) {
              final data = onboardingData[index];
              return OnboardingPage(data: data);
            },
          ),
          
          // Top-right skip button (like reference)
          Positioned(
            top: 40.h,
            right: 16.w,
            child: GestureDetector(
              onTap: _skipOnboarding,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'Skip',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
          
          // Page counter
          Positioned(
            top: 40.h,
            left: 16.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                '${currentPage + 1}/${onboardingData.length}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          
          // Bottom indicators and button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Page indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        onboardingData.length,
                        (index) => Container(
                          width: 8.w,
                          height: 8.h,
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: currentPage == index 
                                ? AppColors.primaryOrange 
                                : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                    
                    // Next button - exactly like reference
                    Container(
                      width: double.infinity,
                      height: 50.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25.r),
                        color: AppColors.primaryOrange,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(25.r),
                          onTap: _nextPage,
                          child: Center(
                            child: Text(
                              'Next',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPage extends StatelessWidget {
  final OnboardingData data;

  const OnboardingPage({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final whiteContainerHeight = screenHeight * 0.32; // ~32% of screen height
    
    return Stack(
      children: [
        // Image in top portion (not full screen)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: screenHeight - whiteContainerHeight + 30, // Overlap slightly with white container
          child: Image.asset(
            data.imageUrl,
            fit: BoxFit.cover,
          ),
        ),
        
        // White bottom container
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: whiteContainerHeight,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24.r),
                topRight: Radius.circular(24.r),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10.r,
                  offset: Offset(0, -3.h),
                ),
              ],
            ),
            padding: EdgeInsets.fromLTRB(24.w, 30.h, 24.w, 24.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title with gradient
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                  child: Text(
                    data.title,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                
                // Description
                Text(
                  data.description,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 3,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
                
                Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ],
    );
  }
}


class OnboardingData {
  final String imageUrl;
  final String title;
  final String description;
  final Color color;

  OnboardingData({
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.color,
  });
}