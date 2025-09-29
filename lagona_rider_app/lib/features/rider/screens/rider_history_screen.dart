import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/order/order_model.dart';
import '../../../services/mock/dynamic_mock_order_service.dart';

class RiderHistoryScreen extends ConsumerStatefulWidget {
  const RiderHistoryScreen({super.key});

  @override
  ConsumerState<RiderHistoryScreen> createState() => _RiderHistoryScreenState();
}

class _RiderHistoryScreenState extends ConsumerState<RiderHistoryScreen> {
  String _selectedPeriod = 'All Time';
  
  List<OrderModel> _getFilteredOrders() {
    final orders = DynamicMockOrderService.getOrderHistory();
    final now = DateTime.now();
    
    switch (_selectedPeriod) {
      case 'Today':
        return orders.where((order) => 
          order.deliveredAt != null &&
          order.deliveredAt!.day == now.day &&
          order.deliveredAt!.month == now.month &&
          order.deliveredAt!.year == now.year
        ).toList();
      case 'This Week':
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return orders.where((order) => 
          order.deliveredAt != null &&
          order.deliveredAt!.isAfter(startOfWeek)
        ).toList();
      case 'This Month':
        return orders.where((order) => 
          order.deliveredAt != null &&
          order.deliveredAt!.month == now.month &&
          order.deliveredAt!.year == now.year
        ).toList();
      default:
        return orders;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _getFilteredOrders();
    final statistics = DynamicMockOrderService.getOrderStatistics();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            setState(() {});
            HapticFeedback.lightImpact();
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                SizedBox(height: 24.h),
                _buildStatsCards(filteredOrders, statistics),
                SizedBox(height: 20.h),
                _buildPeriodFilter(),
                SizedBox(height: 20.h),
                _buildOrdersList(filteredOrders),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.history_rounded,
              color: AppColors.riderPrimary,
              size: 28.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              'Order',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                fontSize: 28.sp,
              ),
            ),
            Text(
              ' History',
              style: TextStyle(
                color: AppColors.riderPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 28.sp,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          'Your completed delivery records',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards(List<OrderModel> orders, Map<String, dynamic> statistics) {
    final totalEarnings = orders.fold<double>(0.0, (sum, order) => sum + (order.riderCommission ?? 0));
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Deliveries',
            '${orders.length}',
            Icons.delivery_dining,
            AppColors.info,
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: _buildStatCard(
            'Period Earnings',
            'PHP ${totalEarnings.toStringAsFixed(0)}',
            Icons.monetization_on,
            AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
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
              Icon(icon, color: color, size: 20.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodFilter() {
    final periods = ['Today', 'This Week', 'This Month', 'All Time'];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Time Period',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: periods.map((period) {
              final isSelected = _selectedPeriod == period;
              return Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: FilterChip(
                  selected: isSelected,
                  label: Text(period),
                  onSelected: (selected) {
                    setState(() {
                      _selectedPeriod = period;
                    });
                    HapticFeedback.selectionClick();
                  },
                  backgroundColor: Colors.white,
                  selectedColor: AppColors.riderPrimary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: isSelected ? AppColors.riderPrimary : AppColors.grey300,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildOrdersList(List<OrderModel> orders) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Delivery Records',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${orders.length} ${orders.length == 1 ? 'delivery' : 'deliveries'}',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        
        if (orders.isEmpty) 
          _buildEmptyState()
        else
          ...orders.map((order) => Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: _buildOrderCard(order),
          )).toList(),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(32.w),
      child: Column(
        children: [
          Icon(
            Icons.history_rounded,
            size: 64.sp,
            color: AppColors.grey400,
          ),
          SizedBox(height: 16.h),
          Text(
            'No deliveries yet',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Your completed delivery history will appear here',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final deliveryTime = order.deliveredAt;
    final formattedDate = deliveryTime != null 
        ? '${deliveryTime.day}/${deliveryTime.month}/${deliveryTime.year}'
        : 'Unknown date';
    final formattedTime = deliveryTime != null 
        ? '${deliveryTime.hour}:${deliveryTime.minute.toString().padLeft(2, '0')}'
        : 'Unknown time';
        
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  'DELIVERED',
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'PHP ${order.riderCommission?.toStringAsFixed(0) ?? '0'}',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 12.h),
          
          // Customer Info
          Row(
            children: [
              Icon(Icons.person, size: 16.sp, color: AppColors.textSecondary),
              SizedBox(width: 6.w),
              Text(
                order.customerName,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 8.h),
          
          // Delivery Details
          Row(
            children: [
              Icon(Icons.route, size: 16.sp, color: AppColors.textSecondary),
              SizedBox(width: 6.w),
              Text(
                '${order.distance?.toStringAsFixed(1) ?? '0'} km delivery',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(width: 16.w),
              Icon(Icons.schedule, size: 16.sp, color: AppColors.textSecondary),
              SizedBox(width: 6.w),
              Text(
                '$formattedDate • $formattedTime',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 8.h),
          
          // Addresses
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.store, size: 14.sp, color: AppColors.warning),
                        SizedBox(width: 4.w),
                        Text(
                          'From:',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      order.pickupAddress,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14.sp, color: AppColors.success),
                        SizedBox(width: 4.w),
                        Text(
                          'To:',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      order.deliveryAddress,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
}