import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/status_dialog_helper.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../shared/widgets/modern_text_fields.dart';
import '../../../shared/widgets/modern_login_button.dart';
import '../../../shared/controllers/validation_controller.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../models/user/user_model.dart';
import '../../../features/business_hub/screens/home_screen_container.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late LoginValidationController _validationController;
  bool _rememberMe = false;
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();

    // Initialize validation controller
    _validationController = LoginValidationController();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _validationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0.0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
          ),
        );
  }

  void _startAnimations() {
    _animationController.forward();
  }

  /// Simple frontend validation for demo purposes
  bool _validateForm() {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Basic email validation
    if (email.isEmpty) {
      context.showError('Please enter your email address');
      return false;
    }

    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      context.showError('Please enter a valid email address');
      return false;
    }

    // Basic password validation
    if (password.isEmpty) {
      context.showError('Please enter your password');
      return false;
    }

    if (password.length < 6) {
      context.showError('Password must be at least 6 characters');
      return false;
    }

    return true;
  }

  Future<void> _handleLogin() async {
    print('🔑 [LOGIN_SCREEN] Starting login process...');
    print('   - Email: ${_emailController.text.trim()}');
    
    // Hide keyboard
    context.hideKeyboard();

    // Validate form inputs
    if (!_validateForm()) {
      print('❌ [LOGIN_SCREEN] Form validation failed');
      return;
    }

    print('✅ [LOGIN_SCREEN] Form validation passed');

    // Set loading state
    _validationController.setLoginSubmitting(true);
    print('⏳ [LOGIN_SCREEN] Set loading state to true');

    try {
      // Use real authentication via AuthProvider
      print('📡 [LOGIN_SCREEN] Getting auth provider...');
      final authNotifier = ref.read(authNotifierProvider.notifier);
      
      print('🔐 [LOGIN_SCREEN] Calling signIn...');
      final success = await authNotifier.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      print('📥 [LOGIN_SCREEN] SignIn result: $success');

      if (mounted) {
        _validationController.setLoginSubmitting(false);
        print('⏳ [LOGIN_SCREEN] Set loading state to false');
        
        if (success) {
          print('✅ [LOGIN_SCREEN] Authentication successful - navigating to dashboard');
          // Authentication successful - user is active and authorized
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const HomeScreenContainer()),
          );
        } else {
          print('❌ [LOGIN_SCREEN] Authentication failed - dialog will be handled by state listener');
          // Authentication failed - status dialog handled by listener
        }
      } else {
        print('⚠️ [LOGIN_SCREEN] Widget not mounted after login attempt');
      }
    } catch (e, stackTrace) {
      print('💥 [LOGIN_SCREEN] Exception during login: $e');
      print('📍 [LOGIN_SCREEN] Stack trace: $stackTrace');
      
      if (mounted) {
        _validationController.setLoginSubmitting(false);
        context.showError('An unexpected error occurred. Please try again.');
        print('🍞 [LOGIN_SCREEN] Showed error toast to user');
      }
    }
  }

  void _navigateToForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
    );
  }

  Future<void> _showStatusDialogFromState(AuthState authState) async {
    if (authState.error == null || _isDialogShowing) return;

    // Only show status dialog if we have a user with status information
    if (authState.user == null) {
      print('🎭 [LOGIN_SCREEN] No user object - error should be handled by toast');
      return;
    }

    print('🎭 [LOGIN_SCREEN] Showing status dialog from state listener');
    print('   User: ${authState.user!.id}');
    print('   Status: ${authState.user!.status}');
    print('   Error: ${authState.error}');

    _isDialogShowing = true;

    try {
      await StatusDialogHelper.showStatusDialog(
        context,
        authState.user!.status,
        customMessage: authState.error,
      );
      print('✅ [LOGIN_SCREEN] Status dialog from listener completed successfully');
    } catch (dialogError) {
      print('💥 [LOGIN_SCREEN] Status dialog from listener error: $dialogError');
      if (mounted) {
        context.showError('Your account status is ${authState.user!.status.name}. Please contact admin support.');
      }
    } finally {
      if (mounted) {
        _isDialogShowing = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Add listener to automatically handle authentication errors
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      print('👂 [LOGIN_SCREEN] Auth state changed:');
      print('   Previous: user=${previous?.user?.id}, error=${previous?.error}');
      print('   Next: user=${next.user?.id}, error=${next.error}');
      
      // Only process errors for failed authentication
      if (next.error != null && !next.isAuthenticated && !_isDialogShowing) {
        if (next.user != null) {
          // User data exists - this is a status error, show status dialog
          print('🎯 [LOGIN_SCREEN] Status error detected - showing status dialog');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_isDialogShowing) {
              _showStatusDialogFromState(next);
            }
          });
        } else {
          // No user data - this is a credential error, show toast
          print('🍞 [LOGIN_SCREEN] Credential error detected - showing toast');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.showError(next.error!);
            }
          });
        }
      }
    });
    
    return Scaffold(
      backgroundColor: AppTheme.neutral50,
      body: Stack(
        children: [
          // Background gradient decoration
          Positioned.fill(
            child: CustomPaint(painter: LoginBackgroundPainter()),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  // Top spacing
                  SizedBox(height: 40.h),

                  // Logo and welcome section
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            // LAGONA Logo
                            const LagonaLogoLarge(
                              variant: LogoVariant.withBackground,
                            ),

                            SizedBox(height: 24.h),

                            // LAGONA Branding
                            Text(
                              'LAGONA',
                              style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w800,
                                foreground: Paint()
                                  ..shader = AppTheme.lagonaGradient
                                      .createShader(
                                        Rect.fromLTWH(0, 0, 200.w, 50.h),
                                      ),
                                letterSpacing: 2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Business Hub',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.neutral600,
                                letterSpacing: 1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 32.h),

                            // Welcome text
                            Text(
                              'Welcome Back',
                              style: TextStyle(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.lagonaDeepBlack,
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            SizedBox(height: 8.h),

                            Text(
                              'Sign in to your Business Hub account',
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

                  // Login form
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Modern Email field
                                ModernEmailField(
                                  label: 'Email Address',
                                  hint: 'Enter your email address',
                                  controller: _emailController,
                                  focusNode: _emailFocusNode,
                                  onValidationChanged: (state) {
                                    _validationController.updateEmail(state);
                                  },
                                  onSubmitted: (_) =>
                                      _passwordFocusNode.requestFocus(),
                                ),

                                SizedBox(height: 16.h),

                                // Modern Password field
                                ModernPasswordField(
                                  label: 'Password',
                                  hint: 'Enter your password',
                                  controller: _passwordController,
                                  focusNode: _passwordFocusNode,
                                  showStrengthIndicator: false,
                                  onValidationChanged: (state) {
                                    _validationController.updatePassword(state);
                                  },
                                  onSubmitted: (_) => _handleLogin(),
                                ),

                                // Remember me and forgot password row
                                Row(
                                  children: [
                                    // Remember me checkbox
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _rememberMe = !_rememberMe;
                                        });
                                      },
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            width: 20.w,
                                            height: 20.w,
                                            decoration: BoxDecoration(
                                              color: _rememberMe
                                                  ? AppTheme.lagonaPrimaryOrange
                                                  : Colors.transparent,
                                              border: Border.all(
                                                color: _rememberMe
                                                    ? AppTheme
                                                          .lagonaPrimaryOrange
                                                    : AppTheme.neutral300,
                                                width: 2,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                            ),
                                            child: _rememberMe
                                                ? Icon(
                                                    Icons.check,
                                                    size: 14.w,
                                                    color: AppTheme
                                                        .lagonaPureWhite,
                                                  )
                                                : null,
                                          ),
                                          SizedBox(width: 8.w),
                                          Text(
                                            'Remember me',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              color: AppTheme.neutral700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    const Spacer(),

                                    // Forgot password
                                    TextButton(
                                      onPressed: _navigateToForgotPassword,
                                      child: Text(
                                        'Forgot Password?',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: AppTheme.lagonaPrimaryOrange,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 24.h),

                                // Modern Login button
                                ModernLoginButton(
                                  controller: _validationController,
                                  onPressed: _handleLogin,
                                  text: 'Sign In',
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Footer spacing
                  SizedBox(height: 32.h),

                  // Footer text
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            Text(
                              'Don\'t have a Business Hub account yet?',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.neutral600,
                              ),
                            ),

                            SizedBox(height: 8.h),

                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Register Business Hub',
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
}

// Custom painter for login background decoration
class LoginBackgroundPainter extends CustomPainter {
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