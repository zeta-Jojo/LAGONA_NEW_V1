import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../models/order/order_model.dart';
import '../../../providers/order/order_provider.dart';
import '../widgets/order_card.dart';
import '../widgets/order_status_tabs.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutral100,
      appBar: AppBar(
        backgroundColor: AppTheme.lagonaPureWhite,
        elevation: 0,
        title: Text(
          'Orders',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        actions: [
          // Filter button
          IconButton(
            icon: Icon(
              Icons.filter_list,
              color: AppTheme.lagonaDeepBlack,
              size: 24.sp,
            ),
            onPressed: () {
              _showFilterDialog(context);
            },
          ),
          SizedBox(width: 8.w),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60.h),
          child: Container(
            color: AppTheme.lagonaPureWhite,
            child: OrderStatusTabs(
              controller: _tabController,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingOrdersTab(),
          _buildActiveOrdersTab(),
          _buildCompletedOrdersTab(),
        ],
      ),
    );
  }

  Widget _buildPendingOrdersTab() {
    final pendingOrdersStream = ref.watch(pendingOrdersStreamProvider);

    return RefreshIndicator(
      color: AppTheme.lagonaPrimaryOrange,
      onRefresh: () async {
        ref.invalidate(pendingOrdersStreamProvider);
      },
      child: pendingOrdersStream.when(
        data: (orders) {
          if (orders.isEmpty) {
            return _buildEmptyState(
              icon: Icons.inbox_outlined,
              title: 'No pending orders',
              subtitle: 'New orders will appear here',
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: OrderCard(
                  order: order,
                  onAccept: () => _acceptOrder(order.id),
                  onReject: () => _rejectOrder(order.id),
                  onTap: () => _showOrderDetails(order),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: LagonaLoading()),
        error: (error, stack) => _buildErrorState(error.toString()),
      ),
    );
  }

  Widget _buildActiveOrdersTab() {
    final activeOrdersStream = ref.watch(activeOrdersStreamProvider);

    return RefreshIndicator(
      color: AppTheme.lagonaPrimaryOrange,
      onRefresh: () async {
        ref.invalidate(activeOrdersStreamProvider);
      },
      child: activeOrdersStream.when(
        data: (orders) {
          if (orders.isEmpty) {
            return _buildEmptyState(
              icon: Icons.kitchen_outlined,
              title: 'No active orders',
              subtitle: 'Orders in progress will appear here',
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: OrderCard(
                  order: order,
                  onStatusUpdate: (status) => _updateOrderStatus(order.id, status),
                  onTap: () => _showOrderDetails(order),
                  showStatusActions: true,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: LagonaLoading()),
        error: (error, stack) => _buildErrorState(error.toString()),
      ),
    );
  }

  Widget _buildCompletedOrdersTab() {
    final completedOrdersStream = ref.watch(completedOrdersStreamProvider);

    return RefreshIndicator(
      color: AppTheme.lagonaPrimaryOrange,
      onRefresh: () async {
        ref.invalidate(completedOrdersStreamProvider);
      },
      child: completedOrdersStream.when(
        data: (orders) {
          if (orders.isEmpty) {
            return _buildEmptyState(
              icon: Icons.check_circle_outline,
              title: 'No completed orders',
              subtitle: 'Delivered and cancelled orders will appear here',
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16.w),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: OrderCard(
                  order: order,
                  onTap: () => _showOrderDetails(order),
                  showStatusActions: false,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: LagonaLoading()),
        error: (error, stack) => _buildErrorState(error.toString()),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80.sp,
            color: AppTheme.neutral400,
          ),
          SizedBox(height: 24.h),
          Text(
            title,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16.sp,
              color: AppTheme.neutral600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80.sp,
            color: AppTheme.error,
          ),
          SizedBox(height: 24.h),
          Text(
            'Something went wrong',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            error,
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () {
              // Refresh based on current tab
              switch (_currentIndex) {
                case 0:
                  ref.invalidate(pendingOrdersStreamProvider);
                  break;
                case 1:
                  ref.invalidate(activeOrdersStreamProvider);
                  break;
                case 2:
                  ref.invalidate(completedOrdersStreamProvider);
                  break;
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lagonaPrimaryOrange,
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
            ),
            child: Text(
              'Try Again',
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Filter Orders',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Today'),
              onTap: () {
                Navigator.pop(context);
                // Implement today filter
              },
            ),
            ListTile(
              leading: const Icon(Icons.date_range),
              title: const Text('This Week'),
              onTap: () {
                Navigator.pop(context);
                // Implement week filter
              },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('This Month'),
              onTap: () {
                Navigator.pop(context);
                // Implement month filter
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _acceptOrder(String orderId) async {
    final orderActions = ref.read(orderActionsProvider.notifier);
    final success = await orderActions.acceptOrder(orderId);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Order accepted successfully'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _rejectOrder(String orderId) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Order'),
        content: const Text('Are you sure you want to reject this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.error,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final orderActions = ref.read(orderActionsProvider.notifier);
      final success = await orderActions.rejectOrder(orderId);

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Order rejected'),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _updateOrderStatus(String orderId, OrderStatus status) async {
    final orderActions = ref.read(orderActionsProvider.notifier);
    bool success = false;

    switch (status) {
      case OrderStatus.preparing:
        success = await orderActions.startPreparing(orderId);
        break;
      case OrderStatus.ready:
        success = await orderActions.markAsReady(orderId);
        break;
      default:
        success = await orderActions.updateOrderStatus(orderId, status);
    }

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order status updated to ${status.name}'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showOrderDetails(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: AppTheme.lagonaPureWhite,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 8.h),
                height: 4.h,
                width: 40.w,
                decoration: BoxDecoration(
                  color: AppTheme.neutral300,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              // Order details content would go here
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id.substring(0, 8)}',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      // Order details implementation would continue here
                      Text(
                        'Order details coming soon...',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: AppTheme.neutral600,
                        ),
                      ),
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
}