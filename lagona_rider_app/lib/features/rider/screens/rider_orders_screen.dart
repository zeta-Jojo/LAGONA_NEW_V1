import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/location/location_provider.dart';
import '../../../models/order/order_model.dart';
import '../../../services/mock/dynamic_mock_order_service.dart';
import '../../../widgets/interactive_order_card.dart';
import 'order_detail_screen.dart';

class RiderOrdersScreen extends ConsumerStatefulWidget {
  const RiderOrdersScreen({super.key});

  @override
  ConsumerState<RiderOrdersScreen> createState() => _RiderOrdersScreenState();
}

class _RiderOrdersScreenState extends ConsumerState<RiderOrdersScreen>
    with TickerProviderStateMixin {
  late AnimationController _filterAnimationController;
  late Animation<double> _filterAnimation;
  
  String _selectedFilter = 'all';
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _filterAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _filterAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _filterAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _filterAnimationController.dispose();
    super.dispose();
  }

  void _toggleOnlineStatus() {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser != null) {
      final newStatus = !(currentUser.isOnline ?? false);
      ref.read(authProvider.notifier).updateOnlineStatus(newStatus);
      
      HapticFeedback.lightImpact();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus ? 'You are now online and ready for orders' : 'You are now offline',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          backgroundColor: newStatus ? AppColors.success : AppColors.warning,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _toggleFilters() {
    setState(() {
      _showFilters = !_showFilters;
    });
    
    if (_showFilters) {
      _filterAnimationController.forward();
    } else {
      _filterAnimationController.reverse();
    }
    
    HapticFeedback.selectionClick();
  }

  List<OrderModel> _getFilteredOrders() {
    // Get all orders (active orders first, then available orders)
    final orders = DynamicMockOrderService.getAllCurrentOrders();
    
    switch (_selectedFilter) {
      case 'pending':
        // Only truly new orders awaiting rider acceptance
        return orders.where((order) => order.status == OrderStatus.pending).toList();
      case 'waiting':
        // Orders accepted but waiting for merchant to prepare
        return orders.where((order) => 
          order.status == OrderStatus.accepted ||
          order.status == OrderStatus.waitingForMerchant ||
          order.status == OrderStatus.merchantPreparing
        ).toList();
      case 'ready':
        // Orders ready for rider action (pickup)
        return orders.where((order) => order.status == OrderStatus.readyForPickup).toList();
      case 'active':
        // Orders rider is actively working on
        return orders.where((order) => 
          order.status == OrderStatus.enRoute ||
          order.status == OrderStatus.pickedUp ||
          order.status == OrderStatus.delivering
        ).toList();
      case 'completed':
        // Delivered orders for reference
        return orders.where((order) => order.status == OrderStatus.delivered).toList();
      case 'priority':
        return orders.where((order) => order.isPriority).toList();
      case 'high_value':
        return orders.where((order) => order.riderCommission >= 20).toList();
      case 'nearby':
        return orders.where((order) => order.distance <= 2.0).toList();
      case 'gcash':
        return orders.where((order) => order.paymentMethod == PaymentMethod.gcash).toList();
      default:
        return orders;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final isOnline = currentUser?.isOnline ?? false;
    final filteredOrders = _getFilteredOrders();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Enhanced Header
            _buildCleanHeader(isOnline, filteredOrders.length),
            
            // Location Status (if needed)
            _buildLocationStatusIndicator(),
            
            // Filter Section (Expandable)
            _buildFilterSection(),
            
            // Content Area
            Expanded(
              child: isOnline 
                  ? _buildOrdersList(filteredOrders)
                  : _buildOfflineState(),
            ),
          ],
        ),
      ),
      // Removed floating action button since map tab is removed
    );
  }

  Widget _buildCleanHeader(bool isOnline, int orderCount) {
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
      child: Row(
        children: [
          // LAGONA Branding
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'LAGONA',
                      style: TextStyle(
                        color: AppColors.riderPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 24.sp,
                      ),
                    ),
                    Text(
                      ' Express',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                        fontSize: 24.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  isOnline 
                      ? '$orderCount ${orderCount == 1 ? 'order' : 'orders'} nearby'
                      : 'Go online to see orders',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
          
          // Online Status Toggle
          GestureDetector(
            onTap: _toggleOnlineStatus,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isOnline 
                    ? AppColors.success.withValues(alpha: 0.1)
                    : AppColors.grey400.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(25.r),
                border: Border.all(
                  color: isOnline 
                      ? AppColors.success
                      : AppColors.grey400,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: isOnline ? AppColors.success : AppColors.grey400,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    isOnline ? 'Online' : 'Offline',
                    style: TextStyle(
                      color: isOnline ? AppColors.success : AppColors.grey600,
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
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

  Widget _buildLocationStatusIndicator() {
    return Consumer(
      builder: (context, ref, child) {
        final locationUiState = ref.watch(locationUiStateProvider);
        
        if (locationUiState.isGranted) {
          return const SizedBox.shrink();
        }
        
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.location_off,
                color: AppColors.warning,
                size: 20.sp,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Location access needed for nearby orders',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.warning,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => ref.read(locationActionsProvider).openAppSettings(),
                child: Text(
                  'Enable',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }


  Widget _buildFilterSection() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Filter Toggle
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
            child: Row(
              children: [
                Text(
                  'Filter: ${_getFilterDisplayName(_selectedFilter)}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _toggleFilters,
                  icon: AnimatedRotation(
                    turns: _showFilters ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      Icons.expand_more,
                      size: 20.sp,
                      color: AppColors.riderPrimary,
                    ),
                  ),
                  label: Text(
                    'Filters',
                    style: TextStyle(
                      color: AppColors.riderPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Expandable Filter Chips
          AnimatedBuilder(
            animation: _filterAnimation,
            builder: (context, child) {
              return Container(
                height: _filterAnimation.value * 80.h,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'All Orders', Icons.list_alt),
                      _buildFilterChip('pending', 'New Orders', Icons.fiber_new),
                      _buildFilterChip('waiting', 'Waiting', Icons.hourglass_empty),
                      _buildFilterChip('ready', 'Ready', Icons.check_circle_outline),
                      _buildFilterChip('active', 'Active', Icons.local_shipping),
                      _buildFilterChip('completed', 'Completed', Icons.done_all),
                      _buildFilterChip('priority', 'Priority', Icons.star),
                      _buildFilterChip('high_value', 'High Value', Icons.attach_money),
                      _buildFilterChip('nearby', 'Nearby', Icons.near_me),
                      _buildFilterChip('gcash', 'GCash', Icons.account_balance_wallet),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String filterKey, String label, IconData icon) {
    final isSelected = _selectedFilter == filterKey;
    
    return Padding(
      padding: EdgeInsets.only(right: 12.w),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16.sp,
              color: isSelected ? Colors.white : AppColors.textSecondary,
            ),
            SizedBox(width: 6.w),
            Text(label),
          ],
        ),
        onSelected: (selected) {
          setState(() {
            _selectedFilter = filterKey;
          });
          HapticFeedback.selectionClick();
        },
        backgroundColor: Colors.grey[100],
        selectedColor: AppColors.riderPrimary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }


  Widget _buildOrdersList(List<OrderModel> orders) {
    if (orders.isEmpty) {
      return _buildEmptyOrdersState();
    }

    return RefreshIndicator(
      onRefresh: () async {
        DynamicMockOrderService.forceRegenerateOrders();
        setState(() {});
        HapticFeedback.lightImpact();
      },
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: InteractiveOrderCard(
              order: order,
              onAccept: () => _acceptOrder(order.id),
              onDecline: () => _declineOrder(order.id),
              onNavigate: () => _navigateToPickup(order.id),
              onPickup: () => _pickupOrder(order.id),
              onDeliver: () => _deliverOrder(order.id),
              onTap: () => _showOrderDetails(order),
            ),
          );
        },
      ),
    );
  }


  Widget _buildEmptyOrdersState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80.w,
            height: 80.h,
            decoration: BoxDecoration(
              color: AppColors.riderPrimary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_circle_outline,
              size: 40.sp,
              color: AppColors.riderPrimary,
            ),
          ),
          SizedBox(height: 20.h),
          Text(
            'All caught up!',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'No orders match your current filter.\nTry adjusting your filters or pull to refresh.',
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

  Widget _buildOfflineState() {
    final demoOrders = DynamicMockOrderService.getAllCurrentOrders();
    
    // Show demo orders even when offline for demonstration
    if (demoOrders.isNotEmpty) {
      return Column(
        children: [
          Container(
            margin: EdgeInsets.all(16.w),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.warning, size: 24.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Demo Mode - You\'re Offline',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Showing demo orders. Go online to receive real orders.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _toggleOnlineStatus,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  ),
                  child: Text(
                    'Go Online',
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildOrdersList(demoOrders)),
        ],
      );
    }
    
    // Original offline state when no demo orders
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100.w,
            height: 100.h,
            decoration: BoxDecoration(
              color: AppColors.grey400.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.power_settings_new,
              size: 48.sp,
              color: AppColors.grey400,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'You\'re currently offline',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Go online to start receiving delivery orders\nand earn money with LAGONA Express',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          SizedBox(height: 32.h),
          ElevatedButton.icon(
            onPressed: _toggleOnlineStatus,
            icon: Icon(Icons.power_settings_new, size: 24.sp),
            label: Text(
              'Go Online',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(OrderModel order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailScreen(
          order: order,
          onAccept: () => _acceptOrder(order.id),
          onDecline: () => _declineOrder(order.id),
        ),
      ),
    );
  }


  void _acceptOrder(String orderId) {
    HapticFeedback.mediumImpact();
    
    if (DynamicMockOrderService.acceptOrder(orderId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Order accepted! Navigate to pickup location.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          duration: Duration(seconds: 3),
          action: SnackBarAction(
            label: 'Navigate',
            textColor: Colors.white,
            onPressed: () {
              HapticFeedback.lightImpact();
            },
          ),
        ),
      );
      
      setState(() {});
    }
  }

  void _declineOrder(String orderId) {
    HapticFeedback.lightImpact();
    
    if (DynamicMockOrderService.declineOrder(orderId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.cancel, color: Colors.white),
              SizedBox(width: 8.w),
              Text(
                'Order declined',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 2),
        ),
      );
      
      setState(() {});
    }
  }

  void _navigateToPickup(String orderId) {
    HapticFeedback.lightImpact();
    
    // Update order status to enRoute
    if (DynamicMockOrderService.updateOrderStatus(orderId, OrderStatus.enRoute)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.navigation, color: Colors.white),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Navigating to pickup location...',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.info,
          duration: Duration(seconds: 2),
        ),
      );
      
      setState(() {});
    }
  }

  void _pickupOrder(String orderId) {
    HapticFeedback.mediumImpact();
    
    // Simulate photo capture
    _showPhotoDialog('pickup', orderId, () {
      // Update order status to delivering after photo is taken
      if (DynamicMockOrderService.updateOrderStatus(orderId, OrderStatus.delivering)) {
        DynamicMockOrderService.capturePhoto(orderId, 'pickup');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Order picked up! Photo saved. Now delivering to customer.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 3),
          ),
        );
        
        setState(() {});
      }
    });
  }

  void _deliverOrder(String orderId) {
    HapticFeedback.mediumImpact();
    
    // Simulate photo capture for delivery
    _showPhotoDialog('delivery', orderId, () {
      // Update order status to delivered after photo is taken
      if (DynamicMockOrderService.updateOrderStatus(orderId, OrderStatus.delivered)) {
        DynamicMockOrderService.capturePhoto(orderId, 'delivery');
        
        final order = DynamicMockOrderService.getOrderById(orderId);
        final commission = order?.riderCommission ?? 0;
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.monetization_on, color: Colors.white),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    'Delivery completed! Earned PHP ${commission.toStringAsFixed(0)}',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 4),
          ),
        );
        
        setState(() {});
      }
    });
  }

  void _showPhotoDialog(String photoType, String orderId, VoidCallback onPhotoTaken) {
    final isPickup = photoType == 'pickup';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.camera_alt,
              color: isPickup ? AppColors.warning : AppColors.success,
            ),
            SizedBox(width: 8.w),
            Text(
              isPickup ? 'Pickup Photo' : 'Delivery Photo',
              style: TextStyle(
                color: isPickup ? AppColors.warning : AppColors.success,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.photo_camera,
              size: 80.sp,
              color: AppColors.grey400,
            ),
            SizedBox(height: 16.h),
            Text(
              isPickup 
                ? 'Take a photo of the items you\'re picking up from the merchant'
                : 'Take a photo of the items being delivered to the customer',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              onPhotoTaken();
            },
            icon: Icon(Icons.camera_alt, size: 18.sp),
            label: Text('Take Photo'),
            style: ElevatedButton.styleFrom(
              backgroundColor: isPickup ? AppColors.warning : AppColors.success,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  String _getFilterDisplayName(String filterKey) {
    switch (filterKey) {
      case 'pending':
        return 'New Orders';
      case 'waiting':
        return 'Waiting for Merchant';
      case 'ready':
        return 'Ready for Pickup';
      case 'active':
        return 'Active Deliveries';
      case 'completed':
        return 'Completed Orders';
      case 'priority':
        return 'Priority Orders';
      case 'high_value':
        return 'High Value (PHP 20+)';
      case 'nearby':
        return 'Nearby (≤2km)';
      case 'gcash':
        return 'GCash Orders';
      default:
        return 'All Orders';
    }
  }
}