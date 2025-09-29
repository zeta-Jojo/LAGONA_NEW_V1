import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/validators.dart';
import '../../../models/user/user_role.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/loading_widget.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  final UserRole role;

  const ForgotPasswordScreen({
    super.key,
    required this.role,
  });

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  bool _isEmailSent = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutBack),
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Color get _roleColor {
    switch (widget.role) {
      case UserRole.customer:
        return AppColors.customerAccent;
      case UserRole.rider:
        return AppColors.riderAccent;
      case UserRole.merchant:
        return AppColors.merchantAccent;
      case UserRole.admin:
        return AppColors.primaryOrange;
      case UserRole.businessHub:
        return AppColors.primaryOrange;
      case UserRole.loadingStation:
        return AppColors.primaryOrange;
      case UserRole.shareholder:
        return AppColors.primaryOrange;
    }
  }


  void _handleForgotPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    await ref.read(authProvider.notifier).forgotPassword(email);
    
    final authState = ref.read(authProvider);
    if (!authState.hasError && mounted) {
      setState(() {
        _isEmailSent = true;
      });
    }
  }

  void _backToLogin() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: _backToLogin,
          tooltip: 'Back',
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _roleColor.withValues(alpha: 0.1),
              AppColors.background,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header
                        _buildHeader(),
                        const SizedBox(height: AppDimensions.paddingXXL),
                        
                        // Content
                        if (_isEmailSent) 
                          _buildSuccessContent()
                        else 
                          _buildFormContent(isLoading),
                        
                        // Error Message
                        if (authState.hasError && !_isEmailSent) 
                          _buildErrorMessage(authState.errorMessage!),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        const SizedBox(height: AppDimensions.paddingM),
        
        // Icon
        Container(
          width: AppDimensions.logoL,
          height: AppDimensions.logoL,
          decoration: BoxDecoration(
            color: _isEmailSent 
                ? AppColors.success.withValues(alpha: 0.1)
                : _roleColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(
              color: _isEmailSent 
                  ? AppColors.success.withValues(alpha: 0.3)
                  : _roleColor.withValues(alpha: 0.3), 
              width: 2
            ),
          ),
          child: Icon(
            _isEmailSent ? Icons.mail_outline : Icons.lock_reset,
            size: AppDimensions.iconXL,
            color: _isEmailSent ? AppColors.success : _roleColor,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingM),
        
        // Title
        Text(
          _isEmailSent ? 'Check Your Email' : 'Forgot Password?',
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        
        // Subtitle
        Text(
          _isEmailSent 
              ? 'We\'ve sent password reset instructions to your email'
              : 'No worries, we\'ll send you reset instructions',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildFormContent(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Form
        Form(
          key: _formKey,
          child: EmailField(
            label: AppStrings.email,
            hint: 'Enter your email address',
            controller: _emailController,
            validator: Validators.email,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingXL),
        
        // Send Reset Button
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [_roleColor, _roleColor.withValues(alpha: 0.8)],
            ),
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            boxShadow: [
              BoxShadow(
                color: _roleColor.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isLoading ? null : _handleForgotPassword,
              borderRadius: BorderRadius.circular(AppDimensions.radiusM),
              child: Container(
                height: AppDimensions.buttonHeightL,
                alignment: Alignment.center,
                child: isLoading
                    ? const ButtonLoadingWidget()
                    : Text(
                        'Send Reset Link',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.paddingL),
        
        // Back to Login Link
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.arrow_back,
              size: AppDimensions.iconS,
              color: _roleColor,
            ),
            TextButton(
              onPressed: _backToLogin,
              child: Text(
                'Back to Sign In',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _roleColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Success Message
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Icon(
                Icons.check_circle_outline,
                size: AppDimensions.iconXL,
                color: AppColors.success,
              ),
              const SizedBox(height: AppDimensions.paddingM),
              Text(
                'Email Sent Successfully!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.paddingS),
              Text(
                'Please check your inbox and follow the instructions to reset your password.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.paddingXL),
        
        // Resend Button
        SolidButton(
          text: 'Resend Email',
          onPressed: () {
            setState(() {
              _isEmailSent = false;
            });
          },
          backgroundColor: AppColors.grey200,
          textColor: AppColors.textPrimary,
          width: double.infinity,
          height: AppDimensions.buttonHeightM,
        ),
        const SizedBox(height: AppDimensions.paddingM),
        
        // Back to Login Button
        GradientButton(
          text: 'Back to Sign In',
          onPressed: _backToLogin,
          width: double.infinity,
          height: AppDimensions.buttonHeightL,
        ),
        const SizedBox(height: AppDimensions.paddingL),
        
        // Additional Help
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.info,
                size: AppDimensions.iconM,
              ),
              const SizedBox(width: AppDimensions.paddingS),
              Expanded(
                child: Text(
                  'Didn\'t receive the email? Check your spam folder or contact support.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage(String error) {
    return Container(
      margin: const EdgeInsets.only(top: AppDimensions.paddingM),
      padding: const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: AppDimensions.iconM,
          ),
          const SizedBox(width: AppDimensions.paddingS),
          Expanded(
            child: Text(
              error,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}