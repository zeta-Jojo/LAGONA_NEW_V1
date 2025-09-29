import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../../../services/mock/dynamic_mock_order_service.dart';

class RiderEarningsScreen extends ConsumerStatefulWidget {
  const RiderEarningsScreen({super.key});

  @override
  ConsumerState<RiderEarningsScreen> createState() =>
      _RiderEarningsScreenState();
}

class _RiderEarningsScreenState extends ConsumerState<RiderEarningsScreen>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _earningsSubTabController;

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 2, vsync: this);
    _earningsSubTabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _earningsSubTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statistics = DynamicMockOrderService.getOrderStatistics();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() {});
            HapticFeedback.lightImpact();
          },
          child: Column(
            children: [
              // Header
              _buildHeader(statistics),

              // Main Tabs
              _buildMainTabBar(),

              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _mainTabController,
                  children: [
                    _buildEarningsTab(statistics),
                    _buildBalanceTab(statistics),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> statistics) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Row(
            children: [
              Text(
                'My',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                  fontSize: 28.sp,
                ),
              ),
              Text(
                ' Earnings',
                style: TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.bold,
                  fontSize: 28.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'Track your delivery commissions and operational balance',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsCard(Map<String, dynamic> statistics) {
    final totalEarnings = statistics['totalEarnings'] ?? 0.0;
    final todayEarnings = DynamicMockOrderService.getOrderHistory()
        .where(
          (order) =>
              order.deliveredAt != null &&
              order.deliveredAt!.day == DateTime.now().day,
        )
        .fold<double>(0.0, (sum, order) => sum + order.riderCommission);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.success, AppColors.success.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.25),
            blurRadius: 15.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.paid, color: Colors.white, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                'Commission Earnings',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  '18%',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'PHP ${totalEarnings.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.0,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Total earned from deliveries',
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    Text(
                      'PHP ${todayEarnings.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceCard(Map<String, dynamic> statistics) {
    // Mock balance data - in real app this would come from a separate balance service
    final currentBalance = 450.0; // Available balance for operations
    final lastTopupAmount = 500.0; // Last top-up received
    final balanceStatus = currentBalance > 200.0 ? 'Good' : 'Low';
    final statusColor = currentBalance > 200.0
        ? AppColors.success
        : AppColors.warning;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.info,
                size: 24.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Operational Balance',
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  balanceStatus,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'PHP ${currentBalance.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              height: 1.0,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'Required to receive and accept orders',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last Top-up',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'PHP ${lastTopupAmount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => _showTopupDialog(),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: currentBalance < 200.0
                        ? AppColors.warning
                        : AppColors.info,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    currentBalance < 200.0 ? 'Top-up Needed' : 'Request Top-up',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _mainTabController,
        indicatorColor: AppColors.success,
        labelColor: AppColors.success,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 16.sp,
        ),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.paid, size: 20.sp),
                SizedBox(width: 6.w),
                Text('Earnings'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance_wallet_outlined, size: 20.sp),
                SizedBox(width: 6.w),
                Text('Balance'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsSubTabBar() {
    return Container(
      color: AppColors.background,
      child: TabBar(
        controller: _earningsSubTabController,
        indicatorColor: AppColors.success,
        labelColor: AppColors.success,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.sp),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 14.sp,
        ),
        tabs: [
          Tab(text: 'Today'),
          Tab(text: 'This Week'),
          Tab(text: 'This Month'),
        ],
      ),
    );
  }

  Widget _buildEarningsTab(Map<String, dynamic> statistics) {
    return Column(
      children: [
        // Top spacing from header
        SizedBox(height: 20.h),

        // Earnings Card
        _buildEarningsCard(statistics),

        // Bottom spacing to sub-tabs
        SizedBox(height: 16.h),

        // Earnings Sub Tabs
        _buildEarningsSubTabBar(),

        // Sub Tab Content
        Expanded(
          child: TabBarView(
            controller: _earningsSubTabController,
            children: [
              _buildTodayEarningsView(statistics),
              _buildWeekView(statistics),
              _buildMonthView(statistics),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceTab(Map<String, dynamic> statistics) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildBalanceCard(statistics),
          SizedBox(height: 20.h),
          _buildTopupHistoryCard(),
          SizedBox(height: 20.h),
          _buildBalanceManagementCard(),
        ],
      ),
    );
  }

  Widget _buildTodayEarningsView(Map<String, dynamic> statistics) {
    final todayOrders = DynamicMockOrderService.getOrderHistory()
        .where(
          (order) =>
              order.deliveredAt != null &&
              order.deliveredAt!.day == DateTime.now().day,
        )
        .toList();
    final todayEarnings = todayOrders.fold<double>(
      0.0,
      (sum, order) => sum + order.riderCommission,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEarningsStatsCard('Today', todayEarnings, todayOrders.length),
          SizedBox(height: 20.h),
          _buildCommissionInfoCard(),
          SizedBox(height: 20.h),
          _buildTodayTransactions(todayOrders),
        ],
      ),
    );
  }

  Widget _buildWeekView(Map<String, dynamic> statistics) {
    final weekOrders = DynamicMockOrderService.getOrderHistory().where((order) {
      if (order.deliveredAt == null) return false;
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      return order.deliveredAt!.isAfter(startOfWeek);
    }).toList();
    final weekEarnings = weekOrders.fold<double>(
      0.0,
      (sum, order) => sum + order.riderCommission,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEarningsStatsCard('This Week', weekEarnings, weekOrders.length),
          SizedBox(height: 20.h),
          _buildWeeklyBreakdown(weekOrders),
          SizedBox(height: 20.h),
          _buildCommissionInfoCard(),
        ],
      ),
    );
  }

  Widget _buildMonthView(Map<String, dynamic> statistics) {
    final monthOrders = DynamicMockOrderService.getOrderHistory().where((
      order,
    ) {
      if (order.deliveredAt == null) return false;
      final now = DateTime.now();
      return order.deliveredAt!.month == now.month &&
          order.deliveredAt!.year == now.year;
    }).toList();
    final monthEarnings = monthOrders.fold<double>(
      0.0,
      (sum, order) => sum + order.riderCommission,
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEarningsStatsCard(
            'This Month',
            monthEarnings,
            monthOrders.length,
          ),
          SizedBox(height: 20.h),
          _buildMonthlyBreakdown(monthOrders),
          SizedBox(height: 20.h),
          _buildCommissionInfoCard(),
        ],
      ),
    );
  }

  Widget _buildEarningsStatsCard(
    String period,
    double earnings,
    int deliveries,
  ) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$period Earnings',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'PHP ${earnings.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'From $deliveries deliveries',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.trending_up,
              color: AppColors.success,
              size: 24.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionInfoCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.info, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'Commission Structure',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildCommissionRow(
            'Base Delivery Fee',
            'PHP 65',
            AppColors.textSecondary,
          ),
          _buildCommissionRow(
            'Per Kilometer',
            'PHP 10',
            AppColors.textSecondary,
          ),
          Divider(height: 24.h),
          _buildCommissionRow('Your Commission', '18%', AppColors.success),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              'Example: 3km delivery = PHP 95 total fee\nYour earnings = PHP 17.10 (18%)',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.info,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommissionRow(String label, String value, Color valueColor) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayTransactions(List orders) {
    final mockTransactions = [
      {
        'type': 'delivery',
        'desc': 'Delivery Commission',
        'amount': 17.10,
        'time': '2 hours ago',
      },
      {
        'type': 'delivery',
        'desc': 'Delivery Commission',
        'amount': 13.50,
        'time': '4 hours ago',
      },
      {
        'type': 'topup',
        'desc': 'Loading Station Top-up',
        'amount': 500.0,
        'time': '6 hours ago',
      },
    ];

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today\'s Transactions',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),

          ...mockTransactions.map(
            (transaction) => _buildTransactionItem(
              transaction['type'] as String,
              transaction['desc'] as String,
              transaction['amount'] as double,
              transaction['time'] as String,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBreakdown(List orders) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Breakdown',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),

          _buildDayRow('Monday', 3, 51.30),
          _buildDayRow('Tuesday', 5, 85.50),
          _buildDayRow('Wednesday', 4, 68.40),
          _buildDayRow('Thursday', 6, 102.60),
          _buildDayRow('Friday', 8, 136.80),
          _buildDayRow('Saturday', 7, 119.70),
          _buildDayRow('Sunday', 2, 34.20),
        ],
      ),
    );
  }

  Widget _buildMonthlyBreakdown(List orders) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Summary',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 16.h),

          _buildSummaryRow('Total Deliveries', orders.length.toString()),
          _buildSummaryRow(
            'Average per Day',
            (orders.length / 30).toStringAsFixed(1),
          ),
          _buildSummaryRow('Best Day', 'Friday (8 deliveries)'),
          _buildSummaryRow('Commission Rate', '18%'),
        ],
      ),
    );
  }

  Widget _buildDayRow(String day, int deliveries, double earnings) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            day,
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
          Text(
            '$deliveries deliveries',
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
          Text(
            'PHP ${earnings.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(
    String type,
    String description,
    double amount,
    String time,
  ) {
    final isTopup = type == 'topup';
    final iconData = isTopup ? Icons.add_circle : Icons.delivery_dining;
    final iconColor = isTopup ? AppColors.info : AppColors.success;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(iconData, color: iconColor, size: 16.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+PHP ${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopupHistoryCard() {
    final mockTopupHistory = [
      {'date': '2024-01-20', 'amount': 500.0, 'status': 'Completed'},
      {'date': '2024-01-18', 'amount': 300.0, 'status': 'Completed'},
      {'date': '2024-01-15', 'amount': 200.0, 'status': 'Completed'},
      {'date': '2024-01-12', 'amount': 400.0, 'status': 'Completed'},
    ];

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, color: AppColors.info, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'Top-up History',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          ...mockTopupHistory
              .take(3)
              .map(
                (topup) => _buildTopupHistoryItem(
                  topup['date'] as String,
                  topup['amount'] as double,
                  topup['status'] as String,
                ),
              ),

          if (mockTopupHistory.length > 3)
            TextButton(
              onPressed: () {
                // Navigate to full history
              },
              child: Text(
                'View All History',
                style: TextStyle(
                  color: AppColors.riderPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopupHistoryItem(String date, double amount, String status) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.add_circle,
              color: AppColors.success,
              size: 16.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Top-up from Loading Station',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+PHP ${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceManagementCard() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet,
                color: AppColors.riderPrimary,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Balance Management',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Request Top-up Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showTopupDialog,
              icon: Icon(Icons.add_circle, size: 18.sp),
              label: Text(
                'Request Top-up',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.riderPrimary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
          ),

          SizedBox(height: 12.h),

          // Info Card
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.info, size: 16.sp),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Maintain sufficient balance to receive orders. Top-up requests are processed by your assigned Loading Station.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.info,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showTopupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.add_circle, color: AppColors.info),
            SizedBox(width: 8.w),
            Text(
              'Request Top-up',
              style: TextStyle(
                color: AppColors.info,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Request funds from your assigned Loading Station. Your balance is required to continue receiving and accepting delivery orders.',
              style: TextStyle(fontSize: 14.sp),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.warning,
                    size: 16.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Balance Required: Sufficient balance is needed to remain active and receive orders.',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'Direct Transfer: Request PHP 500 → Receive PHP 500\nNo fees or deductions for rider top-ups',
                style: TextStyle(fontSize: 12.sp, color: AppColors.info),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Top-up request sent to Loading Station'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.info,
              foregroundColor: Colors.white,
            ),
            child: Text('Request'),
          ),
        ],
      ),
    );
  }
}
