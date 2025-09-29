import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class AllRecentOrdersScreen extends ConsumerStatefulWidget {
  const AllRecentOrdersScreen({super.key});

  @override
  ConsumerState<AllRecentOrdersScreen> createState() => _AllRecentOrdersScreenState();
}

class _AllRecentOrdersScreenState extends ConsumerState<AllRecentOrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';

  final List<String> _filters = ['All', 'This Week', 'This Month', 'Last 3 Months'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Order History',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search Bar
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search your orders...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: Icon(Icons.search, color: AppColors.customerAccent),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Filter Row
                Row(
                  children: [
                    Text(
                      'Filter:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((filter) {
                            final isSelected = _selectedFilter == filter;
                            return GestureDetector(
                              onTap: () => setState(() => _selectedFilter = filter),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.customerAccent : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isSelected ? AppColors.customerAccent : Colors.grey.shade300,
                                  ),
                                ),
                                child: Text(
                                  filter,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? Colors.white : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Results Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_getFilteredOrders().length} orders found',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Total spent: PHP 3,250.00',
                  style: TextStyle(
                    color: AppColors.customerAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          
          // Orders List
          Expanded(
            child: _getFilteredOrders().isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _getFilteredOrders().length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(_getFilteredOrders()[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant Image Header
            Stack(
              children: [
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/order_from_favorites.jpg'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // Status Badge
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order['status']),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      order['status'],
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Rating Button
                if (order['status'] == 'Delivered')
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () {},
                        icon: Icon(
                          Icons.star_border,
                          color: AppColors.customerAccent,
                          size: 16,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
              ],
            ),
            
            // Restaurant Info and Order Details
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Restaurant name and price
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.customerAccent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.restaurant,
                          color: AppColors.customerAccent,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order['restaurant'],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            Text(
                              order['date'],
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        order['totalPrice'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.customerAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Order Items
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            order['items'],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Footer with Order ID and Reorder button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Order #${order['id']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.customerAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          order['status'] == 'Delivered' ? 'Reorder' : 'Track',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.customerAccent.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long,
              size: 40,
              color: AppColors.customerAccent,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No orders found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Delivered':
        return AppColors.success;
      case 'Cancelled':
        return AppColors.error;
      case 'In Progress':
        return AppColors.info;
      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> _getFilteredOrders() {
    final allOrders = [
      {
        'id': 'ORD-125',
        'restaurant': 'Burger Palace',
        'date': 'Yesterday, 7:30 PM',
        'items': '1x Cheese Burger, 1x Fries, 1x Coke',
        'status': 'Delivered',
        'totalPrice': 'PHP 245.00',
        'timestamp': DateTime.now().subtract(const Duration(days: 1)),
      },
      {
        'id': 'ORD-120',
        'restaurant': 'Pizza Heaven',
        'date': 'May 10, 2:15 PM',
        'items': '1x Hawaiian Pizza (Medium), 1x Garlic Bread',
        'status': 'Delivered',
        'totalPrice': 'PHP 385.00',
        'timestamp': DateTime.now().subtract(const Duration(days: 5)),
      },
      {
        'id': 'ORD-115',
        'restaurant': 'Sushi Express',
        'date': 'May 5, 12:45 PM',
        'items': '1x California Roll, 1x Miso Soup, 1x Gyoza (3pcs)',
        'status': 'Delivered',
        'totalPrice': 'PHP 320.00',
        'timestamp': DateTime.now().subtract(const Duration(days: 10)),
      },
      {
        'id': 'ORD-110',
        'restaurant': 'Filipino Feast',
        'date': 'April 28, 6:20 PM',
        'items': '1x Adobo Rice Bowl, 1x Lumpia Shanghai (5pcs)',
        'status': 'Delivered',
        'totalPrice': 'PHP 180.00',
        'timestamp': DateTime.now().subtract(const Duration(days: 17)),
      },
      {
        'id': 'ORD-105',
        'restaurant': 'Asian Wok',
        'date': 'April 20, 1:30 PM',
        'items': '1x Sweet and Sour Pork, 1x Fried Rice, 1x Spring Rolls',
        'status': 'Delivered',
        'totalPrice': 'PHP 290.00',
        'timestamp': DateTime.now().subtract(const Duration(days: 25)),
      },
      {
        'id': 'ORD-098',
        'restaurant': 'Dessert Corner',
        'date': 'April 15, 3:45 PM',
        'items': '1x Chocolate Cake Slice, 1x Ice Cream Sundae',
        'status': 'Cancelled',
        'totalPrice': 'PHP 150.00',
        'timestamp': DateTime.now().subtract(const Duration(days: 30)),
      },
    ];

    // Filter by time period
    final now = DateTime.now();
    List<Map<String, dynamic>> filtered = allOrders;

    switch (_selectedFilter) {
      case 'This Week':
        filtered = allOrders.where((order) {
          final orderTime = order['timestamp'] as DateTime;
          return now.difference(orderTime).inDays <= 7;
        }).toList();
        break;
      case 'This Month':
        filtered = allOrders.where((order) {
          final orderTime = order['timestamp'] as DateTime;
          return now.difference(orderTime).inDays <= 30;
        }).toList();
        break;
      case 'Last 3 Months':
        filtered = allOrders.where((order) {
          final orderTime = order['timestamp'] as DateTime;
          return now.difference(orderTime).inDays <= 90;
        }).toList();
        break;
    }

    // Filter by search term
    if (_searchController.text.isNotEmpty) {
      final searchTerm = _searchController.text.toLowerCase();
      filtered = filtered.where((order) {
        return order['restaurant'].toString().toLowerCase().contains(searchTerm) ||
               order['items'].toString().toLowerCase().contains(searchTerm) ||
               order['id'].toString().toLowerCase().contains(searchTerm);
      }).toList();
    }

    return filtered;
  }
}