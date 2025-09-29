import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../onboarding/screens/onboarding_screen.dart';
import '../../auth/screens/login_screen.dart';
import '../../business_hub/screens/home_screen_container.dart';
import '../widgets/lagona_logo_animation.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
      ),
    );

    _animationController.forward();
  }

  Future<void> _initializeApp() async {
    print('🚀 [SPLASH_SCREEN] Starting app initialization...');

    try {
      // Wait for minimum splash duration and auth initialization in parallel
      await Future.wait([
        Future.delayed(const Duration(milliseconds: 2000)),
        _waitForAuthInitialization(),
      ]);

      print('✅ [SPLASH_SCREEN] App initialization completed');
    } catch (error) {
      print('💥 [SPLASH_SCREEN] Error during initialization: $error');

      // Handle initialization error - default to onboarding flow
      if (mounted) {
        context.showError('Failed to initialize app');
        _navigateToOnboarding();
      }
    }
  }

  Future<void> _waitForAuthInitialization() async {
    print('⏳ [SPLASH_SCREEN] Waiting for auth initialization...');

    // Wait up to 5 seconds for auth to finish loading (reduced from 10)
    const maxWaitTime = Duration(seconds: 5);
    const checkInterval = Duration(milliseconds: 200); // Increased from 100ms
    final startTime = DateTime.now();

    bool lastLoadingState = true;

    while (DateTime.now().difference(startTime) < maxWaitTime) {
      if (!mounted) return;

      final authState = ref.read(authNotifierProvider);

      // Only log when state changes
      if (authState.isLoading != lastLoadingState) {
        print(
          '🔄 [SPLASH_SCREEN] Auth state changed - Loading: ${authState.isLoading}',
        );
        lastLoadingState = authState.isLoading;
      }

      // If auth is no longer loading, we can make navigation decision
      if (!authState.isLoading) {
        print('✅ [SPLASH_SCREEN] Auth ready, navigating...');
        _handleNavigation();
        return;
      }

      await Future.delayed(checkInterval);
    }

    // Timeout - just navigate based on current state
    print(
      '⚠️ [SPLASH_SCREEN] Auth initialization timeout, using current state',
    );
    _handleNavigation();
  }

  void _handleNavigation() {
    print('🚀 [SPLASH_SCREEN] Starting navigation logic');

    try {
      // Get current auth state - should be ready from stream-based initialization
      final authState = ref.read(authNotifierProvider);
      print(
        '📊 [SPLASH_SCREEN] Auth state - Authenticated: ${authState.isAuthenticated}, User: ${authState.user?.email ?? 'none'}',
      );

      if (!mounted) return;

      if (authState.isAuthenticated && authState.user != null) {
        print(
          '✅ [SPLASH_SCREEN] User authenticated - navigating to HomeScreenContainer',
        );
        _navigateToHome();
      } else {
        print(
          '❌ [SPLASH_SCREEN] User not authenticated - navigating to onboarding flow',
        );
        _navigateToOnboarding();
      }
    } catch (e) {
      print('💥 [SPLASH_SCREEN] Error in navigation logic: $e');
      // Fallback to onboarding on error
      if (mounted) {
        _navigateToOnboarding();
      }
    }
  }

  void _navigateToOnboarding() {
    if (mounted) {
      print('🎯 [SPLASH_SCREEN] Executing navigation to Onboarding Screen');
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const OnboardingScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } else {
      print(
        '⚠️ [SPLASH_SCREEN] Cannot navigate to onboarding - widget not mounted',
      );
    }
  }

  void _navigateToLogin() {
    if (mounted) {
      print('🎯 [SPLASH_SCREEN] Executing navigation to Login Screen');
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } else {
      print('⚠️ [SPLASH_SCREEN] Cannot navigate to login - widget not mounted');
    }
  }

  void _navigateToHome() {
    if (mounted) {
      print('🎯 [SPLASH_SCREEN] Executing navigation to HomeScreenContainer');
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeScreenContainer(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } else {
      print('⚠️ [SPLASH_SCREEN] Cannot navigate to home - widget not mounted');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lagonaPureWhite,
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppTheme.lagonaPureWhite, Color(0xFFFFFDF8)],
            stops: [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background decoration
              Positioned.fill(
                child: CustomPaint(painter: SplashBackgroundPainter()),
              ),

              // Main content
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo with animation
                    AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: FadeTransition(
                            opacity: _fadeAnimation,
                            child: const LagonaLogoAnimation(),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 32.h),

                    // App name and tagline
                    AnimatedBuilder(
                      animation: _fadeAnimation,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _fadeAnimation.value,
                          child: Column(
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) => AppTheme
                                    .lagonaGradient
                                    .createShader(bounds),
                                child: Text(
                                  AppConstants.appName,
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.lagonaPureWhite,
                                    letterSpacing: -0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                AppConstants.appDescription,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.neutral600,
                                  letterSpacing: 0.2,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Loading indicator at bottom
              Positioned(
                left: 0,
                right: 0,
                bottom: 80.h,
                child: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Center(
                        child: Column(
                          children: [
                            SizedBox(
                              width: 32.w,
                              height: 32.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppTheme.lagonaPrimaryOrange,
                                ),
                              ),
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              'Initializing...',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.neutral500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Version info
              Positioned(
                left: 0,
                right: 0,
                bottom: 16.h,
                child: AnimatedBuilder(
                  animation: _fadeAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value * 0.6,
                      child: Text(
                        'Version ${AppConstants.appVersion}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppTheme.neutral400,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom painter for splash background decoration
class SplashBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.3, -0.5),
        radius: 1.5,
        colors: [
          AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.05),
          AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.02),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Draw subtle gradient circles
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.2),
      size.width * 0.4,
      paint,
    );

    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.7),
      size.width * 0.3,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
