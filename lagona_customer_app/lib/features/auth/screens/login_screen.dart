import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/user/user_role.dart';
import '../../../shared/widgets/custom_text_field.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../../customer/screens/customer_dashboard.dart';

class LoginScreen extends ConsumerStatefulWidget {
  final UserRole role;

  const LoginScreen({
    super.key,
    required this.role,
  });

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // Animation controllers
  late AnimationController _animationController;
  
  // Animations
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    // Main animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutQuad,
    ));

    // Start animations
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
        return AppColors.primaryColor;
      case UserRole.businessHub:
        return AppColors.primaryColor;
      case UserRole.loadingStation:
        return AppColors.primaryColor;
      case UserRole.shareholder:
        return AppColors.primaryColor;
    }
  }

  IconData get _roleIcon {
    switch (widget.role) {
      case UserRole.customer:
        return Icons.restaurant_menu;
      case UserRole.rider:
        return Icons.motorcycle;
      case UserRole.merchant:
        return Icons.store;
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.businessHub:
        return Icons.business;
      case UserRole.loadingStation:
        return Icons.local_shipping;
      case UserRole.shareholder:
        return Icons.account_balance;
    }
  }

  void _handleLogin() async {
    // Development mode: Complete bypass - go directly to dashboard
    _navigateToRoleDashboard();
  }

  void _navigateToRoleDashboard() {
    // Customer app only supports customer role
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const CustomerDashboard()),
      (route) => false,
    );
  }

  void _navigateToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RegisterScreen(role: widget.role),
      ),
    );
  }

  void _navigateToForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ForgotPasswordScreen(role: widget.role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: Stack(
        children: [
          // Simple gradient background
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
            ),
          ),
          
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: _buildAnimatedContent(),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAnimatedContent() {
    return AnimatedBuilder(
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
                
                // Form
                _buildForm(),
                const SizedBox(height: AppDimensions.paddingXL),
                
                // Login Button
                _buildLoginButton(),
                const SizedBox(height: AppDimensions.paddingM),
                
                // Forgot Password
                _buildForgotPassword(),
                const SizedBox(height: AppDimensions.paddingXXL),
                
                // Register Link
                _buildRegisterLink(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [        
        const SizedBox(height: AppDimensions.paddingM),
        
        // Role Icon
        Container(
          width: AppDimensions.logoL,
          height: AppDimensions.logoL,
          decoration: BoxDecoration(
            color: _roleColor.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: _roleColor.withOpacity(0.3), width: 2),
          ),
          child: Icon(
            _roleIcon,
            size: AppDimensions.iconXL,
            color: _roleColor,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingM),
        
        // Split-color title matching other screens
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Welcome ',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _roleColor,
                  height: 1.2,
                ),
              ),
              TextSpan(
                text: 'Back',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.paddingS),
        
        // Subtitle
        Text(
          'Sign in as ${widget.role.displayName}',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade600,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Email Field
          EmailField(
            label: AppStrings.email,
            hint: 'Enter your email address',
            controller: _emailController,
            // validator: Validators.email, // Disabled for development
          ),
          const SizedBox(height: AppDimensions.paddingM),
          
          // Password Field
          PasswordField(
            label: AppStrings.password,
            hint: 'Enter your password',
            controller: _passwordController,
            // validator: Validators.password, // Disabled for development
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: _roleColor,
        boxShadow: [
          BoxShadow(
            color: _roleColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: _handleLogin,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.signIn,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  getIconForRole(),
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  IconData getIconForRole() {
    switch (widget.role) {
      case UserRole.customer:
        return Icons.restaurant_menu;
      case UserRole.rider:
        return Icons.motorcycle;
      case UserRole.merchant:
        return Icons.store;
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.businessHub:
        return Icons.business;
      case UserRole.loadingStation:
        return Icons.local_shipping;
      case UserRole.shareholder:
        return Icons.account_balance;
    }
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.center,
      child: TextButton(
        onPressed: _navigateToForgotPassword,
        child: Text(
          AppStrings.forgotPassword,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: _roleColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.dontHaveAccount,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: _navigateToRegister,
          child: Text(
            AppStrings.signUp,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: _roleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

}

// Custom painter for auth screens
class AuthPatternPainter extends CustomPainter {
  final double animationValue;
  final Color roleColor;
  
  AuthPatternPainter(this.animationValue, this.roleColor);
  
  @override
  void paint(Canvas canvas, Size size) {
    // Draw subtle patterns themed to the role
    final paint = Paint()
      ..color = roleColor.withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    
    // Draw wavy lines
    for (int i = 0; i < 6; i++) {
      final path = Path();
      final startY = size.height * (i / 6);
      
      path.moveTo(0, startY);
      
      for (double x = 0; x < size.width; x += 30) {
        final offset = 20 * math.sin((x / size.width) * 2 * math.pi + animationValue * math.pi + i);
        path.lineTo(x, startY + offset);
      }
      
      canvas.drawPath(path, paint);
    }
    
    // Draw some role-themed circular patterns
    final circlePaint = Paint()
      ..color = roleColor.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    // Top circle
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.1),
      40 + (8 * math.sin(animationValue * math.pi)),
      circlePaint,
    );
    
    // Bottom circle
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.85),
      50 + (10 * math.cos(animationValue * math.pi)),
      circlePaint,
    );
  }
  
  @override
  bool shouldRepaint(AuthPatternPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
           oldDelegate.roleColor != roleColor;
  }
}