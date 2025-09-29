import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../../models/user/user_model.dart';

class StatusDialogHelper {
  static Future<void> showStatusDialog(
    BuildContext context,
    UserStatus status, {
    String? customMessage,
  }) async {
    print('🎭 [STATUS_DIALOG] Starting showStatusDialog for status: $status');
    print('🎭 [STATUS_DIALOG] Custom message: $customMessage');
    
    final dialogConfig = _getDialogConfig(status, customMessage);
    print('🎭 [STATUS_DIALOG] Dialog config created: ${dialogConfig.title}');
    print('🎭 [STATUS_DIALOG] Dialog message: ${dialogConfig.message}');
    print('🎭 [STATUS_DIALOG] Dialog config ready');
    print('🎭 [STATUS_DIALOG] Calling showDialog widget...');
    
    final result = await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        print('🎭 [STATUS_DIALOG] Building dialog widget...');
        return AlertDialog(
          backgroundColor: AppTheme.lagonaPureWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          contentPadding: EdgeInsets.all(24.w),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Status Icon
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: dialogConfig.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  dialogConfig.icon,
                  size: 32.w,
                  color: AppTheme.lagonaPureWhite,
                ),
              ),
              
              SizedBox(height: 20.h),
              
              // Title
              Text(
                dialogConfig.title,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lagonaDeepBlack,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 12.h),
              
              // Message
              Text(
                dialogConfig.message,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppTheme.neutral600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 20.h),
              
              
              // OK Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lagonaPrimaryOrange,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
    
    print('🎭 [STATUS_DIALOG] Dialog dismissed, returning result');
    return result;
  }

  static Future<void> showRegistrationSuccessDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lagonaPureWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          contentPadding: EdgeInsets.all(24.w),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                width: 64.w,
                height: 64.w,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check,
                  size: 32.w,
                  color: AppTheme.lagonaPureWhite,
                ),
              ),
              
              SizedBox(height: 20.h),
              
              // Title
              Text(
                'Registration Successful!',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lagonaDeepBlack,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 12.h),
              
              // Message
              Text(
                'Your business hub account has been created successfully. Your account status is currently "Pending" and awaiting admin approval.',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppTheme.neutral600,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              SizedBox(height: 20.h),
              
              // Status Progress Info
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: AppTheme.lagonaPrimaryYellow.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20.w,
                          color: AppTheme.lagonaPrimaryOrange,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'What happens next?',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lagonaDeepBlack,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    
                    // Status Steps
                    _buildStatusStep(
                      '1',
                      'Pending Review',
                      'Your application is being reviewed by our admin team',
                      AppTheme.lagonaPrimaryYellow,
                      isActive: true,
                    ),
                    SizedBox(height: 8.h),
                    _buildStatusStep(
                      '2',
                      'Admin Approval',
                      'Once approved, you can sign in and access the dashboard',
                      Colors.green,
                      isActive: false,
                    ),
                    
                    SizedBox(height: 12.h),
                    
                    Text(
                      'Please try logging in periodically to check if your account has been approved. You will be able to access the system once your status changes to "Active".',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppTheme.neutral700,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 20.h),
              
              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lagonaPrimaryOrange,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Got it!',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lagonaPureWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget _buildStatusStep(
    String stepNumber,
    String title,
    String description,
    Color color, {
    required bool isActive,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24.w,
          height: 24.w,
          decoration: BoxDecoration(
            color: isActive ? color : color.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              stepNumber,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: AppTheme.lagonaPureWhite,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: isActive 
                      ? AppTheme.lagonaDeepBlack 
                      : AppTheme.neutral500,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: isActive 
                      ? AppTheme.neutral600 
                      : AppTheme.neutral400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static _DialogConfig _getDialogConfig(UserStatus status, String? customMessage) {
    switch (status) {
      case UserStatus.pending:
        return _DialogConfig(
          icon: Icons.hourglass_empty,
          backgroundColor: AppTheme.lagonaPrimaryYellow,
          title: 'Account Pending Approval',
          message: customMessage ?? 
              'Your business hub account is currently under review by our admin team. You will be able to sign in once your account is approved and status changes to "Active".\n\nPlease check back periodically.',
        );
        
      case UserStatus.inactive:
        return _DialogConfig(
          icon: Icons.cancel_outlined,
          backgroundColor: AppTheme.error,
          title: 'Account Deactivated',
          message: customMessage ?? 
              'Your business hub account has been deactivated by the administrator. You cannot access the system with a deactivated account.',
        );
        
      case UserStatus.suspended:
        return _DialogConfig(
          icon: Icons.block,
          backgroundColor: AppTheme.warning,
          title: 'Account Suspended',
          message: customMessage ?? 
              'Your business hub account has been temporarily suspended due to a policy violation or administrative action. Access is restricted until the suspension is lifted.',
        );
        
      case UserStatus.rejected:
        return _DialogConfig(
          icon: Icons.error_outline,
          backgroundColor: AppTheme.error,
          title: 'Account Application Rejected',
          message: customMessage ?? 
              'Unfortunately, your business hub application has been rejected by our admin team. This could be due to incomplete information or policy requirements not being met.',
        );
        
      case UserStatus.active:
        return _DialogConfig(
          icon: Icons.info_outline,
          backgroundColor: AppTheme.lagonaPrimaryOrange,
          title: 'Login Error',
          message: customMessage ?? 'An unexpected error occurred during login. Please try again.',
        );
    }
  }

}

class _DialogConfig {
  final IconData icon;
  final Color backgroundColor;
  final String title;
  final String message;

  const _DialogConfig({
    required this.icon,
    required this.backgroundColor,
    required this.title,
    required this.message,
  });
}