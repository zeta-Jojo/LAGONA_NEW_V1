import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';

enum ButtonSize { small, medium, large }
enum ButtonVariant { primary, secondary, outlined, text }

class LagonaButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonSize size;
  final ButtonVariant variant;
  final bool isLoading;
  final bool isDisabled;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final double? width;
  final EdgeInsetsGeometry? margin;

  const LagonaButton({
    super.key,
    required this.text,
    this.onPressed,
    this.size = ButtonSize.medium,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.leadingIcon,
    this.trailingIcon,
    this.width,
    this.margin,
  });

  @override
  State<LagonaButton> createState() => _LagonaButtonState();
}

class _LagonaButtonState extends State<LagonaButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!widget.isDisabled && !widget.isLoading) {
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _handleTapCancel() {
    _animationController.reverse();
  }

  EdgeInsetsGeometry get _padding {
    switch (widget.size) {
      case ButtonSize.small:
        return EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h);
      case ButtonSize.medium:
        return EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h);
      case ButtonSize.large:
        return EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h);
    }
  }

  double get _fontSize {
    switch (widget.size) {
      case ButtonSize.small:
        return 14.sp;
      case ButtonSize.medium:
        return 16.sp;
      case ButtonSize.large:
        return 18.sp;
    }
  }

  double get _iconSize {
    switch (widget.size) {
      case ButtonSize.small:
        return 16.w;
      case ButtonSize.medium:
        return 18.w;
      case ButtonSize.large:
        return 20.w;
    }
  }

  Color get _backgroundColor {
    if (widget.isDisabled) return AppTheme.neutral300;
    
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppTheme.lagonaPrimaryOrange;
      case ButtonVariant.secondary:
        return AppTheme.neutral100;
      case ButtonVariant.outlined:
      case ButtonVariant.text:
        return Colors.transparent;
    }
  }

  Color get _textColor {
    if (widget.isDisabled) return AppTheme.neutral500;
    
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppTheme.lagonaPureWhite;
      case ButtonVariant.secondary:
        return AppTheme.lagonaDeepBlack;
      case ButtonVariant.outlined:
      case ButtonVariant.text:
        return AppTheme.lagonaPrimaryOrange;
    }
  }

  Border? get _border {
    switch (widget.variant) {
      case ButtonVariant.outlined:
        return Border.all(
          color: widget.isDisabled 
              ? AppTheme.neutral300 
              : AppTheme.lagonaPrimaryOrange,
          width: 2,
        );
      default:
        return null;
    }
  }

  List<BoxShadow> get _boxShadow {
    if (widget.isDisabled || widget.variant == ButtonVariant.text) {
      return [];
    }
    
    return AppTheme.lagonaShadow;
  }

  @override
  Widget build(BuildContext context) {
    final bool isInteractive = !widget.isDisabled && !widget.isLoading;

    Widget buttonChild = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: _iconSize,
            height: _iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(_textColor),
            ),
          ),
          SizedBox(width: 8.w),
        ] else if (widget.leadingIcon != null) ...[
          Icon(
            widget.leadingIcon,
            size: _iconSize,
            color: _textColor,
          ),
          SizedBox(width: 8.w),
        ],
        Flexible(
          child: Text(
            widget.text,
            style: TextStyle(
              fontSize: _fontSize,
              fontWeight: FontWeight.w600,
              color: _textColor,
              letterSpacing: 0.5,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        if (!widget.isLoading && widget.trailingIcon != null) ...[
          SizedBox(width: 8.w),
          Icon(
            widget.trailingIcon,
            size: _iconSize,
            color: _textColor,
          ),
        ],
      ],
    );

    Widget button = AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            width: widget.width,
            padding: _padding,
            decoration: BoxDecoration(
              gradient: widget.variant == ButtonVariant.primary && !widget.isDisabled
                  ? AppTheme.lagonaGradient
                  : null,
              color: widget.variant != ButtonVariant.primary ? _backgroundColor : null,
              borderRadius: BorderRadius.circular(8.r),
              border: _border,
              boxShadow: _boxShadow,
            ),
            child: buttonChild,
          ),
        );
      },
    );

    return Container(
      margin: widget.margin,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: isInteractive ? widget.onPressed : null,
        child: button,
      ),
    );
  }
}

// Convenience constructors for common button types
class LagonaPrimaryButton extends LagonaButton {
  const LagonaPrimaryButton({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isDisabled,
    super.leadingIcon,
    super.trailingIcon,
    super.width,
    super.margin,
  }) : super(variant: ButtonVariant.primary);
}

class LagonaSecondaryButton extends LagonaButton {
  const LagonaSecondaryButton({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isDisabled,
    super.leadingIcon,
    super.trailingIcon,
    super.width,
    super.margin,
  }) : super(variant: ButtonVariant.secondary);
}

class LagonaOutlinedButton extends LagonaButton {
  const LagonaOutlinedButton({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isDisabled,
    super.leadingIcon,
    super.trailingIcon,
    super.width,
    super.margin,
  }) : super(variant: ButtonVariant.outlined);
}

class LagonaTextButton extends LagonaButton {
  const LagonaTextButton({
    super.key,
    required super.text,
    super.onPressed,
    super.size,
    super.isLoading,
    super.isDisabled,
    super.leadingIcon,
    super.trailingIcon,
    super.width,
    super.margin,
  }) : super(variant: ButtonVariant.text);
}