import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../onboarding/landing_screen.dart';

class RiderProfileScreen extends ConsumerWidget {
  const RiderProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rider profile header
            _buildProfileHeader(context, currentUser),
            const SizedBox(height: AppDimensions.paddingXL),
            
            // Account section
            _buildSectionHeader(context, 'Account'),
            const SizedBox(height: AppDimensions.paddingM),
            _buildMenuOption(
              context: context,
              icon: Icons.person_outline,
              title: 'Personal Information',
              subtitle: 'Update your profile details',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.motorcycle_outlined,
              title: 'Vehicle Information',
              subtitle: 'Update your vehicle details',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.qr_code,
              title: 'RCODE Management',
              subtitle: 'View and share your rider code',
              trailing: currentUser?.rcode ?? 'R-LS001-001',
              onTap: () {},
            ),
            
            // Earnings section
            const SizedBox(height: AppDimensions.paddingL),
            _buildSectionHeader(context, 'Earnings & Performance'),
            const SizedBox(height: AppDimensions.paddingM),
            _buildMenuOption(
              context: context,
              icon: Icons.account_balance_wallet_outlined,
              title: 'Payment Settings',
              subtitle: 'Manage your earnings and payouts',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.star_outline,
              title: 'Performance Rating',
              subtitle: 'View your customer ratings',
              trailing: '4.8',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.insights_outlined,
              title: 'Statistics & Analytics',
              subtitle: 'View detailed performance metrics',
              onTap: () {},
            ),
            
            // Loading Station section
            const SizedBox(height: AppDimensions.paddingL),
            _buildSectionHeader(context, 'Loading Station'),
            const SizedBox(height: AppDimensions.paddingM),
            _buildMenuOption(
              context: context,
              icon: Icons.location_city_outlined,
              title: 'My Loading Station',
              subtitle: 'View your assigned station',
              trailing: currentUser?.lscode ?? 'LS001',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.electric_bolt_outlined,
              title: 'Top-up Requests',
              subtitle: 'Request balance from your station',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.message_outlined,
              title: 'Contact Loading Station',
              subtitle: 'Get in touch with your manager',
              onTap: () {},
            ),
            
            // Settings section
            const SizedBox(height: AppDimensions.paddingL),
            _buildSectionHeader(context, 'Settings'),
            const SizedBox(height: AppDimensions.paddingM),
            _buildMenuOption(
              context: context,
              icon: Icons.notifications_outlined,
              title: 'Notification Preferences',
              subtitle: 'Manage your notifications',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.language_outlined,
              title: 'Language',
              subtitle: 'Change app language',
              trailing: 'English',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.dark_mode_outlined,
              title: 'App Theme',
              subtitle: 'Change app appearance',
              trailing: 'Light',
              onTap: () {},
            ),
            
            // Support section
            const SizedBox(height: AppDimensions.paddingL),
            _buildSectionHeader(context, 'Support'),
            const SizedBox(height: AppDimensions.paddingM),
            _buildMenuOption(
              context: context,
              icon: Icons.help_outline,
              title: 'Help Center',
              subtitle: 'Get support and FAQ',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.policy_outlined,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              onTap: () {},
            ),
            _buildMenuOption(
              context: context,
              icon: Icons.assignment_outlined,
              title: 'Terms of Service',
              subtitle: 'Read our terms and conditions',
              onTap: () {},
            ),
            
            // Account Actions
            const SizedBox(height: AppDimensions.paddingXL),
            Center(
              child: OutlinedButton.icon(
                onPressed: () => _showLogoutDialog(context, ref),
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
            
            const SizedBox(height: AppDimensions.paddingXL),
            
            // App Version
            Center(
              child: Text(
                'Version 1.0.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textLight,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXL),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, currentUser) {
    return Column(
      children: [
        Center(
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.riderAccent.withOpacity(0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.riderAccent.withOpacity(0.3),
                        width: 3,
                      ),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 50,
                      color: AppColors.riderAccent,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.riderAccent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.motorcycle,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingM),
              Text(
                currentUser?.fullName ?? 'Rider Name',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                currentUser?.email ?? 'rider@example.com',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.success.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 16,
                      color: AppColors.success,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Online',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.paddingM),
              TextButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('Edit Profile'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.riderAccent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.paddingM),
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingM),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildProfileStat(
                context,
                '185',
                'Deliveries',
                Icons.delivery_dining,
              ),
              _buildProfileStat(
                context,
                '4.8',
                'Rating',
                Icons.star,
              ),
              _buildProfileStat(
                context,
                '₱1,250',
                'Balance',
                Icons.account_balance_wallet,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfileStat(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.riderAccent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppColors.riderAccent,
            size: 20,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMenuOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    String? trailing,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.radiusM),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.grey200,
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.riderAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.riderAccent,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.grey100,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  trailing,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.grey400,
                size: 16,
              ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out from your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(authProvider.notifier).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LandingScreen()),
                (route) => false,
              );
            },
            child: Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}