import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../models/user/user_role.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../../../shared/widgets/loading_widget.dart';
import '../../customer/screens/customer_dashboard.dart';
import '../../rider/screens/rider_dashboard.dart';
import '../../merchant/screens/merchant_dashboard.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final UserRole role;

  const RegisterScreen({
    super.key,
    required this.role,
  });

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  
  // Rider-specific controllers
  final _lscodeController = TextEditingController();
  
  // Merchant-specific controllers
  final _businessNameController = TextEditingController();
  final _businessAddressController = TextEditingController();
  final _gcashController = TextEditingController();
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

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
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _lscodeController.dispose();
    _businessNameController.dispose();
    _businessAddressController.dispose();
    _gcashController.dispose();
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
        return AppColors.shareholderAccent;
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
    }
  }

  void _handleRegister() async {
    // Development mode: Skip validation and use mock data where fields are empty
    final registrationData = {
      'email': _emailController.text.trim().isEmpty 
          ? 'demo@${widget.role.id}.com' 
          : _emailController.text.trim(),
      'password': _passwordController.text.isEmpty 
          ? 'password123' 
          : _passwordController.text,
      'fullName': _fullNameController.text.trim().isEmpty 
          ? 'Demo ${widget.role.displayName}' 
          : _fullNameController.text.trim(),
      'phoneNumber': _phoneController.text.trim().isEmpty 
          ? '+63912345678' 
          : _phoneController.text.trim(),
      'role': widget.role,
    };

    // Add role-specific data with mock values for development
    if (widget.role == UserRole.customer) {
      registrationData['addresses'] = [_addressController.text.trim().isEmpty 
          ? '123 Demo Street, Makati City' 
          : _addressController.text.trim()];
    } else if (widget.role == UserRole.rider) {
      registrationData['lscode'] = _lscodeController.text.trim().isEmpty 
          ? 'LS001' 
          : _lscodeController.text.trim().toUpperCase();
    } else if (widget.role == UserRole.merchant) {
      registrationData['businessName'] = _businessNameController.text.trim().isEmpty 
          ? 'Demo Restaurant' 
          : _businessNameController.text.trim();
      registrationData['gcashNumber'] = _gcashController.text.trim().isEmpty 
          ? '09123456789' 
          : _gcashController.text.trim();
    }

    // Call registration
    await ref.read(authProvider.notifier).register(
      email: registrationData['email'] as String,
      password: registrationData['password'] as String,
      fullName: registrationData['fullName'] as String,
      phoneNumber: registrationData['phoneNumber'] as String,
      role: registrationData['role'] as UserRole,
      businessName: registrationData['businessName'] as String?,
      lscode: registrationData['lscode'] as String?,
      gcashNumber: registrationData['gcashNumber'] as String?,
      addresses: registrationData['addresses'] as List<String>?,
    );

    // Check authentication state
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated && mounted) {
      _navigateToRoleDashboard();
    }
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
        // Placeholder dashboard for shareholder role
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
                const SizedBox(height: 20),
                Text(
                  'Welcome to ${widget.role.displayName} Dashboard',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Dashboard under development',
                  style: TextStyle(color: Colors.grey),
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
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Back',
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
                        const SizedBox(height: AppDimensions.paddingXL),
                        
                        // Form
                        _buildForm(),
                        const SizedBox(height: AppDimensions.paddingXL),
                        
                        // Register Button
                        _buildRegisterButton(isLoading),
                        const SizedBox(height: AppDimensions.paddingM),
                        
                        // Login Link
                        _buildLoginLink(),
                        
                        // Error Message
                        if (authState.hasError) _buildErrorMessage(authState.errorMessage!),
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
        
        // Role Icon
        Container(
          width: AppDimensions.logoL,
          height: AppDimensions.logoL,
          decoration: BoxDecoration(
            color: _roleColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
            border: Border.all(color: _roleColor.withValues(alpha: 0.3), width: 2),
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
                text: 'Create ',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _roleColor,
                  height: 1.2,
                ),
              ),
              TextSpan(
                text: 'Account',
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
          'Join as ${widget.role.displayName}',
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
          // Common Fields
          ..._buildCommonFields(),
          
          // Role-specific Fields
          ..._buildRoleSpecificFields(),
        ],
      ),
    );
  }

  List<Widget> _buildCommonFields() {
    return [
      // Full Name
      CustomTextField(
        label: AppStrings.fullName,
        hint: 'Enter your full name',
        controller: _fullNameController,
        // validator: Validators.name, // Disabled for development
        prefixIcon: const Icon(Icons.person_outline, color: AppColors.grey500),
      ),
      const SizedBox(height: AppDimensions.paddingM),
      
      // Email
      EmailField(
        label: AppStrings.email,
        hint: 'Enter your email address',
        controller: _emailController,
        // validator: Validators.email, // Disabled for development
      ),
      const SizedBox(height: AppDimensions.paddingM),
      
      // Phone Number
      PhoneField(
        label: AppStrings.phoneNumber,
        hint: '09123456789',
        controller: _phoneController,
        // validator: Validators.phoneNumber, // Disabled for development
      ),
      const SizedBox(height: AppDimensions.paddingM),
      
      // Password
      PasswordField(
        label: AppStrings.password,
        hint: 'Create a password',
        controller: _passwordController,
        // validator: Validators.password, // Disabled for development
      ),
      const SizedBox(height: AppDimensions.paddingM),
      
      // Confirm Password
      PasswordField(
        label: AppStrings.confirmPassword,
        hint: 'Confirm your password',
        controller: _confirmPasswordController,
        // validator: (value) => Validators.confirmPassword(value, _passwordController.text), // Disabled for development
      ),
      const SizedBox(height: AppDimensions.paddingM),
    ];
  }

  List<Widget> _buildRoleSpecificFields() {
    switch (widget.role) {
      case UserRole.customer:
        return [
          CustomTextField(
            label: AppStrings.address,
            hint: 'Enter your delivery address',
            controller: _addressController,
            // validator: Validators.required, // Disabled for development
            prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.grey500),
            maxLines: 2,
          ),
        ];
        
      case UserRole.rider:
        return [
          CustomTextField(
            label: AppStrings.loadingStationCode,
            hint: 'CC001-LH01',
            controller: _lscodeController,
            // validator: Validators.lscode, // Disabled for development
            prefixIcon: const Icon(Icons.qr_code, color: AppColors.grey500),
          ),
          const SizedBox(height: AppDimensions.paddingS),
          Text(
            'Get your LSCODE from your assigned Loading Station',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textLight,
            ),
          ),
        ];
        
      case UserRole.merchant:
        return [
          CustomTextField(
            label: AppStrings.businessName,
            hint: 'Enter your business name',
            controller: _businessNameController,
            // validator: Validators.businessName, // Disabled for development
            prefixIcon: const Icon(Icons.business, color: AppColors.grey500),
          ),
          const SizedBox(height: AppDimensions.paddingM),
          
          CustomTextField(
            label: AppStrings.businessAddress,
            hint: 'Enter your business address',
            controller: _businessAddressController,
            // validator: Validators.required, // Disabled for development
            prefixIcon: const Icon(Icons.location_on_outlined, color: AppColors.grey500),
            maxLines: 2,
          ),
          const SizedBox(height: AppDimensions.paddingM),
          
          PhoneField(
            label: AppStrings.gcashNumber,
            hint: '09123456789',
            controller: _gcashController,
            // validator: Validators.gcashNumber, // Disabled for development
          ),
        ];

      case UserRole.shareholder:
        return [
          CustomTextField(
            label: 'Company Name',
            hint: 'Enter your company name',
            controller: _businessNameController, // Reuse existing controller
            prefixIcon: const Icon(Icons.business_center, color: AppColors.grey500),
          ),
          const SizedBox(height: AppDimensions.paddingM),

          CustomTextField(
            label: 'Investment Amount',
            hint: 'Enter investment amount',
            controller: _businessAddressController, // Reuse existing controller
            prefixIcon: const Icon(Icons.monetization_on, color: AppColors.grey500),
          ),
        ];
    }
  }

  Widget _buildRegisterButton(bool isLoading) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: _roleColor,
        boxShadow: [
          BoxShadow(
            color: _roleColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : _handleRegister,
          borderRadius: BorderRadius.circular(25),
          child: Center(
            child: isLoading
                ? const ButtonLoadingWidget()
                : Text(
                    AppStrings.createAccount,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppStrings.alreadyHaveAccount,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            AppStrings.signIn,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: _roleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage(String error) {
    return Container(
      margin: const EdgeInsets.only(top: AppDimensions.paddingM),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              error,
              style: TextStyle(
                color: AppColors.error,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}