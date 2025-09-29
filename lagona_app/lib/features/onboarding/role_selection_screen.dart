import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user/user_role.dart';
import '../../providers/auth/user_role_provider.dart';
import '../auth/screens/login_screen.dart';

// Helper color function for role-specific colors
Color _getRoleColor(UserRole role) {
  switch (role) {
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

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen>
    with SingleTickerProviderStateMixin {
  UserRole? selectedRole;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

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
    super.dispose();
  }

  void _selectRole(UserRole role) {
    setState(() {
      selectedRole = role;
    });
  }

  void _continueWithRole() {
    if (selectedRole != null) {
      ref.read(userRoleProvider.notifier).state = selectedRole;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => LoginScreen(role: selectedRole!),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 12.h),
                
                // Header with gradient title
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                  child: Text(
                    'Choose Your Role',
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                
                // Subtitle
                Text(
                  'Select how you want to use LAGONA Express',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
                
                SizedBox(height: 32.h),
                
                // Role cards
                Expanded(
                  child: ListView(
                    children: [
                      // Customer Role
                      AnimatedRoleCard(
                        delay: 100,
                        role: UserRole.customer,
                        title: 'Customer',
                        subtitle: 'Order food delivery',
                        description: 'Browse restaurants, place orders, and track deliveries in real-time.',
                        icon: Icons.restaurant_menu,
                        isSelected: selectedRole == UserRole.customer,
                        onTap: () => _selectRole(UserRole.customer),
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // Rider Role
                      AnimatedRoleCard(
                        delay: 200,
                        role: UserRole.rider,
                        title: 'Rider',
                        subtitle: 'Deliver and earn money',
                        description: 'Accept deliveries, earn commissions, and enjoy flexible working hours.',
                        icon: Icons.motorcycle,
                        isSelected: selectedRole == UserRole.rider,
                        onTap: () => _selectRole(UserRole.rider),
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // Merchant Role
                      AnimatedRoleCard(
                        delay: 300,
                        role: UserRole.merchant,
                        title: 'Merchant',
                        subtitle: 'Grow your business',
                        description: 'Manage your restaurant, process orders, and reach more customers.',
                        icon: Icons.store,
                        isSelected: selectedRole == UserRole.merchant,
                        onTap: () => _selectRole(UserRole.merchant),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 24.h),
                
                // Continue button (matching landing page style)
                AnimatedOpacity(
                  opacity: selectedRole != null ? 1.0 : 0.5,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    width: double.infinity,
                    height: 50.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25.r),
                      color: selectedRole != null
                          ? _getRoleColor(selectedRole!)
                          : AppColors.grey300,
                      boxShadow: selectedRole != null
                          ? [
                              BoxShadow(
                                color: selectedRole != null
                                    ? _getRoleColor(selectedRole!).withOpacity(0.3)
                                    : Colors.transparent,
                                blurRadius: 15.r,
                                offset: Offset(0, 5.h),
                              ),
                            ]
                          : [],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(25.r),
                        onTap: selectedRole != null ? _continueWithRole : null,
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Continue',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (selectedRole != null) ...[
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 18.sp,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedRoleCard extends StatefulWidget {
  final UserRole role;
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final int delay;

  const AnimatedRoleCard({
    super.key,
    required this.role,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    required this.delay,
  });

  @override
  State<AnimatedRoleCard> createState() => _AnimatedRoleCardState();
}

class _AnimatedRoleCardState extends State<AnimatedRoleCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _slideAnimation = Tween<double>(
      begin: 50,
      end: 0,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutQuad,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOut,
    ));
    
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        _animController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roleColor = _getRoleColor(widget.role);
    
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(
                  color: widget.isSelected ? roleColor : Colors.grey.shade200,
                  width: widget.isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 15.r,
                    offset: Offset(0, 5.h),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24.r),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24.r),
                  onTap: widget.onTap,
                  child: Padding(
                    padding: EdgeInsets.all(20.r),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Role icon
                        Container(
                          width: 60.w,
                          height: 60.h,
                          decoration: BoxDecoration(
                            color: roleColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.icon,
                            size: 30.sp,
                            color: roleColor,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        
                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    widget.title,
                                    style: TextStyle(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  Spacer(),
                                  
                                  // Selection indicator
                                  Container(
                                    width: 24.w,
                                    height: 24.h,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: widget.isSelected ? roleColor : Colors.transparent,
                                      border: Border.all(
                                        color: widget.isSelected ? roleColor : Colors.grey.shade300,
                                        width: 2.w,
                                      ),
                                    ),
                                    child: widget.isSelected
                                        ? Icon(
                                            Icons.check,
                                            size: 16.sp,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.h),
                              
                              Text(
                                widget.subtitle,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: roleColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              
                              Text(
                                widget.description,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.grey.shade600,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}