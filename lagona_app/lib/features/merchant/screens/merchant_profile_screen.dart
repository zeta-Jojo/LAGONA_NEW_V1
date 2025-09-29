import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../providers/auth/auth_provider.dart';

class MerchantProfileScreen extends ConsumerWidget {
  const MerchantProfileScreen({super.key});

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
            // Profile header
            Center(
              child: Column(
                children: [
                  // Profile image
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.merchantAccent.withOpacity(0.1),
                      border: Border.all(
                        color: AppColors.merchantAccent,
                        width: 2,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/placeholder.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.merchantAccent,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(8),
                          child: const Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: AppDimensions.paddingL),
                  
                  // Business name
                  Text(
                    currentUser?.businessName ?? 'Your Restaurant',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  
                  const SizedBox(height: AppDimensions.paddingS),
                  
                  // Business type and status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.success,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Verified',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(width: 8),
                      
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.merchantAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                        ),
                        child: Text(
                          'Food & Beverages',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.merchantAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppDimensions.paddingXL),
            
            // Business Information
            Text(
              'Business Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: AppDimensions.paddingM),
            
            _buildProfileCard(
              context,
              children: [
                _buildInfoRow(
                  context,
                  icon: Icons.business,
                  label: 'Business Name',
                  value: currentUser?.businessName ?? 'Your Restaurant',
                ),
                const Divider(),
                _buildInfoRow(
                  context,
                  icon: Icons.person,
                  label: 'Owner Name',
                  value: currentUser?.fullName ?? 'John Smith',
                ),
                const Divider(),
                _buildInfoRow(
                  context,
                  icon: Icons.email,
                  label: 'Email Address',
                  value: currentUser?.email ?? 'restaurant@example.com',
                ),
                const Divider(),
                _buildInfoRow(
                  context,
                  icon: Icons.phone,
                  label: 'Phone Number',
                  value: currentUser?.phoneNumber ?? '+63 912 345 6789',
                ),
                const Divider(),
                _buildInfoRow(
                  context,
                  icon: Icons.location_on,
                  label: 'Business Address',
                  value: '123 Main Street, Makati City, Metro Manila',
                ),
              ],
            ),
            
            const SizedBox(height: AppDimensions.paddingL),
            
            // Account Settings
            Text(
              'Account Settings',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: AppDimensions.paddingM),
            
            _buildProfileCard(
              context,
              children: [
                _buildSettingsRow(
                  context,
                  icon: Icons.vpn_key,
                  label: 'Change Password',
                  onTap: () {},
                ),
                const Divider(),
                _buildSettingsRow(
                  context,
                  icon: Icons.notifications,
                  label: 'Notification Settings',
                  onTap: () {},
                ),
                const Divider(),
                _buildSettingsRow(
                  context,
                  icon: Icons.receipt_long,
                  label: 'Business Documents',
                  onTap: () {},
                ),
                const Divider(),
                _buildSettingsRow(
                  context,
                  icon: Icons.payment,
                  label: 'Payment Methods',
                  onTap: () {},
                ),
                const Divider(),
                _buildSettingsRow(
                  context,
                  icon: Icons.access_time,
                  label: 'Business Hours',
                  onTap: () {},
                ),
              ],
            ),
            
            const SizedBox(height: AppDimensions.paddingL),
            
            // Legal Information
            Text(
              'Legal Information',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            
            const SizedBox(height: AppDimensions.paddingM),
            
            _buildProfileCard(
              context,
              children: [
                _buildDocumentRow(
                  context,
                  icon: Icons.article,
                  label: 'DTI/SEC Registration',
                  status: 'Verified',
                  isVerified: true,
                ),
                const Divider(),
                _buildDocumentRow(
                  context,
                  icon: Icons.business_center,
                  label: 'Mayor\'s Permit',
                  status: 'Verified',
                  isVerified: true,
                ),
                const Divider(),
                _buildDocumentRow(
                  context,
                  icon: Icons.receipt,
                  label: 'BIR Certificate',
                  status: 'Pending',
                  isVerified: false,
                ),
                const Divider(),
                _buildDocumentRow(
                  context,
                  icon: Icons.health_and_safety,
                  label: 'Sanitary Permit',
                  status: 'Verified',
                  isVerified: true,
                ),
              ],
            ),
            
            const SizedBox(height: AppDimensions.paddingXL),
            
            // Support and Help
            Center(
              child: Column(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.help_outline),
                    label: const Text('Help & Support'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.merchantAccent,
                      side: BorderSide(color: AppColors.merchantAccent),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                  
                  const SizedBox(height: AppDimensions.paddingM),
                  
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Terms & Conditions',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: AppDimensions.paddingS),
                  
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Privacy Policy',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: AppDimensions.paddingXL),
                  
                  Text(
                    'LAGONA Express v1.0.0',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppDimensions.paddingXL),
          ],
        ),
      ),
    );
  }
  
  Widget _buildProfileCard(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingM),
        child: Column(
          children: children,
        ),
      ),
    );
  }
  
  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.merchantAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.merchantAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSettingsRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.merchantAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: AppColors.merchantAccent,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textLight,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDocumentRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String status,
    required bool isVerified,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isVerified ? AppColors.success : AppColors.warning).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isVerified ? AppColors.success : AppColors.warning,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isVerified ? Icons.check_circle : Icons.access_time,
                      size: 14,
                      color: isVerified ? AppColors.success : AppColors.warning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      status,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isVerified ? AppColors.success : AppColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: isVerified ? AppColors.textSecondary : AppColors.merchantAccent,
              side: BorderSide(
                color: isVerified ? AppColors.grey300 : AppColors.merchantAccent,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(isVerified ? 'View' : 'Upload'),
          ),
        ],
      ),
    );
  }
}