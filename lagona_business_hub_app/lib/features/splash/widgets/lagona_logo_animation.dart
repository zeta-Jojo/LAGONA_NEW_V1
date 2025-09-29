import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/lagona_logo.dart';

class LagonaLogoAnimation extends StatefulWidget {
  final double size;

  const LagonaLogoAnimation({
    super.key,
    this.size = 120,
  });

  @override
  State<LagonaLogoAnimation> createState() => _LagonaLogoAnimationState();
}

class _LagonaLogoAnimationState extends State<LagonaLogoAnimation>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotateController;
  late AnimationController _shimmerController;
  
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotateController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    // Pulse animation for the main logo
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.08,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Rotation animation for the outer ring
    _rotateController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotateController,
      curve: Curves.linear,
    ));

    // Shimmer effect for the logo text
    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _shimmerAnimation = Tween<double>(
      begin: -2.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
  }

  void _startAnimations() {
    // Start pulse animation with repeat
    _pulseController.repeat(reverse: true);
    
    // Start rotation animation with repeat
    _rotateController.repeat();
    
    // Start shimmer animation
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _shimmerController.forward();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size.w,
      height: widget.size.w,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer rotating ring
          AnimatedBuilder(
            animation: _rotateAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotateAnimation.value * 2 * 3.14159,
                child: Container(
                  width: widget.size.w,
                  height: widget.size.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.3),
                      width: 2.w,
                    ),
                  ),
                  child: CustomPaint(
                    painter: RingPainter(),
                  ),
                ),
              );
            },
          ),
          
          // LAGONA Logo with animation
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Glow effect behind logo
                    Container(
                      width: (widget.size * 0.8).w,
                      height: (widget.size * 0.8).w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.4),
                            blurRadius: 25.w,
                            spreadRadius: 8.w,
                          ),
                        ],
                      ),
                    ),
                    // Main LAGONA logo with shimmer overlay
                    AnimatedBuilder(
                      animation: _shimmerAnimation,
                      builder: (context, child) {
                        return ShaderMask(
                          shaderCallback: (bounds) {
                            return LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.transparent,
                                Colors.white.withValues(alpha: 0.4),
                                Colors.transparent,
                              ],
                              stops: [
                                (_shimmerAnimation.value - 0.2).clamp(0.0, 1.0),
                                _shimmerAnimation.value.clamp(0.0, 1.0),
                                (_shimmerAnimation.value + 0.2).clamp(0.0, 1.0),
                              ],
                            ).createShader(bounds);
                          },
                          blendMode: BlendMode.srcATop,
                          child: SizedBox(
                            width: (widget.size * 0.75).w,
                            height: (widget.size * 0.75).w,
                            child: LagonaLogo(
                              size: LogoSize.large,
                              variant: LogoVariant.withBackground,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          
          // Small orbiting dots
          ...List.generate(3, (index) {
            return AnimatedBuilder(
              animation: _rotateController,
              builder: (context, child) {
                final angle = (_rotateController.value * 2 * 3.14159) + 
                             (index * 2 * 3.14159 / 3);
                final radius = (widget.size * 0.45).w;
                
                return Transform.translate(
                  offset: Offset(
                    radius * (0.5 + index * 0.1) * 
                        math.cos(angle * (index + 1) * 0.3),
                    radius * (0.5 + index * 0.1) * 
                        math.sin(angle * (index + 1) * 0.3),
                  ),
                  child: Container(
                    width: (4 + index * 2).w,
                    height: (4 + index * 2).w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index % 2 == 0
                          ? AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.8)
                          : AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.8),
                      boxShadow: [
                        BoxShadow(
                          color: (index % 2 == 0
                              ? AppTheme.lagonaPrimaryOrange
                              : AppTheme.lagonaPrimaryYellow).withValues(alpha: 0.5),
                          blurRadius: 6.w,
                          spreadRadius: 1.w,
                        ),
                      ],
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
}

// Custom painter for the decorative ring
class RingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..shader = AppTheme.lagonaGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw gradient arc segments
    const segments = 6;
    const gapAngle = 0.3;
    const segmentAngle = (2 * 3.14159 - segments * gapAngle) / segments;

    for (int i = 0; i < segments; i++) {
      final startAngle = i * (segmentAngle + gapAngle);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 10),
        startAngle,
        segmentAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Simplified logo widget for use in other parts of the app
class LagonaLogoSimple extends StatelessWidget {
  final double size;
  final Color? color;

  const LagonaLogoSimple({
    super.key,
    this.size = 40,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: color != null 
            ? null 
            : AppTheme.lagonaGradient,
        color: color,
        boxShadow: color == null ? AppTheme.lagonaShadow : null,
      ),
      child: Center(
        child: Text(
          'L',
          style: TextStyle(
            fontSize: (size * 0.5).sp,
            fontWeight: FontWeight.w800,
            color: color != null 
                ? AppTheme.lagonaPureWhite 
                : AppTheme.lagonaPureWhite,
            fontFamily: 'Inter',
            letterSpacing: -1,
          ),
        ),
      ),
    );
  }
}