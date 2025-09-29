import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class MerchantOrdersScreen extends ConsumerStatefulWidget {
  const MerchantOrdersScreen({super.key});

  @override
  ConsumerState<MerchantOrdersScreen> createState() => _MerchantOrdersScreenState();
}

class _MerchantOrdersScreenState extends ConsumerState<MerchantOrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order Management',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingM),
                
                // Order tabs
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.merchantAccent,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.merchantAccent,
                  tabs: const [
                    Tab(text: 'New Orders'),
                    Tab(text: 'In Progress'),
                    Tab(text: 'Completed'),
                  ],
                ),
              ],
            ),
          ),
          
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildNewOrdersTab(),
                _buildInProgressTab(),
                _buildCompletedTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewOrdersTab() {
    // Mock new orders
    final newOrders = [
      {
        'id': 'ORD-128',
        'customer': 'Sarah Johnson',
        'time': '2 minutes ago',
        'items': '1x Pepperoni Pizza, 1x Garlic Bread, 1x Coke',
        'total': '₱385.00',
        'isPriority': true,
      },
      {
        'id': 'ORD-127',
        'customer': 'Michael Smith',
        'time': '5 minutes ago',
        'items': '2x Cheeseburger, 2x Fries, 2x Milkshake',
        'total': '₱450.00',
        'isPriority': false,
      },
    ];

    if (newOrders.isEmpty) {
      return _buildEmptyState(
        'No new orders',
        'New customer orders will appear here',
        Icons.receipt_long,
      );
    }

    return _buildOrdersList(newOrders, OrderStatus.newOrder);
  }

  Widget _buildInProgressTab() {
    // Mock in-progress orders
    final inProgressOrders = [
      {
        'id': 'ORD-126',
        'customer': 'John Wilson',
        'time': '10 minutes ago',
        'items': '1x Chicken Wings, 1x Fries, 1x Beer',
        'total': '₱320.00',
        'status': 'Preparing',
        'statusColor': AppColors.info,
        'isPriority': false,
      },
      {
        'id': 'ORD-125',
        'customer': 'Lisa Brown',
        'time': '15 minutes ago',
        'items': '1x Seafood Pasta, 1x Salad, 1x Iced Tea',
        'total': '₱380.00',
        'status': 'Ready for Pickup',
        'statusColor': AppColors.warning,
        'isPriority': true,
      },
      {
        'id': 'ORD-124',
        'customer': 'David Miller',
        'time': '20 minutes ago',
        'items': '2x Tacos, 1x Nachos, 2x Soda',
        'total': '₱290.00',
        'status': 'Out for Delivery',
        'statusColor': AppColors.primaryOrange,
        'isPriority': false,
      },
    ];

    if (inProgressOrders.isEmpty) {
      return _buildEmptyState(
        'No orders in progress',
        'Orders being prepared or out for delivery will appear here',
        Icons.hourglass_empty,
      );
    }

    return _buildOrdersList(inProgressOrders, OrderStatus.inProgress);
  }

  Widget _buildCompletedTab() {
    // Mock completed orders
    final completedOrders = [
      {
        'id': 'ORD-123',
        'customer': 'Emily Davis',
        'time': '1 hour ago',
        'items': '1x Veggie Pizza, 1x Salad, 1x Water',
        'total': '₱320.00',
        'status': 'Delivered',
        'statusColor': AppColors.success,
        'rider': 'John Rider',
        'isPriority': false,
      },
      {
        'id': 'ORD-122',
        'customer': 'Robert Johnson',
        'time': '2 hours ago',
        'items': '1x Family Meal (4pcs Chicken, 4 Sides)',
        'total': '₱650.00',
        'status': 'Delivered',
        'statusColor': AppColors.success,
        'rider': 'Mark Rider',
        'isPriority': true,
      },
      {
        'id': 'ORD-121',
        'customer': 'Jennifer Smith',
        'time': '3 hours ago',
        'items': '2x Beef Burgers, 2x Fries, 2x Coke',
        'total': '₱420.00',
        'status': 'Delivered',
        'statusColor': AppColors.success,
        'rider': 'John Rider',
        'isPriority': false,
      },
    ];

    if (completedOrders.isEmpty) {
      return _buildEmptyState(
        'No completed orders',
        'Your completed and delivered orders will appear here',
        Icons.check_circle_outline,
      );
    }

    return _buildOrdersList(completedOrders, OrderStatus.completed);
  }

  Widget _buildOrdersList(List<Map<String, dynamic>> orders, OrderStatus status) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return _buildOrderCard(context, orders[index], status);
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order, OrderStatus status) {
    final isPriority = order['isPriority'] as bool? ?? false;
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
        border: Border.all(
          color: isPriority ? AppColors.warning.withOpacity(0.5) : AppColors.grey200,
          width: isPriority ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          // Order header
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            decoration: BoxDecoration(
              color: isPriority ? AppColors.warning.withOpacity(0.05) : Colors.transparent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusL - 1),
                topRight: Radius.circular(AppDimensions.radiusL - 1),
              ),
              border: Border(
                bottom: BorderSide(color: AppColors.grey200),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.customerAccent.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person,
                        color: AppColors.customerAccent,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order['customer'] as String,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${order['id']} • ${order['time']}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (status != OrderStatus.newOrder)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: (order['statusColor'] as Color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                    ),
                    child: Text(
                      order['status'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: order['statusColor'] as Color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else if (isPriority)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                      border: Border.all(
                        color: AppColors.warning.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppColors.warning,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Priority',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          
          // Order details
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order items
                Text(
                  'Order Items:',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order['items'] as String,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Order details - Price and status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Amount:',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          order['total'] as String,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.merchantAccent,
                          ),
                        ),
                      ],
                    ),
                    if (status == OrderStatus.completed)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Delivered by:',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.motorcycle,
                                size: 16,
                                color: AppColors.riderAccent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                order['rider'] as String,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.riderAccent,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Action buttons based on status
                _buildActionButtons(context, status, order),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, OrderStatus status, Map<String, dynamic> order) {
    switch (status) {
      case OrderStatus.newOrder:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _showRejectDialog(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Reject'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _showAcceptDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.merchantAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Accept'),
              ),
            ),
          ],
        );
        
      case OrderStatus.inProgress:
        final orderStatus = order['status'] as String;
        
        if (orderStatus == 'Preparing') {
          return Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.timer),
                  label: const Text('Update Time'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.merchantAccent,
                    side: BorderSide(color: AppColors.merchantAccent),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.warning,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Ready for Pickup'),
                ),
              ),
            ],
          );
        } else if (orderStatus == 'Ready for Pickup') {
          return Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.motorcycle),
                  label: const Text('Assign Rider'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.riderAccent,
                    side: BorderSide(color: AppColors.riderAccent),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.delivery_dining),
                  label: const Text('Out for Delivery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          );
        } else {
          // Out for Delivery
          return Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.map),
                  label: const Text('Track Order'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.info,
                    side: BorderSide(color: AppColors.info),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Confirm Delivery'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          );
        }
        
      case OrderStatus.completed:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.visibility),
                label: const Text('View Details'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.merchantAccent,
                  side: BorderSide(color: AppColors.merchantAccent),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.receipt_long),
                label: const Text('Print Receipt'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: BorderSide(color: AppColors.grey300),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        );
    }
  }

  void _showAcceptDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Accept Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Please select an estimated preparation time:'),
            const SizedBox(height: 16),
            
            // In a real app, this would be a dropdown or radio buttons
            ...['15 minutes', '30 minutes', '45 minutes', '60 minutes'].map((time) {
              return ListTile(
                title: Text(time),
                leading: Radio(
                  value: time,
                  groupValue: '30 minutes', // Default selected value
                  onChanged: (value) {
                    // In a real app, update the selected time
                  },
                  activeColor: AppColors.merchantAccent,
                ),
                dense: true,
              );
            }).toList(),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // In a real app, update the order status
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.merchantAccent,
            ),
            child: const Text('Accept Order'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Order'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Please select a reason for rejecting this order:'),
            const SizedBox(height: 16),
            
            // In a real app, this would be a dropdown or radio buttons
            ...['Out of stock', 'Kitchen closed', 'Too busy', 'Other reason'].map((reason) {
              return ListTile(
                title: Text(reason),
                leading: Radio(
                  value: reason,
                  groupValue: 'Out of stock', // Default selected value
                  onChanged: (value) {
                    // In a real app, update the selected reason
                  },
                  activeColor: AppColors.error,
                ),
                dense: true,
              );
            }).toList(),
            
            const SizedBox(height: 8),
            TextField(
              decoration: InputDecoration(
                hintText: 'Additional comments (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusS),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // In a real app, update the order status
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Reject Order'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    String title,
    String message,
    IconData icon,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.merchantAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppColors.merchantAccent,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingL),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum OrderStatus {
  newOrder,
  inProgress,
  completed,
}