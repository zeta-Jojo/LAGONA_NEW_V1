import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/lagona_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final dynamic user;
  final dynamic businessHub;
  final VoidCallback onLogout;

  const DashboardScreen({
    super.key,
    required this.user,
    required this.businessHub,
    required this.onLogout,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeHeader(widget.user, widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildFinancialOverview(widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildTerritoryManagement(widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildQuickActions(widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildRealTimeMonitoring(widget.businessHub),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader(user, businessHub) {
    final currentHour = DateTime.now().hour;
    String greeting = 'Good morning';
    if (currentHour >= 12 && currentHour < 17) {
      greeting = 'Good afternoon';
    } else if (currentHour >= 17) {
      greeting = 'Good evening';
    }

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: AppTheme.lagonaGradient,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting,',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppTheme.lagonaPureWhite.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  user?.fullName ?? 'Business Hub Manager',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.lagonaPureWhite,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${businessHub.municipality}, ${businessHub.province}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppTheme.lagonaPureWhite.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppTheme.lagonaPureWhite.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.business,
              size: 32.w,
              color: AppTheme.lagonaPureWhite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialOverview(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Financial Overview',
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
              child: LagonaStatCard(
                title: 'Current Balance',
                value: businessHub.formattedBalance,
                subtitle: 'Available for distribution',
                icon: Icons.account_balance_wallet,
                iconColor: AppTheme.lagonaPrimaryOrange,
                onTap: () {
                  // Navigate to balance details
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Commission Rate',
                value: '50%',
                subtitle: 'Business Hub earnings',
                icon: Icons.percent,
                iconColor: AppTheme.success,
                showTrend: false,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: LagonaStatCard(
                title: 'Total Revenue',
                value: businessHub.formattedTotalRevenue,
                subtitle: 'All-time earnings',
                icon: Icons.trending_up,
                iconColor: AppTheme.success,
                showTrend: true,
                trendValue: 12.5,
                isPositiveTrend: true,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Weekly Earnings',
                value: '₱8,250.00',
                subtitle: 'Last 7 days',
                icon: Icons.calendar_view_week,
                iconColor: AppTheme.lagonaPrimaryOrange,
                showTrend: true,
                trendValue: 8.3,
                isPositiveTrend: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTerritoryManagement(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Territory Management',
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
              child: LagonaStatCard(
                title: 'Loading Stations',
                value: '${businessHub.activeLoadingStations}',
                subtitle: 'Active in territory',
                icon: Icons.local_shipping,
                iconColor: AppTheme.lagonaPrimaryOrange,
                onTap: () {
                  // Navigate to loading stations list
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Merchants',
                value: '${businessHub.activeMerchants}',
                subtitle: 'Business partners',
                icon: Icons.store,
                iconColor: AppTheme.success,
                onTap: () {
                  // Navigate to merchants list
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
                title: 'Total Riders',
                value: '${businessHub.totalRiders}',
                subtitle: 'Across all stations',
                icon: Icons.delivery_dining,
                iconColor: AppTheme.info,
                onTap: () {
                  // Navigate to riders overview
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Territory',
                value: businessHub.municipality,
                subtitle: businessHub.province,
                icon: Icons.location_on,
                iconColor: AppTheme.warning,
                onTap: () {
                  // Navigate to territory map
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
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
                title: 'Create Loading Station',
                description: 'Add new area management',
                icon: Icons.add_location,
                onTap: () {
                  // Navigate to create loading station
                  _showCreateLoadingStationDialog();
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaActionCard(
                title: 'Request Top-up',
                description: 'Load with 50% bonus',
                icon: Icons.account_balance_wallet,
                badge: '50%',
                badgeColor: AppTheme.success,
                onTap: () {
                  // Navigate to top-up request
                  _showTopUpDialog(businessHub);
                },
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: LagonaActionCard(
                title: 'Territory Map',
                description: 'View coverage area',
                icon: Icons.map,
                onTap: () {
                  // Navigate to territory map
                  _showTerritoryMap(businessHub);
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaActionCard(
                title: 'BHCODE Manager',
                description: 'Generate QR codes',
                icon: Icons.qr_code,
                onTap: () {
                  // Navigate to BHCODE management
                  _showBHCodeManager(businessHub);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRealTimeMonitoring(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Real-time Monitoring',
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
              child: LagonaStatCard(
                title: 'Today\'s Orders',
                value: '${businessHub.totalOrders}',
                subtitle: 'Processed in territory',
                icon: Icons.receipt_long,
                iconColor: AppTheme.lagonaPrimaryOrange,
                showTrend: true,
                trendValue: 15.2,
                isPositiveTrend: true,
                onTap: () {
                  // Navigate to orders list
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Completion Rate',
                value: '94.2%',
                subtitle: 'Successful deliveries',
                icon: Icons.check_circle,
                iconColor: AppTheme.success,
                showTrend: true,
                trendValue: 2.1,
                isPositiveTrend: true,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: LagonaStatCard(
                title: 'Active Riders',
                value: '23',
                subtitle: 'Currently online',
                icon: Icons.online_prediction,
                iconColor: AppTheme.info,
                onTap: () {
                  // Navigate to active riders
                },
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Commission Today',
                value: '₱2,475.00',
                subtitle: 'Earned from deliveries',
                icon: Icons.monetization_on,
                iconColor: AppTheme.success,
                showTrend: true,
                trendValue: 18.7,
                isPositiveTrend: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showCreateLoadingStationDialog() {
    _showInfoDialog(
      'Create Loading Station',
      'This feature will allow you to create a new Loading Station in your territory with LSCODE generation.',
    );
  }

  void _showTopUpDialog(businessHub) {
    _showInfoDialog(
      'Request Top-up',
      'Load funds with 50% bonus. Example: Load ₱5,000 → Get ₱7,500 credited to your account.',
    );
  }

  void _showTerritoryMap(businessHub) {
    _showInfoDialog(
      'Territory Map',
      'View your municipality coverage area: ${businessHub.municipality}, ${businessHub.province}',
    );
  }

  void _showBHCodeManager(businessHub) {
    _showInfoDialog(
      'BHCODE Manager',
      'Your Business Hub Code: ${businessHub.bhcode}. Generate QR codes for Loading Station connections.',
    );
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