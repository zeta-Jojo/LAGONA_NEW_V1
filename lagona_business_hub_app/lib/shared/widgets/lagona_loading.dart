import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_theme.dart';

class LagonaLoading extends StatelessWidget {
  final String? message;
  final double size;
  final Color? color;

  const LagonaLoading({
    super.key,
    this.message,
    this.size = 40,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size.w,
          height: size.w,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? AppTheme.lagonaPrimaryOrange,
            ),
          ),
        ),
        if (message != null) ...[
          SizedBox(height: 16.h),
          Text(
            message!,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class LagonaGradientLoading extends StatefulWidget {
  final String? message;
  final double size;

  const LagonaGradientLoading({
    super.key,
    this.message,
    this.size = 40,
  });

  @override
  State<LagonaGradientLoading> createState() => _LagonaGradientLoadingState();
}

class _LagonaGradientLoadingState extends State<LagonaGradientLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size.w,
          height: widget.size.w,
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _animationController.value * 2 * 3.14159,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        AppTheme.lagonaPrimaryOrange,
                        AppTheme.lagonaPrimaryYellow,
                        AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.3),
                        AppTheme.lagonaPrimaryOrange,
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ),
                  ),
                  child: Container(
                    margin: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).scaffoldBackgroundColor,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.message != null) ...[
          SizedBox(height: 16.h),
          Text(
            widget.message!,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class LagonaPageLoading extends StatelessWidget {
  final String message;

  const LagonaPageLoading({
    super.key,
    this.message = 'Loading...',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: LagonaGradientLoading(
          message: message,
          size: 60,
        ),
      ),
    );
  }
}

class LagonaOverlayLoading extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String message;

  const LagonaOverlayLoading({
    super.key,
    required this.child,
    required this.isLoading,
    this.message = 'Loading...',
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black.withValues(alpha: 0.5),
            child: Center(
              child: Container(
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: AppTheme.lagonaPureWhite,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: LagonaGradientLoading(
                  message: message,
                  size: 50,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// Shimmer loading widgets
class LagonaCardShimmer extends StatelessWidget {
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? margin;

  const LagonaCardShimmer({
    super.key,
    this.width,
    this.height,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height ?? 120.h,
      margin: margin ?? EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Shimmer.fromColors(
        baseColor: AppTheme.neutral100,
        highlightColor: AppTheme.neutral200,
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.neutral100,
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
      ),
    );
  }
}

class LagonaListTileShimmer extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const LagonaListTileShimmer({
    super.key,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 8.h,
      ),
      child: Shimmer.fromColors(
        baseColor: AppTheme.neutral100,
        highlightColor: AppTheme.neutral200,
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: AppTheme.neutral100,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 16.w),
            
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Container(
                    height: 16.h,
                    decoration: BoxDecoration(
                      color: AppTheme.neutral100,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  
                  // Subtitle
                  Container(
                    height: 12.h,
                    width: double.infinity * 0.7,
                    decoration: BoxDecoration(
                      color: AppTheme.neutral100,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),
            
            // Action
            Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                color: AppTheme.neutral100,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LagonaStatCardShimmer extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const LagonaStatCardShimmer({
    super.key,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppTheme.neutral200),
      ),
      child: Shimmer.fromColors(
        baseColor: AppTheme.neutral100,
        highlightColor: AppTheme.neutral200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Icon
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppTheme.neutral100,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(width: 12.w),
                
                // Title
                Expanded(
                  child: Container(
                    height: 14.h,
                    decoration: BoxDecoration(
                      color: AppTheme.neutral100,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            
            // Value
            Container(
              height: 24.h,
              width: double.infinity * 0.6,
              decoration: BoxDecoration(
                color: AppTheme.neutral100,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
            SizedBox(height: 8.h),
            
            // Subtitle
            Container(
              height: 12.h,
              width: double.infinity * 0.4,
              decoration: BoxDecoration(
                color: AppTheme.neutral100,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LagonaGridShimmer extends StatelessWidget {
  final int itemCount;
  final int crossAxisCount;

  const LagonaGridShimmer({
    super.key,
    this.itemCount = 6,
    this.crossAxisCount = 2,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.all(16.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => const LagonaCardShimmer(),
    );
  }
}

class LagonaListShimmer extends StatelessWidget {
  final int itemCount;

  const LagonaListShimmer({
    super.key,
    this.itemCount = 10,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      itemCount: itemCount,
      itemBuilder: (context, index) => const LagonaListTileShimmer(),
    );
  }
}