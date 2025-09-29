import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../screens/onboarding_screen.dart';

class OnboardingPage extends StatefulWidget {
  final OnboardingPageData data;

  const OnboardingPage({
    super.key,
    required this.data,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
    ));
  }

  void _startAnimations() {
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          // Illustration area
          Expanded(
            flex: 3,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.data.gradientColors,
                      ),
                      borderRadius: BorderRadius.circular(24.r),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background pattern
                        Positioned.fill(
                          child: CustomPaint(
                            painter: PatternPainter(
                              color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.05),
                            ),
                          ),
                        ),
                        
                        // Main illustration
                        _buildIllustration(widget.data),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          SizedBox(height: 40.h),
          
          // Content area
          Expanded(
            flex: 2,
            child: AnimatedBuilder(
              animation: _slideAnimation,
              builder: (context, child) {
                return SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        // Title
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppTheme.lagonaGradient.createShader(bounds),
                          child: Text(
                            widget.data.title,
                            style: TextStyle(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              color: AppTheme.lagonaPureWhite,
                              letterSpacing: -0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        
                        SizedBox(height: 16.h),
                        
                        // Description
                        Text(
                          widget.data.description,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            height: 1.5,
                            color: AppTheme.neutral600,
                            letterSpacing: 0.1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration(OnboardingPageData data) {
    // Create different illustrations based on the content - Merchant specific
    if (data.title.contains('Merchant Partner')) {
      return _buildMerchantWelcomeIllustration();
    } else if (data.title.contains('Menu & Orders')) {
      return _buildMenuOrdersIllustration();
    } else if (data.title.contains('Delivery Network')) {
      return _buildDeliveryNetworkIllustration();
    } else if (data.title.contains('Grow Your')) {
      return _buildGrowBusinessIllustration();
    }

    return _buildDefaultIllustration();
  }

  Widget _buildMerchantWelcomeIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Central restaurant icon
        Container(
          width: 100.w,
          height: 100.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.lagonaGradient,
            boxShadow: AppTheme.lagonaShadowLarge,
          ),
          child: Icon(
            Icons.restaurant,
            size: 48.w,
            color: AppTheme.lagonaPureWhite,
          ),
        ),

        // Orbiting food items
        ...List.generate(6, (index) {
          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              final angle = (_animationController.value * 2 * 3.14159) +
                           (index * 2 * 3.14159 / 6);
              final radius = 80.w;

              return Transform.translate(
                offset: Offset(
                  radius * math.cos(angle + index * 0.5),
                  radius * math.sin(angle + index * 0.5),
                ),
                child: Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: [
                      AppTheme.lagonaPrimaryOrange,
                      AppTheme.lagonaPrimaryYellow,
                      AppTheme.success,
                    ][index % 3].withValues(alpha: 0.9),
                  ),
                  child: Icon(
                    [
                      Icons.lunch_dining,  // Burger
                      Icons.local_pizza,   // Pizza
                      Icons.coffee,         // Coffee
                      Icons.icecream,       // Dessert
                      Icons.ramen_dining,   // Noodles
                      Icons.local_drink,    // Drinks
                    ][index % 6],
                    size: 16.w,
                    color: AppTheme.lagonaPureWhite,
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildMenuOrdersIllustration() {
    return SizedBox(
      width: 200.w,
      height: 160.w,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Menu book/tablet
          Container(
            width: 120.w,
            height: 90.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.lagonaPrimaryOrange,
                  AppTheme.lagonaPrimaryYellow,
                ],
              ),
              boxShadow: AppTheme.lagonaShadowLarge,
            ),
            child: Icon(
              Icons.menu_book,
              size: 48.w,
              color: AppTheme.lagonaPureWhite,
            ),
          ),

          // Order notification badges
          Positioned(
            top: 0,
            right: 20.w,
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: AppTheme.error,
                shape: BoxShape.circle,
                boxShadow: AppTheme.lagonaShadow,
              ),
              child: Text(
                '3',
                style: TextStyle(
                  color: AppTheme.lagonaPureWhite,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Floating menu categories
          ...List.generate(4, (index) {
            final icons = [
              Icons.fastfood,
              Icons.local_drink,
              Icons.cake,
              Icons.soup_kitchen,
            ];
            final positions = [
              Offset(-45.w, -30.h),
              Offset(45.w, -30.h),
              Offset(-45.w, 30.h),
              Offset(45.w, 30.h),
            ];

            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.translate(
                  offset: positions[index] * (0.9 + 0.1 * math.sin(_animationController.value * 2 * 3.14159)),
                  child: Container(
                    width: 32.w,
                    height: 32.w,
                    decoration: BoxDecoration(
                      color: AppTheme.lagonaPureWhite,
                      shape: BoxShape.circle,
                      boxShadow: AppTheme.lagonaShadow,
                    ),
                    child: Icon(
                      icons[index],
                      size: 18.w,
                      color: AppTheme.lagonaPrimaryOrange,
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDeliveryNetworkIllustration() {
    return SizedBox(
      width: 180.w,
      height: 180.w,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Central merchant location
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.lagonaPrimaryOrange,
              boxShadow: AppTheme.lagonaShadowLarge,
            ),
            child: Icon(
              Icons.store,
              size: 30.w,
              color: AppTheme.lagonaPureWhite,
            ),
          ),

          // Network connections (delivery routes)
          ...List.generate(3, (index) {
            final angles = [0.0, 2.1, 4.2];
            final radius = 70.w;

            return Transform.rotate(
              angle: angles[index],
              child: Container(
                width: 2.w,
                height: radius,
                margin: EdgeInsets.only(bottom: radius / 2),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.3),
                      AppTheme.lagonaPrimaryOrange,
                    ],
                  ),
                ),
              ),
            );
          }),

          // Delivery riders at endpoints
          ...List.generate(3, (index) {
            final angles = [0.0, 2.1, 4.2];
            final radius = 70.w;

            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                final offset = Offset(
                  radius * math.cos(angles[index] - 1.57),
                  radius * math.sin(angles[index] - 1.57),
                );

                return Transform.translate(
                  offset: offset * (0.9 + 0.1 * math.sin(_animationController.value * 2 * 3.14159)),
                  child: Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.success,
                      border: Border.all(
                        color: AppTheme.lagonaPureWhite,
                        width: 2.w,
                      ),
                      boxShadow: AppTheme.lagonaShadow,
                    ),
                    child: Icon(
                      Icons.delivery_dining,
                      size: 20.w,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                );
              },
            );
          }),

          // Customer locations (positioned relative to center)
          ...List.generate(3, (index) {
            final angles = [0.7, 2.8, 4.9]; // Different angles from riders
            final radius = 55.w;

            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                final offset = Offset(
                  radius * math.cos(angles[index]),
                  radius * math.sin(angles[index]),
                );

                return Transform.translate(
                  offset: offset,
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.info,
                      boxShadow: AppTheme.lagonaShadow,
                    ),
                    child: Icon(
                      Icons.person_pin,
                      size: 14.w,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGrowBusinessIllustration() {
    return SizedBox(
      width: 200.w,
      height: 140.w,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Growth chart background
          Container(
            width: 120.w,
            height: 80.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: AppTheme.lagonaPureWhite,
              boxShadow: AppTheme.lagonaShadowLarge,
            ),
            child: CustomPaint(
              painter: GrowthChartPainter(),
            ),
          ),

          // 5% Commission badge
          Positioned(
            top: -20.h,
            right: 20.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                gradient: AppTheme.lagonaGradient,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: AppTheme.lagonaShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Only ',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                  Text(
                    '5%',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                  Text(
                    ' Fee',
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Money/revenue icons floating
          ...List.generate(4, (index) {
            final positions = [
              Offset(-40.w, -20.h),
              Offset(40.w, -25.h),
              Offset(-45.w, 25.h),
              Offset(45.w, 15.h),
            ];

            return AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                final yOffset = math.sin(_animationController.value * 2 * 3.14159 + index) * 8.h;

                return Transform.translate(
                  offset: positions[index] + Offset(0, yOffset),
                  child: Container(
                    width: 24.w,
                    height: 24.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.success.withValues(alpha: 0.9),
                      boxShadow: AppTheme.lagonaShadow,
                    ),
                    child: Icon(
                      [
                        Icons.trending_up,
                        Icons.attach_money,
                        Icons.show_chart,
                        Icons.analytics,
                      ][index],
                      size: 14.w,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDefaultIllustration() {
    return Icon(
      Icons.storefront,
      size: 120.w,
      color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.6),
    );
  }

}

// Custom painters for illustrations
class PatternPainter extends CustomPainter {
  final Color color;

  PatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const spacing = 20.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class GrowthChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    // Draw upward trending line
    final path = Path();
    final points = [
      Offset(size.width * 0.1, size.height * 0.8),
      Offset(size.width * 0.3, size.height * 0.7),
      Offset(size.width * 0.5, size.height * 0.5),
      Offset(size.width * 0.7, size.height * 0.4),
      Offset(size.width * 0.9, size.height * 0.2),
    ];

    // Draw gradient line
    paint.shader = LinearGradient(
      colors: [AppTheme.success, AppTheme.lagonaPrimaryOrange],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, paint);

    // Draw points on the line
    paint.style = PaintingStyle.fill;
    paint.shader = null;
    for (final point in points) {
      paint.color = AppTheme.lagonaPrimaryOrange;
      canvas.drawCircle(point, 4, paint);
      paint.color = AppTheme.lagonaPureWhite;
      canvas.drawCircle(point, 2, paint);
    }

    // Draw grid lines
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.5;
    paint.color = AppTheme.neutral300;

    // Horizontal lines
    for (int i = 1; i < 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    // Vertical lines
    for (int i = 1; i < 5; i++) {
      final x = size.width * (i / 5);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

