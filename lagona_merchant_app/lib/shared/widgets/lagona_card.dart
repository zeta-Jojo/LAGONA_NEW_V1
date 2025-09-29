import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';

enum CardVariant { elevated, outlined, filled }

class LagonaCard extends StatefulWidget {
  final Widget child;
  final CardVariant variant;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final bool showShadow;
  final bool isHoverable;

  const LagonaCard({
    super.key,
    required this.child,
    this.variant = CardVariant.elevated,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 12,
    this.showShadow = true,
    this.isHoverable = true,
  });

  @override
  State<LagonaCard> createState() => _LagonaCardState();
}

class _LagonaCardState extends State<LagonaCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _isDisposed = true;
    _animationController.dispose();
    super.dispose();
  }

  void _onHover(bool isHovering) {
    if (!widget.isHoverable || _isDisposed) return;

    if (mounted) {
      setState(() {
        _isHovered = isHovering;
      });
    }

    if (!_isDisposed && _animationController.isAnimating == false) {
      if (isHovering) {
        _animationController.forward().catchError((e) {
          // Silently handle animation errors
        });
      } else {
        _animationController.reverse().catchError((e) {
          // Silently handle animation errors
        });
      }
    }
  }

  Color get _backgroundColor {
    if (widget.backgroundColor != null) return widget.backgroundColor!;
    
    switch (widget.variant) {
      case CardVariant.elevated:
      case CardVariant.outlined:
        return AppTheme.lagonaPureWhite;
      case CardVariant.filled:
        return AppTheme.neutral50;
    }
  }

  Border? get _border {
    switch (widget.variant) {
      case CardVariant.outlined:
        return Border.all(
          color: widget.borderColor ?? AppTheme.neutral200,
          width: 1,
        );
      case CardVariant.elevated:
      case CardVariant.filled:
        return null;
    }
  }

  List<BoxShadow> get _boxShadow {
    if (!widget.showShadow || widget.variant == CardVariant.filled) {
      return [];
    }
    
    if (_isHovered && widget.isHoverable) {
      return AppTheme.lagonaShadowLarge;
    }
    
    return widget.variant == CardVariant.elevated
        ? AppTheme.lagonaShadow
        : [];
  }

  @override
  Widget build(BuildContext context) {
    Widget card = AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.onTap != null && !_isDisposed ? _scaleAnimation.value : 1.0,
          child: Container(
            width: widget.width,
            height: widget.height,
            margin: widget.margin,
            decoration: BoxDecoration(
              color: _backgroundColor,
              borderRadius: BorderRadius.circular(widget.borderRadius.r),
              border: _border,
              boxShadow: _boxShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius.r),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(widget.borderRadius.r),
                  child: Container(
                    padding: widget.padding ?? EdgeInsets.all(16.w),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: card,
    );
  }
}

// Specialized card widgets
class LagonaStatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onTap;
  final bool showTrend;
  final double? trendValue;
  final bool isPositiveTrend;

  const LagonaStatCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.onTap,
    this.showTrend = false,
    this.trendValue,
    this.isPositiveTrend = true,
  });

  @override
  Widget build(BuildContext context) {
    return LagonaCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: (iconColor ?? AppTheme.lagonaPrimaryOrange).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    icon,
                    size: 20.w,
                    color: iconColor ?? AppTheme.lagonaPrimaryOrange,
                  ),
                ),
                SizedBox(width: 12.w),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.neutral600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          if (subtitle != null || showTrend) ...[
            SizedBox(height: 4.h),
            Row(
              children: [
                if (subtitle != null)
                  Expanded(
                    child: Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppTheme.neutral500,
                      ),
                    ),
                  ),
                if (showTrend && trendValue != null) ...[
                  Icon(
                    isPositiveTrend 
                        ? Icons.trending_up 
                        : Icons.trending_down,
                    size: 16.w,
                    color: isPositiveTrend 
                        ? AppTheme.success 
                        : AppTheme.error,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    '${trendValue!.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: isPositiveTrend 
                          ? AppTheme.success 
                          : AppTheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class LagonaActionCard extends StatelessWidget {
  final String title;
  final String? description;
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;
  final String? badge;
  final Color? badgeColor;

  const LagonaActionCard({
    super.key,
    required this.title,
    this.description,
    required this.icon,
    this.iconColor,
    required this.onTap,
    this.badge,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return LagonaCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: AppTheme.lagonaGradient,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  icon,
                  size: 24.w,
                  color: AppTheme.lagonaPureWhite,
                ),
              ),
              const Spacer(),
              if (badge != null)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor ?? AppTheme.error,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 16.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          if (description != null) ...[
            SizedBox(height: 4.h),
            Text(
              description!,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.neutral600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LagonaImageCard extends StatelessWidget {
  final String? imageUrl;
  final IconData? placeholderIcon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final List<Widget>? actions;
  final double imageHeight;

  const LagonaImageCard({
    super.key,
    this.imageUrl,
    this.placeholderIcon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.actions,
    this.imageHeight = 120,
  });

  @override
  Widget build(BuildContext context) {
    return LagonaCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image section
          Container(
            height: imageHeight.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.neutral100,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(12.r),
              ),
            ),
            child: imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(12.r),
                    ),
                    child: Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder();
                      },
                    ),
                  )
                : _buildPlaceholder(),
          ),
          
          // Content section
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppTheme.neutral600,
                    ),
                  ),
                ],
                if (actions != null) ...[
                  SizedBox(height: 12.h),
                  Row(
                    children: actions!,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppTheme.neutral100,
      child: Icon(
        placeholderIcon ?? Icons.image_outlined,
        size: 48.w,
        color: AppTheme.neutral400,
      ),
    );
  }
}