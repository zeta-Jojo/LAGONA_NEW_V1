import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/user/user_role.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../models/user/user_model.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../../customer/screens/customer_dashboard.dart';
import '../../rider/screens/rider_dashboard.dart';
import '../../merchant/screens/merchant_dashboard.dart';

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
      case UserRole.shareholder:
        return AppColors.riderAccent; // Using rider color for shareholder
      case UserRole.admin:
        return AppColors.merchantAccent; // Using merchant color for admin
      case UserRole.businessHub:
        return AppColors.customerAccent; // Using customer color for business hub
      case UserRole.loadingStation:
        return AppColors.riderAccent; // Using rider color for loading station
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
      case UserRole.shareholder:
        return Icons.business_center;
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.businessHub:
        return Icons.location_city;
      case UserRole.loadingStation:
        return Icons.local_shipping;
    }
  }

  void _handleLogin() async {
    // Check if form is valid
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter valid credentials'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter both email and password'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Use auth provider for login
    try {
      await ref.read(authProvider.notifier).login(email, password);
      
      // Check auth state after login attempt
      final authState = ref.read(authProvider);
      
      if (authState.isAuthenticated && authState.user != null) {
        // Mock status validation for demonstration
        // In a real app, this would come from the user model or API
        final mockStatus = _getMockUserStatus(email);
        
        if (mockStatus == 'active') {
          // Navigate to role dashboard
          _navigateToRoleDashboard();
        } else {
          // Handle non-active status with detailed feedback
          _showStatusErrorDialog(mockStatus);
        }
      } else if (authState.status == AuthStatus.error) {
        // Show authentication error
        _showErrorDialog('Login Failed', authState.errorMessage ?? 'Authentication failed');
      }
    } catch (e) {
      // Show error message for unexpected exceptions
      _showErrorDialog('Login Failed', 'An unexpected error occurred: $e');
    }
  }

  /// Mock user status for demonstration purposes
  /// In a real app, this would come from the user model or API
  String _getMockUserStatus(String email) {
    // Simulate different status for testing
    switch (email.toLowerCase()) {
      case 'pending@lagona.com':
        return 'pending';
      case 'inactive@lagona.com':
        return 'inactive';
      case 'suspended@lagona.com':
        return 'suspended';
      case 'rejected@lagona.com':
        return 'rejected';
      default:
        return 'active'; // Default to active for existing mock users
    }
  }

  /// Show error dialog with proper styling and contact information
  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                _getErrorIcon(message),
                color: _getErrorColor(message),
                size: 24,
              ),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
              if (_isStatusError(message)) ...[
                SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _roleColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _roleColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.support_agent,
                        color: _roleColor,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Contact admin support:\nadmin@lagona.com',
                          style: TextStyle(
                            fontSize: 12,
                            color: _roleColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Try Again',
                style: TextStyle(
                  color: _roleColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Get error icon based on error type
  IconData _getErrorIcon(String error) {
    if (error.toLowerCase().contains('pending')) {
      return Icons.hourglass_empty;
    } else if (error.toLowerCase().contains('inactive')) {
      return Icons.cancel_outlined;
    } else if (error.toLowerCase().contains('suspended')) {
      return Icons.block;
    } else if (error.toLowerCase().contains('rejected')) {
      return Icons.error_outline;
    }
    return Icons.error_outline;
  }

  /// Get error color based on error type
  Color _getErrorColor(String error) {
    if (_isStatusError(error)) {
      return Colors.orange;
    }
    return Colors.red;
  }

  /// Check if error is status-related (requires admin contact)
  bool _isStatusError(String error) {
    final statusKeywords = ['pending', 'inactive', 'suspended', 'rejected', 'approval', 'admin'];
    return statusKeywords.any((keyword) => error.toLowerCase().contains(keyword));
  }

  /// Show status-specific error dialog for non-active users
  void _showStatusErrorDialog(String status) {
    String title;
    String message;
    IconData icon;
    Color color;

    switch (status.toLowerCase()) {
      case 'pending':
        title = 'Account Pending Approval';
        message = 'Your account is currently under review. You will be notified once approved.';
        icon = Icons.hourglass_empty;
        color = Colors.orange;
        break;
      case 'inactive':
        title = 'Account Inactive';
        message = 'Your account has been deactivated. Please contact support for assistance.';
        icon = Icons.cancel_outlined;
        color = Colors.orange;
        break;
      case 'suspended':
        title = 'Account Suspended';
        message = 'Your account has been temporarily suspended. Please contact support for resolution.';
        icon = Icons.block;
        color = Colors.red;
        break;
      case 'rejected':
        title = 'Account Rejected';
        message = 'Your account application was not approved. Please contact support for more information.';
        icon = Icons.error_outline;
        color = Colors.red;
        break;
      default:
        title = 'Account Access Restricted';
        message = 'Your account status prevents login. Please contact support for assistance.';
        icon = Icons.warning;
        color = Colors.orange;
        break;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 16),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _roleColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _roleColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.support_agent,
                      color: _roleColor,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Contact admin support:\nadmin@lagona.com',
                        style: TextStyle(
                          fontSize: 12,
                          color: _roleColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: TextStyle(
                  color: _roleColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _navigateToRoleDashboard() {
    Widget dashboard;
    switch (widget.role) {
      case UserRole.customer:
        dashboard = const CustomerDashboard();
        break;
      case UserRole.rider:
        dashboard = const RiderDashboard();
        break;
      case UserRole.merchant:
        dashboard = const MerchantDashboard();
        break;
      case UserRole.shareholder:
      case UserRole.admin:
      case UserRole.businessHub:
      case UserRole.loadingStation:
        // For roles without dedicated dashboards in main app, show placeholder
        dashboard = Scaffold(
          appBar: AppBar(
            title: Text('${widget.role.displayName} Dashboard'),
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _roleIcon,
                  size: 80,
                  color: _roleColor,
                ),
                SizedBox(height: 20),
                Text(
                  '${widget.role.displayName} Dashboard',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _roleColor,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Coming Soon...',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
        break;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => dashboard),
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
    return Consumer(
      builder: (context, ref, child) {
        final isLoading = ref.watch(isAuthLoadingProvider);
        
        return Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: isLoading ? _roleColor.withOpacity(0.7) : _roleColor,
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
              onTap: isLoading ? null : _handleLogin,
              child: Center(
                child: isLoading
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Signing in...',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Row(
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
      },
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
      case UserRole.shareholder:
        return Icons.business_center;
      case UserRole.admin:
        return Icons.admin_panel_settings;
      case UserRole.businessHub:
        return Icons.location_city;
      case UserRole.loadingStation:
        return Icons.local_shipping;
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