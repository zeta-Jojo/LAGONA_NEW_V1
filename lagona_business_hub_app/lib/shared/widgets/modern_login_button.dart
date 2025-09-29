import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/theme/app_theme.dart';
import '../controllers/validation_controller.dart';

/// Modern login button that responds to validation states
class ModernLoginButton extends StatefulWidget {
  final ValidationController controller;
  final VoidCallback? onPressed;
  final String text;
  final double? width;
  final double? height;

  const ModernLoginButton({
    super.key,
    required this.controller,
    this.onPressed,
    this.text = 'Sign In',
    this.width,
    this.height,
  });

  @override
  State<ModernLoginButton> createState() => _ModernLoginButtonState();
}

class _ModernLoginButtonState extends State<ModernLoginButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getButtonColor(LoginButtonState state) {
    switch (state) {
      case LoginButtonState.disabled:
        return AppTheme.neutral300;
      case LoginButtonState.enabled:
        return AppTheme.lagonaPrimaryOrange;
      case LoginButtonState.loading:
        return AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.8);
    }
  }

  Widget _getButtonContent(LoginButtonState state) {
    switch (state) {
      case LoginButtonState.loading:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 20.w,
              height: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lagonaPureWhite),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              _getLoadingText(),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lagonaPureWhite,
              ),
            ),
          ],
        );
      
      case LoginButtonState.enabled:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getButtonIcon(),
              color: AppTheme.lagonaPureWhite,
              size: 20.w,
            ),
            SizedBox(width: 8.w),
            Text(
              widget.text,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lagonaPureWhite,
              ),
            ),
          ],
        );
      
      case LoginButtonState.disabled:
        return Text(
          'Complete all fields',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.neutral500,
          ),
        );
    }
  }

  String _getLoadingText() {
    if (widget.controller is RegistrationValidationController) {
      return 'Creating Account...';
    } else if (widget.controller is ForgotPasswordValidationController) {
      return 'Sending Reset...';
    }
    return 'Signing In...';
  }

  IconData _getButtonIcon() {
    if (widget.controller is RegistrationValidationController) {
      return Icons.person_add;
    } else if (widget.controller is ForgotPasswordValidationController) {
      return Icons.email;
    }
    return Icons.login;
  }

  LoginButtonState get _buttonState {
    // Handle different controller types
    if (widget.controller is LoginValidationController) {
      return (widget.controller as LoginValidationController).buttonState;
    } else if (widget.controller is RegistrationValidationController) {
      return (widget.controller as RegistrationValidationController).buttonState;
    } else if (widget.controller is ForgotPasswordValidationController) {
      return (widget.controller as ForgotPasswordValidationController).buttonState;
    }
    
    // Fallback logic for generic ValidationController
    if (widget.controller.isSubmitting) return LoginButtonState.loading;
    if (widget.controller.isFormValid) return LoginButtonState.enabled;
    return LoginButtonState.disabled;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, child) {
        final buttonState = _buttonState;
        final isEnabled = buttonState != LoginButtonState.disabled;
        
        return GestureDetector(
          onTapDown: isEnabled ? (_) => _animationController.forward() : null,
          onTapUp: isEnabled ? (_) => _animationController.reverse() : null,
          onTapCancel: isEnabled ? () => _animationController.reverse() : null,
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: widget.width ?? double.infinity,
                  height: widget.height ?? 56.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    color: _getButtonColor(buttonState),
                    boxShadow: isEnabled
                        ? [
                            BoxShadow(
                              color: _getButtonColor(buttonState).withValues(alpha: 0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : null,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isEnabled ? widget.onPressed : null,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Center(
                        child: _getButtonContent(buttonState),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}