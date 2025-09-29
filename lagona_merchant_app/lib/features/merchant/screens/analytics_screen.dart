import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../providers/order/order_provider.dart';
import '../widgets/analytics_card.dart';
import '../widgets/sales_chart.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  String _selectedPeriod = 'Today';
  final List<String> _periods = ['Today', 'This Week', 'This Month', 'This Year'];

  @override
  Widget build(BuildContext context) {
    final orderStatistics = ref.watch(orderStatisticsProvider);

    return Scaffold(
      backgroundColor: AppTheme.neutral100,
      appBar: AppBar(
        backgroundColor: AppTheme.lagonaPureWhite,
        elevation: 0,
        title: Text(
          'Analytics',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.calendar_month,
              color: AppTheme.lagonaDeepBlack,
              size: 24.sp,
            ),
            onSelected: (String period) {
              setState(() {
                _selectedPeriod = period;
              });
              // TODO: Implement period filtering
            },
            itemBuilder: (BuildContext context) {
              return _periods.map((String period) {
                return PopupMenuItem<String>(
                  value: period,
                  child: Text(period),
                );
              }).toList();
            },
          ),
          SizedBox(width: 16.w),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.lagonaPrimaryOrange,
        onRefresh: () async {
          await ref.read(orderStatisticsProvider.notifier).refresh();
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period selector
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppTheme.lagonaPureWhite,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.date_range,
                      color: AppTheme.lagonaPrimaryOrange,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      _selectedPeriod,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lagonaDeepBlack,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Key metrics
              orderStatistics.when(
                data: (stats) => _buildKeyMetrics(stats),
                loading: () => const Center(child: LagonaLoading()),
                error: (error, stack) => _buildErrorState(),
              ),
              SizedBox(height: 24.h),

              // Sales chart section
              Text(
                'Revenue Trend',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lagonaDeepBlack,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                height: 200.h,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppTheme.lagonaPureWhite,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      offset: const Offset(0, 2),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: orderStatistics.when(
                  data: (stats) => SalesChart(data: _generateChartData(stats)),
                  loading: () => const Center(child: LagonaLoading()),
                  error: (error, stack) => _buildChartError(),
                ),
              ),
              SizedBox(height: 24.h),

              // Popular items section
              Text(
                'Top Performing Items',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lagonaDeepBlack,
                ),
              ),
              SizedBox(height: 16.h),
              _buildTopItems(),
              SizedBox(height: 24.h),

              // Order status breakdown
              Text(
                'Order Status Breakdown',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lagonaDeepBlack,
                ),
              ),
              SizedBox(height: 16.h),
              orderStatistics.when(
                data: (stats) => _buildOrderStatusBreakdown(stats),
                loading: () => const Center(child: LagonaLoading()),
                error: (error, stack) => _buildErrorState(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKeyMetrics(Map<String, dynamic> stats) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12.h,
      crossAxisSpacing: 12.w,
      childAspectRatio: 1.3,
      children: [
        AnalyticsCard(
          title: 'Total Revenue',
          value: '₱' + (stats['revenue_today'] ?? 0).toStringAsFixed(2),
          subtitle: '$_selectedPeriod',
          icon: Icons.attach_money,
          color: AppTheme.success,
          trend: '+12.5%',
          isPositive: true,
        ),
        AnalyticsCard(
          title: 'Total Orders',
          value: (stats['today_orders'] ?? 0).toString(),
          subtitle: '$_selectedPeriod',
          icon: Icons.shopping_cart,
          color: AppTheme.lagonaPrimaryOrange,
          trend: '+8.3%',
          isPositive: true,
        ),
        AnalyticsCard(
          title: 'Avg Order Value',
          value: '₱' + _calculateAvgOrderValue(stats).toStringAsFixed(2),
          subtitle: '$_selectedPeriod',
          icon: Icons.trending_up,
          color: AppTheme.info,
          trend: '+3.7%',
          isPositive: true,
        ),
        AnalyticsCard(
          title: 'Completion Rate',
          value: _calculateCompletionRate(stats).toStringAsFixed(1) + '%',
          subtitle: '$_selectedPeriod',
          icon: Icons.check_circle,
          color: AppTheme.lagonaPrimaryYellow,
          trend: '-1.2%',
          isPositive: false,
        ),
      ],
    );
  }

  Widget _buildTopItems() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTopItemRow('Chicken Adobo', '45', '₱2,250'),
          Divider(color: AppTheme.neutral200),
          _buildTopItemRow('Beef Caldereta', '32', '₱1,920'),
          Divider(color: AppTheme.neutral200),
          _buildTopItemRow('Pork Sisig', '28', '₱1,540'),
          Divider(color: AppTheme.neutral200),
          _buildTopItemRow('Lechon Kawali', '22', '₱1,210'),
        ],
      ),
    );
  }

  Widget _buildTopItemRow(String itemName, String orders, String revenue) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: AppTheme.neutral200,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.restaurant,
              size: 20.sp,
              color: AppTheme.neutral600,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  itemName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                ),
                Text(
                  '$orders orders',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.neutral600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            revenue,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderStatusBreakdown(Map<String, dynamic> stats) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          _buildStatusRow('Pending', stats['pending_orders'] ?? 0, AppTheme.warning),
          _buildStatusRow('Completed', stats['completed_orders'] ?? 0, AppTheme.success),
          _buildStatusRow('Active', (stats['today_orders'] ?? 0) - (stats['pending_orders'] ?? 0) - (stats['completed_orders'] ?? 0), AppTheme.info),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String status, int count, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            width: 12.w,
            height: 12.h,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              status,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.lagonaDeepBlack,
              ),
            ),
          ),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      height: 200.h,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48.sp,
              color: AppTheme.error,
            ),
            SizedBox(height: 16.h),
            Text(
              'Unable to load analytics',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.show_chart,
            size: 48.sp,
            color: AppTheme.neutral400,
          ),
          SizedBox(height: 12.h),
          Text(
            'Chart data unavailable',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
            ),
          ),
        ],
      ),
    );
  }

  double _calculateAvgOrderValue(Map<String, dynamic> stats) {
    final revenue = (stats['revenue_today'] ?? 0).toDouble();
    final orders = (stats['today_orders'] ?? 0);
    return orders > 0 ? revenue / orders : 0.0;
  }

  double _calculateCompletionRate(Map<String, dynamic> stats) {
    final totalOrders = (stats['today_orders'] ?? 0);
    final completedOrders = (stats['completed_orders'] ?? 0);
    return totalOrders > 0 ? (completedOrders / totalOrders) * 100 : 0.0;
  }

  List<Map<String, dynamic>> _generateChartData(Map<String, dynamic> stats) {
    // Mock data for chart - in real implementation, this would come from the backend
    return [
      {'day': 'Mon', 'revenue': 1500.0},
      {'day': 'Tue', 'revenue': 1800.0},
      {'day': 'Wed', 'revenue': 1200.0},
      {'day': 'Thu', 'revenue': 2100.0},
      {'day': 'Fri', 'revenue': 2800.0},
      {'day': 'Sat', 'revenue': 3200.0},
      {'day': 'Sun', 'revenue': 2500.0},
    ];
  }
}