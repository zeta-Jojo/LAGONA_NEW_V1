import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../shared/widgets/modern_text_fields.dart';
import '../../../shared/widgets/modern_login_button.dart';
import '../../../shared/controllers/validation_controller.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _emailFocusNode = FocusNode();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  late ForgotPasswordValidationController _validationController;
  bool _isEmailSent = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
    
    // Initialize validation controller
    _validationController = ForgotPasswordValidationController();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _emailFocusNode.dispose();
    _validationController.dispose();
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
  }

  void _startAnimations() {
    _animationController.forward();
  }

  Future<void> _handleResetPassword() async {
    if (!_validationController.canSubmit) {
      return;
    }

    // Hide keyboard
    context.hideKeyboard();

    _validationController.setPasswordResetSubmitting(true);

    try {
      final authNotifier = ref.read(authNotifierProvider.notifier);
      final success = await authNotifier.resetPassword(
        _emailController.text.trim(),
      );

      if (!mounted) return;

      if (success) {
        _validationController.setPasswordResetSubmitting(false);
        setState(() {
          _isEmailSent = true;
        });
        context.showSuccess('Password reset email sent successfully!');
      } else {
        final authState = ref.read(authNotifierProvider);
        _validationController.setPasswordResetSubmitting(false, authState.error);
      }
    } catch (e) {
      if (mounted) {
        _validationController.setPasswordResetSubmitting(false, e.toString());
      }
    }
  }

  void _navigateBack() {
    Navigator.of(context).pop();
  }

  void _resendEmail() {
    setState(() {
      _isEmailSent = false;
    });
    _handleResetPassword();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutral50,
      body: Stack(
        children: [
          // Background gradient decoration
          Positioned.fill(
            child: CustomPaint(
              painter: ForgotPasswordBackgroundPainter(),
            ),
          ),
          
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24.w,
                0,
                24.w,
                MediaQuery.of(context).viewInsets.bottom + 24.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top spacing and back button
                  SizedBox(height: 20.h),
                  
                  // Back button
                  Row(
                    children: [
                      IconButton(
                        onPressed: _navigateBack,
                        icon: Icon(
                          Icons.arrow_back_ios,
                          size: 24.w,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                  
                  SizedBox(height: 32.h),
                  
                  // Header section
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            // Icon
                            Container(
                              width: 80.w,
                              height: 80.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
                              ),
                              child: Icon(
                                _isEmailSent ? Icons.mark_email_read : Icons.lock_reset,
                                size: 40.w,
                                color: AppTheme.lagonaPrimaryOrange,
                              ),
                            ),
                            
                            SizedBox(height: 24.h),
                            
                            // Title
                            Text(
                              _isEmailSent ? 'Check Your Email' : 'Forgot Password?',
                              style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.lagonaDeepBlack,
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            
                            SizedBox(height: 12.h),
                            
                            // Subtitle
                            Text(
                              _isEmailSent
                                  ? 'We\'ve sent password reset instructions to your email address.'
                                  : 'No worries! Enter your email address and we\'ll send you instructions to reset your password.',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppTheme.neutral600,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  
                  SizedBox(height: 32.h),
                  
                  // Form or success content
                  AnimatedBuilder(
                    animation: _slideAnimation,
                    builder: (context, child) {
                      return SlideTransition(
                        position: _slideAnimation,
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: Container(
                            padding: EdgeInsets.all(24.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lagonaPureWhite,
                              borderRadius: BorderRadius.circular(16.r),
                              boxShadow: AppTheme.lagonaShadow,
                            ),
                            child: _isEmailSent ? _buildSuccessContent() : _buildResetForm(),
                          ),
                        ),
                      );
                    },
                  ),
                  
                  SizedBox(height: 32.h),
                  
                  // Footer
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            Text(
                              'Remember your password?',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.neutral600,
                              ),
                            ),
                            
                            SizedBox(height: 8.h),
                            
                            TextButton(
                              onPressed: _navigateBack,
                              child: Text(
                                'Back to Sign In',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: AppTheme.lagonaPrimaryOrange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Modern Email field
        ModernEmailField(
          label: 'Email Address',
          hint: 'Enter your registered email address',
          controller: _emailController,
          focusNode: _emailFocusNode,
          onValidationChanged: (state) {
            _validationController.updateEmail(state);
          },
          onSubmitted: (_) => _handleResetPassword(),
        ),
        
        SizedBox(height: 24.h),
        
        // Modern Reset button
        ModernLoginButton(
          controller: _validationController,
          onPressed: _handleResetPassword,
          text: 'Send Reset Instructions',
        ),
      ],
    );
  }

  Widget _buildSuccessContent() {
    return Column(
      children: [
        // Success message
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: AppTheme.success.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 24.w,
                color: AppTheme.success,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Email sent successfully!',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.success,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Please check your inbox and spam folder',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(height: 24.h),
        
        // Email info
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.neutral100,
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.email_outlined,
                size: 24.w,
                color: AppTheme.neutral600,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Email sent to:',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.neutral600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _emailController.text,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lagonaDeepBlack,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        
        SizedBox(height: 24.h),
        
        // Resend button
        LagonaButton(
          text: 'Resend Email',
          onPressed: _resendEmail,
          variant: ButtonVariant.outlined,
          size: ButtonSize.large,
          width: double.infinity,
        ),
      ],
    );
  }
}

// Custom painter for forgot password background decoration
class ForgotPasswordBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.0, -0.8),
        radius: 1.5,
        colors: [
          AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.05),
          AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.03),
          Colors.transparent,
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    // Draw subtle gradient circles
    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.1),
      size.width * 0.6,
      paint,
    );
    
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.3),
      size.width * 0.4,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}