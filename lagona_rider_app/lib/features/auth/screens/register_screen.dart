import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../rider/screens/rider_dashboard.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  
  // Form controllers
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _lscodeController = TextEditingController();
  
  // Animation controller
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  int _currentStep = 0;
  bool _isValidatingLSCode = false;
  String? _loadingStationInfo;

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
      curve: Curves.easeOut,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _lscodeController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      // Validate personal info
      if (_validatePersonalInfo()) {
        setState(() => _currentStep = 1);
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } else if (_currentStep == 1) {
      // Validate LSCODE and submit
      _handleRegister();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _validatePersonalInfo() {
    if (_fullNameController.text.trim().isEmpty) {
      _showError('Full name is required');
      return false;
    }
    if (_emailController.text.trim().isEmpty) {
      _showError('Email is required');
      return false;
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(_emailController.text)) {
      _showError('Enter a valid email');
      return false;
    }
    if (_phoneController.text.trim().length < 11) {
      _showError('Enter a valid phone number');
      return false;
    }
    if (_passwordController.text.length < 6) {
      _showError('Password must be at least 6 characters');
      return false;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('Passwords do not match');
      return false;
    }
    return true;
  }

  void _validateLSCode() async {
    if (_lscodeController.text.trim().isEmpty) return;
    
    setState(() => _isValidatingLSCode = true);
    
    final isValid = await ref.read(lscodeValidationProvider(_lscodeController.text.trim()).future);
    
    if (isValid) {
      final stationInfo = await ref.read(loadingStationInfoProvider(_lscodeController.text.trim()).future);
      setState(() {
        _loadingStationInfo = stationInfo['name'];
        _isValidatingLSCode = false;
      });
    } else {
      setState(() {
        _loadingStationInfo = null;
        _isValidatingLSCode = false;
      });
      _showError('Invalid Loading Station Code');
    }
  }

  void _handleRegister() async {
    if (_lscodeController.text.trim().isEmpty) {
      _showError('Loading Station Code is required');
      return;
    }
    
    if (_loadingStationInfo == null) {
      _showError('Please validate your Loading Station Code first');
      return;
    }

    HapticFeedback.lightImpact();
    
    await ref.read(authProvider.notifier).register(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      fullName: _fullNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      lscode: _lscodeController.text.trim(),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state
    ref.listen(authProvider, (previous, next) {
      if (next.isAuthenticated) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const RiderDashboard(),
          ),
        );
      } else if (next.hasError) {
        _showError(next.errorMessage ?? 'Registration failed');
      }
    });

    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            _currentStep == 0 ? Icons.arrow_back : Icons.arrow_back,
            color: AppColors.textPrimary,
          ),
          onPressed: _currentStep == 0 ? () => Navigator.pop(context) : _previousStep,
        ),
        title: Text(
          'Join as Rider',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Indicator
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: AppColors.riderPrimary,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Container(
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: _currentStep >= 1 ? AppColors.riderPrimary : AppColors.grey300,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildPersonalInfoStep(),
                    _buildLSCodeStep(),
                  ],
                ),
              ),
            ),
            
            // Bottom Button
            Container(
              padding: EdgeInsets.all(24.w),
              child: SizedBox(
                width: double.infinity,
                height: 56.h,
                child: isLoading
                  ? Container(
                      decoration: BoxDecoration(
                        color: AppColors.grey300,
                        borderRadius: BorderRadius.circular(28.r),
                      ),
                      child: const Center(
                        child: ButtonLoadingWidget(),
                      ),
                    )
                  : GradientButton(
                      text: _currentStep == 0 ? 'Next' : 'Create Account',
                      onPressed: _nextStep,
                      height: 56.h,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoStep() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 24.h),
            
            Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Tell us about yourself',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 32.h),
            
            // Full Name
            CustomTextField(
              label: 'Full Name',
              hint: 'Enter your full name',
              controller: _fullNameController,
              prefixIcon: const Icon(Icons.person_outline, color: AppColors.grey500),
            ),
            SizedBox(height: 20.h),
            
            // Email
            EmailField(
              label: 'Email Address',
              hint: 'Enter your email',
              controller: _emailController,
            ),
            SizedBox(height: 20.h),
            
            // Phone
            PhoneField(
              label: 'Phone Number',
              hint: 'Enter your phone number',
              controller: _phoneController,
            ),
            SizedBox(height: 20.h),
            
            // Password
            PasswordField(
              label: 'Password',
              hint: 'Create a password',
              controller: _passwordController,
            ),
            SizedBox(height: 20.h),
            
            // Confirm Password
            PasswordField(
              label: 'Confirm Password',
              hint: 'Confirm your password',
              controller: _confirmPasswordController,
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildLSCodeStep() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 24.h),
          
          Text(
            'Loading Station Code',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Enter your assigned LSCODE from your area manager',
            style: TextStyle(
              fontSize: 16.sp,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 32.h),
          
          // LSCODE Field
          LSCodeField(
            controller: _lscodeController,
            onChanged: (value) {
              if (value.length >= 8) {
                _validateLSCode();
              } else {
                setState(() {
                  _loadingStationInfo = null;
                });
              }
            },
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'Loading Station Code is required';
              }
              return null;
            },
          ),
          
          // Validation Status
          if (_isValidatingLSCode)
            Container(
              margin: EdgeInsets.only(top: 16.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.info.withValues(alpha:0.2)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.info),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Validating Loading Station Code...',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.info,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          
          // Valid Station Info
          if (_loadingStationInfo != null)
            Container(
              margin: EdgeInsets.only(top: 16.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha:0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: AppColors.success.withValues(alpha:0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: AppColors.success,
                    size: 20.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Valid Loading Station',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _loadingStationInfo!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.success.withValues(alpha:0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          
          SizedBox(height: 32.h),
          
          // Help Section
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.riderPrimary.withValues(alpha:0.05),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.riderPrimary.withValues(alpha:0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.help_outline,
                      color: AppColors.riderPrimary,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Need Help?',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.riderPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'Contact your area manager for your Loading Station Code (LSCODE). Example format: CC001-LH01',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 40.h),
        ],
      ),
    );
  }
}