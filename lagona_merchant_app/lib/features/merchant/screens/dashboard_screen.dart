import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../providers/merchant/merchant_provider.dart';
import '../../../providers/auth/auth_provider.dart';
import '../widgets/statistics_card.dart';
import '../widgets/quick_action_grid.dart';
import '../widgets/recent_orders_list.dart';
import '../../../shared/widgets/operating_hours_display.dart';
import 'operating_hours_screen.dart';

class MerchantDashboardScreen extends ConsumerStatefulWidget {
  const MerchantDashboardScreen({super.key});

  @override
  ConsumerState<MerchantDashboardScreen> createState() => _MerchantDashboardScreenState();
}

class _MerchantDashboardScreenState extends ConsumerState<MerchantDashboardScreen> {
  Map<String, dynamic> _statistics = {};
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    final merchant = ref.read(merchantProvider);
    if (merchant?.id != null) {
      final service = ref.read(merchantServiceProvider);
      final stats = await service.getMerchantStatistics(merchant!.id!);
      if (mounted) {
        setState(() {
          _statistics = stats;
          _isLoadingStats = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final merchant = ref.watch(merchantProvider);
    final merchantStatus = ref.watch(merchantStatusProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppTheme.neutral100,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.lagonaPrimaryOrange,
          onRefresh: () async {
            await _loadStatistics();
            if (user != null) {
              await ref.read(merchantNotifierProvider.notifier).loadMerchantProfile(user.id);
            }
          },
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 120.h,
                floating: false,
                pinned: true,
                backgroundColor: AppTheme.lagonaPureWhite,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: EdgeInsets.only(left: 24.w, bottom: 16.h),
                  title: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back!',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppTheme.neutral600,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        merchant?.businessName ?? 'Merchant',
                        style: TextStyle(
                          fontSize: 18.sp,
                          color: AppTheme.lagonaDeepBlack,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                actions: [
                  // Notification Icon
                  IconButton(
                    icon: Stack(
                      children: [
                        Icon(
                          Icons.notifications_outlined,
                          color: AppTheme.lagonaDeepBlack,
                          size: 24.sp,
                        ),
                        if (_statistics['pending_orders'] != null && _statistics['pending_orders'] > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: AppTheme.error,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${_statistics['pending_orders']}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    onPressed: () {
                      // Navigate to notifications
                    },
                  ),
                  SizedBox(width: 16.w),
                ],
              ),

              // Status Banner (if not active)
              if (merchantStatus != MerchantStatus.active)
                SliverToBoxAdapter(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: _getStatusColor(merchantStatus).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: _getStatusColor(merchantStatus),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _getStatusIcon(merchantStatus),
                          color: _getStatusColor(merchantStatus),
                          size: 24.sp,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getStatusTitle(merchantStatus),
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(merchantStatus),
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                _getStatusMessage(merchantStatus),
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppTheme.neutral600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Today's Statistics
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 24.h),
                      Text(
                        "Today's Overview",
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                      SizedBox(height: 16.h),

                      // Statistics Grid
                      if (_isLoadingStats)
                        const Center(child: LagonaLoading())
                      else
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 12.h,
                          crossAxisSpacing: 12.w,
                          childAspectRatio: 1.4,
                          children: [
                            StatisticsCard(
                              title: 'Total Orders',
                              value: '${_statistics['today_orders'] ?? 0}',
                              icon: Icons.shopping_bag_outlined,
                              color: AppTheme.lagonaPrimaryOrange,
                              trend: '+12%',
                            ),
                            StatisticsCard(
                              title: 'Revenue',
                              value: '₱${(_statistics['revenue_today'] ?? 0).toStringAsFixed(2)}',
                              icon: Icons.trending_up,
                              color: AppTheme.success,
                              trend: '+8%',
                            ),
                            StatisticsCard(
                              title: 'Pending',
                              value: '${_statistics['pending_orders'] ?? 0}',
                              icon: Icons.pending_actions,
                              color: AppTheme.warning,
                            ),
                            StatisticsCard(
                              title: 'Completed',
                              value: '${_statistics['completed_orders'] ?? 0}',
                              icon: Icons.check_circle_outline,
                              color: AppTheme.info,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 32.h),
                      Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      QuickActionGrid(
                        isOpen: merchant?.isOpen ?? false,
                        acceptingOrders: merchant?.acceptingOrders ?? false,
                        onToggleOpen: (value) {
                          // Toggle restaurant open/closed
                        },
                        onToggleAcceptingOrders: (value) {
                          // Toggle accepting orders
                        },
                        onMenuManagement: () {
                          // Navigate to menu management
                        },
                        onViewAnalytics: () {
                          // Navigate to analytics
                        },
                      ),

                      // Operating Hours Display
                      if (merchant != null) ...[
                        SizedBox(height: 24.h),
                        Text(
                          'Operating Hours',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.lagonaDeepBlack,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        OperatingHoursDisplay(
                          merchant: merchant,
                          showFullSchedule: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const OperatingHoursScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Recent Orders
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 32.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Orders',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.lagonaDeepBlack,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              // Navigate to all orders
                            },
                            child: Text(
                              'View All',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.lagonaPrimaryOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      if (_statistics['recent_orders'] != null &&
                          (_statistics['recent_orders'] as List).isNotEmpty)
                        RecentOrdersList(
                          orders: _statistics['recent_orders'] as List,
                        )
                      else
                        Container(
                          padding: EdgeInsets.all(32.w),
                          decoration: BoxDecoration(
                            color: AppTheme.lagonaPureWhite,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.receipt_long_outlined,
                                  size: 48.sp,
                                  color: AppTheme.neutral400,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  'No orders yet today',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: AppTheme.neutral600,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Orders will appear here once customers start ordering',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppTheme.neutral500,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      SizedBox(height: 100.h), // Bottom padding for navigation
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(MerchantStatus status) {
    switch (status) {
      case MerchantStatus.active:
        return AppTheme.success;
      case MerchantStatus.pendingApproval:
        return AppTheme.warning;
      case MerchantStatus.inactive:
        return AppTheme.neutral500;
      case MerchantStatus.suspended:
        return AppTheme.error;
      case MerchantStatus.rejected:
        return AppTheme.error;
      default:
        return AppTheme.info;
    }
  }

  IconData _getStatusIcon(MerchantStatus status) {
    switch (status) {
      case MerchantStatus.active:
        return Icons.check_circle;
      case MerchantStatus.pendingApproval:
        return Icons.hourglass_empty;
      case MerchantStatus.inactive:
        return Icons.pause_circle;
      case MerchantStatus.suspended:
        return Icons.block;
      case MerchantStatus.rejected:
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusTitle(MerchantStatus status) {
    switch (status) {
      case MerchantStatus.active:
        return 'Active';
      case MerchantStatus.pendingApproval:
        return 'Pending Approval';
      case MerchantStatus.inactive:
        return 'Inactive';
      case MerchantStatus.suspended:
        return 'Suspended';
      case MerchantStatus.rejected:
        return 'Application Rejected';
      default:
        return 'Not Registered';
    }
  }

  String _getStatusMessage(MerchantStatus status) {
    switch (status) {
      case MerchantStatus.pendingApproval:
        return 'Your application is being reviewed. We\'ll notify you once approved.';
      case MerchantStatus.inactive:
        return 'Your restaurant is currently inactive. Contact support for assistance.';
      case MerchantStatus.suspended:
        return 'Your account has been suspended. Please contact support.';
      case MerchantStatus.rejected:
        return 'Your application was rejected. Please review the requirements and try again.';
      case MerchantStatus.notRegistered:
        return 'Complete your registration to start accepting orders.';
      default:
        return '';
    }
  }
}