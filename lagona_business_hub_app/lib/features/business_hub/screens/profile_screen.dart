import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/lagona_card.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final dynamic user;
  final dynamic businessHub;
  final VoidCallback onLogout;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.businessHub,
    required this.onLogout,
  });

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildProfileHeader(widget.user, widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildBusinessHubInfo(widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildAccountManagement(widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildSettingsSection(),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(user, businessHub) {
    return SizedBox(
      width: double.infinity,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          gradient: AppTheme.lagonaGradient,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40.r,
              backgroundColor: AppTheme.lagonaPureWhite.withValues(alpha: 0.2),
              child: Icon(
                Icons.business,
                size: 40.w,
                color: AppTheme.lagonaPureWhite,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              user?.fullName ?? 'Business Hub Manager',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: AppTheme.lagonaPureWhite,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              businessHub.displayName,
              style: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.lagonaPureWhite.withValues(alpha: 0.9),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              '${businessHub.municipality}, ${businessHub.province}',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.lagonaPureWhite.withValues(alpha: 0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessHubInfo(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Business Hub Information',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 16.h),
        LagonaCard(
          child: Column(
            children: [
              _buildInfoRow('BHCODE', businessHub.bhcode, Icons.qr_code),
              SizedBox(height: 16.h),
              _buildInfoRow('Municipality', businessHub.municipality, Icons.location_city),
              SizedBox(height: 16.h),
              _buildInfoRow('Province', businessHub.province, Icons.map),
              SizedBox(height: 16.h),
              _buildInfoRow('Commission Rate', '${businessHub.commissionRate}%', Icons.percent),
              SizedBox(height: 16.h),
              _buildInfoRow('Territory', businessHub.territoryInfo, Icons.terrain),
              if (businessHub.managerName != null) ...[
                SizedBox(height: 16.h),
                _buildInfoRow('Manager', businessHub.managerName!, Icons.person),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.lagonaPrimaryOrange, size: 20.w),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppTheme.neutral500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.lagonaDeepBlack,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccountManagement(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account Management',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: LagonaActionCard(
                title: 'Balance History',
                description: 'View transactions',
                icon: Icons.history,
                onTap: () {
                  _showInfoDialog(
                    'Balance History',
                    'View your complete transaction history and balance changes.',
                  );
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaActionCard(
                title: 'Top-up History',
                description: 'Past load requests',
                icon: Icons.receipt,
                onTap: () {
                  _showInfoDialog(
                    'Top-up History',
                    'Review all your top-up requests and bonus earnings.',
                  );
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: LagonaStatCard(
                title: 'Initial Balance',
                value: businessHub.formattedInitialBalance,
                subtitle: 'Starting amount',
                icon: Icons.account_balance,
                iconColor: AppTheme.info,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Account Age',
                value: '${_calculateDaysSince(businessHub.createdAt)} days',
                subtitle: 'Since creation',
                icon: Icons.schedule,
                iconColor: AppTheme.neutral600,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        
        _buildFinancialSummary(businessHub),
      ],
    );
  }

  Widget _buildFinancialSummary(businessHub) {
    return LagonaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Financial Summary',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Balance',
                style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
              ),
              Text(
                businessHub.formattedBalance,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lagonaPrimaryOrange,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Earned',
                style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
              ),
              Text(
                businessHub.formattedTotalRevenue,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.success,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Commission Rate',
                style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
              ),
              Text(
                '50%',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.info,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings & Preferences',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 16.h),
        LagonaCard(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.notifications, color: AppTheme.lagonaPrimaryOrange),
                title: Text(
                  'Notifications',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Manage push notifications',
                  style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 16.w),
                onTap: () {
                  _showInfoDialog(
                    'Notifications',
                    'Configure your notification preferences for orders, top-ups, and system alerts.',
                  );
                },
              ),
              Divider(color: AppTheme.neutral200),
              ListTile(
                leading: Icon(Icons.security, color: AppTheme.success),
                title: Text(
                  'Security',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Password and security settings',
                  style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 16.w),
                onTap: () {
                  _showInfoDialog(
                    'Security Settings',
                    'Change your password, enable 2FA, and manage security settings.',
                  );
                },
              ),
              Divider(color: AppTheme.neutral200),
              ListTile(
                leading: Icon(Icons.business_center, color: AppTheme.info),
                title: Text(
                  'Business Settings',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Manage business hub preferences',
                  style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 16.w),
                onTap: () {
                  _showInfoDialog(
                    'Business Settings',
                    'Configure business hub operational settings and preferences.',
                  );
                },
              ),
              Divider(color: AppTheme.neutral200),
              ListTile(
                leading: Icon(Icons.help_outline, color: AppTheme.warning),
                title: Text(
                  'Help & Support',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Get help and contact support',
                  style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 16.w),
                onTap: () {
                  _showInfoDialog(
                    'Help & Support',
                    'Access help resources, FAQs, and contact our support team.',
                  );
                },
              ),
              Divider(color: AppTheme.neutral200),
              ListTile(
                leading: Icon(Icons.logout, color: AppTheme.error),
                title: Text(
                  'Sign Out',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.error,
                  ),
                ),
                subtitle: Text(
                  'Sign out of your account',
                  style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                ),
                trailing: Icon(Icons.arrow_forward_ios, size: 16.w),
                onTap: widget.onLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _calculateDaysSince(DateTime date) {
    return DateTime.now().difference(date).inDays;
  }

  void _showInfoDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          content: Text(
            message,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'OK',
                style: TextStyle(
                  color: AppTheme.lagonaPrimaryOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        );
      },
    );
  }
}