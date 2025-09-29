import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';

enum LogoVariant { withBackground, transparent, fallback }
enum LogoSize { small, medium, large }

class LagonaLogo extends StatelessWidget {
  final LogoSize size;
  final LogoVariant variant;
  final bool animate;
  final Duration animationDuration;

  const LagonaLogo({
    super.key,
    this.size = LogoSize.medium,
    this.variant = LogoVariant.withBackground,
    this.animate = false,
    this.animationDuration = const Duration(seconds: 2),
  });

  double get _logoSize {
    switch (size) {
      case LogoSize.small:
        return 32.w;
      case LogoSize.medium:
        return 60.w;
      case LogoSize.large:
        return 100.w;
    }
  }

  String get _assetPath {
    switch (variant) {
      case LogoVariant.withBackground:
        return 'assets/logos/logo_withbg.jpeg';
      case LogoVariant.transparent:
        return 'assets/logos/logo_nobg.png';
      case LogoVariant.fallback:
        return ''; // Will use fallback widget
    }
  }

  Widget _buildFallbackLogo() {
    return Container(
      width: _logoSize,
      height: _logoSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.lagonaGradient,
        boxShadow: AppTheme.lagonaShadow,
      ),
      child: Center(
        child: Text(
          'L',
          style: TextStyle(
            fontSize: _logoSize * 0.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.lagonaPureWhite,
          ),
        ),
      ),
    );
  }

  Widget _buildLogoImage() {
    if (variant == LogoVariant.fallback) {
      return _buildFallbackLogo();
    }

    return Container(
      width: _logoSize,
      height: _logoSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.3),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Image.asset(
          _assetPath,
          width: _logoSize,
          height: _logoSize,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to custom logo if image fails to load
            return _buildFallbackLogo();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget logo = _buildLogoImage();

    if (animate) {
      return _AnimatedLogo(
        duration: animationDuration,
        child: logo,
      );
    }

    return logo;
  }
}

class _AnimatedLogo extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const _AnimatedLogo({
    required this.child,
    required this.duration,
  });

  @override
  State<_AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<_AnimatedLogo>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _rotationController = AnimationController(
      duration: Duration(seconds: widget.duration.inSeconds * 3),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.linear,
    ));
  }

  void _startAnimations() {
    _pulseController.repeat(reverse: true);
    _rotationController.repeat();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_pulseController, _rotationController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value * 0.1, // Subtle rotation
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glow effect
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
                // Main logo
                widget.child,
                // Orbiting dots
                ..._buildOrbitingDots(),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildOrbitingDots() {
    return List.generate(3, (index) {
      final radius = 40.0;
      
      return Positioned(
        left: radius * (1 + 0.6 * (_rotationAnimation.value + index / 3)),
        top: radius * (1 + 0.6 * (_rotationAnimation.value + index / 3)),
        child: Transform.translate(
          offset: Offset(
            radius * 0.8 * (1 + 0.3 * (_rotationAnimation.value + index / 3)) * 
              (0.5 + 0.5 * (_pulseAnimation.value - 1) / 0.1),
            radius * 0.8 * (1 + 0.3 * (_rotationAnimation.value + index / 3)) * 
              (0.5 + 0.5 * (_pulseAnimation.value - 1) / 0.1),
          ),
          child: Container(
            width: 4.w,
            height: 4.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: index == 0 
                ? AppTheme.lagonaPrimaryOrange
                : index == 1 
                  ? AppTheme.lagonaPrimaryYellow 
                  : AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.7),
              boxShadow: [
                BoxShadow(
                  color: (index == 0 
                    ? AppTheme.lagonaPrimaryOrange
                    : AppTheme.lagonaPrimaryYellow).withValues(alpha: 0.6),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

// Convenience constructors for common use cases
class LagonaLogoSmall extends LagonaLogo {
  const LagonaLogoSmall({
    super.key,
    super.variant = LogoVariant.withBackground,
    super.animate = false,
  }) : super(size: LogoSize.small);
}

class LagonaLogoMedium extends LagonaLogo {
  const LagonaLogoMedium({
    super.key,
    super.variant = LogoVariant.withBackground,
    super.animate = false,
  }) : super(size: LogoSize.medium);
}

class LagonaLogoLarge extends LagonaLogo {
  const LagonaLogoLarge({
    super.key,
    super.variant = LogoVariant.withBackground,
    super.animate = false,
  }) : super(size: LogoSize.large);
}