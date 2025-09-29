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
    // Create different illustrations based on the content
    if (data.title.contains('Welcome')) {
      return _buildWelcomeIllustration();
    } else if (data.title.contains('Territory')) {
      return _buildTerritoryIllustration();
    } else if (data.title.contains('Loading Station')) {
      return _buildLoadingStationIllustration();
    } else if (data.title.contains('Commission')) {
      return _buildCommissionIllustration();
    }
    
    return _buildDefaultIllustration();
  }

  Widget _buildWelcomeIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Central hub icon
        Container(
          width: 100.w,
          height: 100.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.lagonaGradient,
            boxShadow: AppTheme.lagonaShadowLarge,
          ),
          child: Icon(
            Icons.business,
            size: 48.w,
            color: AppTheme.lagonaPureWhite,
          ),
        ),
        
        // Orbiting elements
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
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: [
                      AppTheme.success,
                      AppTheme.warning,
                      AppTheme.info,
                    ][index % 3].withValues(alpha: 0.8),
                  ),
                  child: Icon(
                    [
                      Icons.store,
                      Icons.local_shipping,
                      Icons.person,
                    ][index % 3],
                    size: 12.w,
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

  Widget _buildTerritoryIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Map background
        Container(
          width: 160.w,
          height: 120.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            color: AppTheme.neutral100,
            border: Border.all(
              color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: CustomPaint(
            painter: MapPainter(),
          ),
        ),
        
        // Location pins
        Positioned(
          top: 30.h,
          left: 40.w,
          child: _buildLocationPin(AppTheme.success),
        ),
        Positioned(
          top: 60.h,
          right: 50.w,
          child: _buildLocationPin(AppTheme.lagonaPrimaryOrange),
        ),
        Positioned(
          bottom: 40.h,
          left: 60.w,
          child: _buildLocationPin(AppTheme.warning),
        ),
      ],
    );
  }

  Widget _buildLoadingStationIllustration() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // QR Code
        Container(
          width: 80.w,
          height: 80.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            color: AppTheme.lagonaPureWhite,
            boxShadow: AppTheme.lagonaShadow,
          ),
          child: CustomPaint(
            painter: QRCodePainter(),
          ),
        ),
        
        SizedBox(height: 20.h),
        
        // Loading station buildings
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildBuilding(60.w, AppTheme.lagonaPrimaryOrange),
            SizedBox(width: 12.w),
            _buildBuilding(80.w, AppTheme.lagonaPrimaryYellow),
            SizedBox(width: 12.w),
            _buildBuilding(70.w, AppTheme.success),
          ],
        ),
      ],
    );
  }

  Widget _buildCommissionIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Central money icon
        Container(
          width: 80.w,
          height: 80.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.success,
            boxShadow: AppTheme.lagonaShadow,
          ),
          child: Icon(
            Icons.monetization_on,
            size: 40.w,
            color: AppTheme.lagonaPureWhite,
          ),
        ),
        
        // Percentage indicators
        ...[
          {'percentage': '50%', 'angle': 0.0, 'color': AppTheme.lagonaPrimaryOrange},
          {'percentage': '20%', 'angle': 2.1, 'color': AppTheme.warning},
          {'percentage': '18%', 'angle': 4.2, 'color': AppTheme.info},
        ].map((data) {
          return Transform.rotate(
            angle: data['angle'] as double,
            child: Transform.translate(
              offset: Offset(0, -100.h),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: data['color'] as Color,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  data['percentage'] as String,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaPureWhite,
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDefaultIllustration() {
    return Icon(
      Icons.business_center,
      size: 120.w,
      color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.6),
    );
  }

  Widget _buildLocationPin(Color color) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: AppTheme.lagonaPureWhite,
          width: 2,
        ),
      ),
    );
  }

  Widget _buildBuilding(double height, Color color) {
    return Container(
      width: 24.w,
      height: height,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.8),
        borderRadius: BorderRadius.vertical(top: Radius.circular(4.r)),
      ),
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

class MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.neutral300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw simple map lines
    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.3);
    path.lineTo(size.width * 0.8, size.height * 0.3);
    path.lineTo(size.width * 0.7, size.height * 0.7);
    path.lineTo(size.width * 0.3, size.height * 0.8);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class QRCodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.lagonaDeepBlack
      ..style = PaintingStyle.fill;

    const gridSize = 8;
    final cellSize = size.width / gridSize;
    
    // Simple QR-like pattern
    final pattern = [
      [1, 1, 1, 0, 0, 1, 1, 1],
      [1, 0, 1, 0, 1, 1, 0, 1],
      [1, 1, 1, 1, 0, 1, 1, 1],
      [0, 0, 0, 1, 1, 0, 0, 0],
      [1, 1, 0, 0, 1, 0, 1, 1],
      [1, 0, 1, 1, 0, 1, 0, 1],
      [1, 1, 1, 0, 1, 1, 1, 1],
      [0, 0, 0, 1, 0, 0, 0, 0],
    ];

    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        if (pattern[row][col] == 1) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * cellSize,
              row * cellSize,
              cellSize,
              cellSize,
            ),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}