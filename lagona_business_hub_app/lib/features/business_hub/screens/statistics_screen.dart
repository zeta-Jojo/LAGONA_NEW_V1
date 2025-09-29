import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/lagona_card.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  final dynamic businessHub;

  const StatisticsScreen({
    super.key,
    required this.businessHub,
  });

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Analytics Dashboard',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w700,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          SizedBox(height: 24.h),
          
          _buildRevenueAnalytics(widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildPerformanceMetrics(widget.businessHub),
          SizedBox(height: 24.h),
          
          _buildTerritoryAnalytics(widget.businessHub),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Widget _buildRevenueAnalytics(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Revenue Analytics',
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
                title: 'Monthly Revenue',
                value: '₱45,250.00',
                subtitle: 'This month earnings',
                icon: Icons.calendar_month,
                iconColor: AppTheme.lagonaPrimaryOrange,
                showTrend: true,
                trendValue: 23.5,
                isPositiveTrend: true,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Average Daily',
                value: '₱1,508.00',
                subtitle: 'Per day commission',
                icon: Icons.today,
                iconColor: AppTheme.success,
                showTrend: true,
                trendValue: 8.2,
                isPositiveTrend: true,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        LagonaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Commission Breakdown',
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
                    'Business Hub (50%)',
                    style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                  ),
                  Text(
                    businessHub.formattedTotalRevenue,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lagonaDeepBlack,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Container(
                height: 4.h,
                decoration: BoxDecoration(
                  gradient: AppTheme.lagonaGradient,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceMetrics(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance Metrics',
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
                title: 'Avg Orders/Merchant',
                value: '${businessHub.averageOrdersPerMerchant.toStringAsFixed(1)}',
                subtitle: 'Per merchant daily',
                icon: Icons.store,
                iconColor: AppTheme.success,
                showTrend: true,
                trendValue: 5.7,
                isPositiveTrend: true,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Avg Orders/Rider',
                value: '${businessHub.averageOrdersPerRider.toStringAsFixed(1)}',
                subtitle: 'Per rider daily',
                icon: Icons.delivery_dining,
                iconColor: AppTheme.info,
                showTrend: true,
                trendValue: 12.3,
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
                title: 'Territory Coverage',
                value: '87%',
                subtitle: 'Municipality coverage',
                icon: Icons.map,
                iconColor: AppTheme.warning,
                showTrend: true,
                trendValue: 3.2,
                isPositiveTrend: true,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: LagonaStatCard(
                title: 'Growth Rate',
                value: '15.8%',
                subtitle: 'Monthly growth',
                icon: Icons.trending_up,
                iconColor: AppTheme.success,
                showTrend: true,
                trendValue: 15.8,
                isPositiveTrend: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTerritoryAnalytics(businessHub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Territory Analytics',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 16.h),
        LagonaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Loading Station Performance',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lagonaDeepBlack,
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(Icons.local_shipping, color: AppTheme.lagonaPrimaryOrange, size: 20.w),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      '${businessHub.activeLoadingStations} Active Loading Stations',
                      style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                    ),
                  ),
                  Text(
                    'All operational',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Icon(Icons.store, color: AppTheme.success, size: 20.w),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      '${businessHub.activeMerchants} Partner Merchants',
                      style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                    ),
                  ),
                  Text(
                    '94% active',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Icon(Icons.delivery_dining, color: AppTheme.info, size: 20.w),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      '${businessHub.totalRiders} Total Riders',
                      style: TextStyle(fontSize: 14.sp, color: AppTheme.neutral600),
                    ),
                  ),
                  Text(
                    '76% online',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.info,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),
        
        _buildMonthlyTrends(),
        SizedBox(height: 16.h),
        
        _buildWeeklyPerformance(),
        SizedBox(height: 16.h),
        
        _buildComparisonMetrics(businessHub),
      ],
    );
  }

  Widget _buildMonthlyTrends() {
    return LagonaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Revenue Trends',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 120.h,
            decoration: BoxDecoration(
              color: AppTheme.neutral50,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.trending_up,
                    size: 32.sp,
                    color: AppTheme.neutral400,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Revenue Chart',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppTheme.neutral500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Coming Soon',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppTheme.neutral400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyPerformance() {
    return Row(
      children: [
        Expanded(
          child: LagonaStatCard(
            title: 'This Week',
            value: '₱8,250.00',
            subtitle: 'Commission earned',
            icon: Icons.calendar_view_week,
            iconColor: AppTheme.lagonaPrimaryOrange,
            showTrend: true,
            trendValue: 12.5,
            isPositiveTrend: true,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: LagonaStatCard(
            title: 'Last Week',
            value: '₱7,340.00',
            subtitle: 'Previous period',
            icon: Icons.history,
            iconColor: AppTheme.info,
            showTrend: true,
            trendValue: -3.2,
            isPositiveTrend: false,
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonMetrics(businessHub) {
    return LagonaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Performance Comparison',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          SizedBox(height: 16.h),
          _buildComparisonRow('Orders vs Last Month', '456', '398', true),
          SizedBox(height: 12.h),
          _buildComparisonRow('Average Order Value', '₱285.50', '₱267.20', true),
          SizedBox(height: 12.h),
          _buildComparisonRow('Customer Satisfaction', '4.7/5', '4.5/5', true),
          SizedBox(height: 12.h),
          _buildComparisonRow('Delivery Success Rate', '94.2%', '91.8%', true),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String label, String current, String previous, bool isImproved) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Row(
          children: [
            Text(
              current,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lagonaDeepBlack,
              ),
            ),
            SizedBox(width: 8.w),
            Icon(
              isImproved ? Icons.arrow_upward : Icons.arrow_downward,
              size: 16.sp,
              color: isImproved ? AppTheme.success : AppTheme.error,
            ),
            SizedBox(width: 4.w),
            Text(
              previous,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppTheme.neutral500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}