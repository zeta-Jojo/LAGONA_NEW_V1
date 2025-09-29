import '../../models/order/order_model.dart';

class MockOrderService {
  static List<OrderModel> _availableOrders = [];
  static List<OrderModel> _orderHistory = [];

  // Generate realistic mock orders for Cebu City
  static List<OrderModel> getAvailableOrders() {
    if (_availableOrders.isEmpty) {
      _generateAvailableOrders();
    }
    return _availableOrders;
  }

  static List<OrderModel> getOrderHistory() {
    if (_orderHistory.isEmpty) {
      _generateOrderHistory();
    }
    return _orderHistory;
  }

  static void _generateAvailableOrders() {
    final now = DateTime.now();
    
    _availableOrders = [
      // Order 1: SM City Cebu to Ayala Center
      OrderModel(
        id: 'ORD001',
        customerId: 'CUST001',
        customerName: 'Maria Santos',
        customerPhone: '+639171234567',
        pickupAddress: 'SM City Cebu, Juan Luna Avenue, Cebu City',
        deliveryAddress: 'Ayala Center Cebu, Cardinal Rosales Ave, Cebu City',
        pickupLat: 10.3181,
        pickupLng: 123.9028,
        deliveryLat: 10.3157,
        deliveryLng: 123.9026,
        distance: 2.3,
        deliveryFee: OrderModel.calculateDeliveryFee(2.3), // PHP 88
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(2.3)), // PHP 15.84
        status: OrderStatus.pending,
        createdAt: now.subtract(Duration(minutes: 5)),
        paymentMethod: PaymentMethod.gcash,
        isPriority: false,
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}001',
        specialInstructions: 'Meet at McDonald\'s entrance',
      ),

      // Order 2: Robinson\'s Galleria to IT Park
      OrderModel(
        id: 'ORD002',
        customerId: 'CUST002',
        customerName: 'John Dela Cruz',
        customerPhone: '+639181234567',
        pickupAddress: 'Robinson\'s Galleria Cebu, General Maxilom Avenue',
        deliveryAddress: 'Cebu IT Park, Apas, Lahug, Cebu City',
        pickupLat: 10.3132,
        pickupLng: 123.8937,
        deliveryLat: 10.3265,
        deliveryLng: 123.9068,
        distance: 3.7,
        deliveryFee: OrderModel.calculateDeliveryFee(3.7), // PHP 102
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(3.7)), // PHP 18.36
        status: OrderStatus.pending,
        createdAt: now.subtract(Duration(minutes: 8)),
        paymentMethod: PaymentMethod.cash,
        isPriority: true,
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}002',
        specialInstructions: 'Call when you arrive at the building lobby',
      ),

      // Order 3: Colon Street to Capitol Site
      OrderModel(
        id: 'ORD003',
        customerId: 'CUST003',
        customerName: 'Ana Reyes',
        customerPhone: '+639191234567',
        pickupAddress: 'Colon Street, Downtown Cebu City',
        deliveryAddress: 'Capitol Site, Cebu City',
        pickupLat: 10.2967,
        pickupLng: 123.9019,
        deliveryLat: 10.3117,
        deliveryLng: 123.8953,
        distance: 1.8,
        deliveryFee: OrderModel.calculateDeliveryFee(1.8), // PHP 83
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(1.8)), // PHP 14.94
        status: OrderStatus.pending,
        createdAt: now.subtract(Duration(minutes: 12)),
        paymentMethod: PaymentMethod.gcash,
        isPriority: false,
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}003',
      ),

      // Order 4: Ayala Mall to Banilad Town Centre
      OrderModel(
        id: 'ORD004',
        customerId: 'CUST004',
        customerName: 'Carlos Mendoza',
        customerPhone: '+639201234567',
        pickupAddress: 'Ayala Center Cebu, Cardinal Rosales Ave',
        deliveryAddress: 'Banilad Town Centre, Gov. M. Cuenco Ave, Banilad',
        pickupLat: 10.3157,
        pickupLng: 123.9026,
        deliveryLat: 10.3368,
        deliveryLng: 123.9118,
        distance: 4.2,
        deliveryFee: OrderModel.calculateDeliveryFee(4.2), // PHP 107
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(4.2)), // PHP 19.26
        status: OrderStatus.pending,
        createdAt: now.subtract(Duration(minutes: 15)),
        paymentMethod: PaymentMethod.card,
        isPriority: true,
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}004',
        specialInstructions: 'Fragile items - handle with care',
      ),

      // Order 5: Gaisano Mall to Lahug
      OrderModel(
        id: 'ORD005',
        customerId: 'CUST005',
        customerName: 'Elena Torres',
        customerPhone: '+639211234567',
        pickupAddress: 'Gaisano Mall Shopwise, Colon Street Extension',
        deliveryAddress: 'Lahug, Cebu City',
        pickupLat: 10.2985,
        pickupLng: 123.8965,
        deliveryLat: 10.3342,
        deliveryLng: 123.9012,
        distance: 5.1,
        deliveryFee: OrderModel.calculateDeliveryFee(5.1), // PHP 116
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(5.1)), // PHP 20.88
        status: OrderStatus.pending,
        createdAt: now.subtract(Duration(minutes: 18)),
        paymentMethod: PaymentMethod.cash,
        isPriority: false,
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}005',
      ),
    ];
  }

  static void _generateOrderHistory() {
    final now = DateTime.now();
    
    _orderHistory = [
      // Yesterday's deliveries
      OrderModel(
        id: 'ORD101',
        customerId: 'CUST101',
        customerName: 'Patricia Lim',
        customerPhone: '+639171234568',
        pickupAddress: 'SM City Cebu, Juan Luna Avenue',
        deliveryAddress: 'University of San Carlos, P. del Rosario Street',
        pickupLat: 10.3181,
        pickupLng: 123.9028,
        deliveryLat: 10.3035,
        deliveryLng: 123.8996,
        distance: 2.1,
        deliveryFee: OrderModel.calculateDeliveryFee(2.1), // PHP 86
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(2.1)), // PHP 15.48
        status: OrderStatus.delivered,
        createdAt: now.subtract(Duration(days: 1, hours: 2, minutes: 30)),
        acceptedAt: now.subtract(Duration(days: 1, hours: 2, minutes: 28)),
        pickedUpAt: now.subtract(Duration(days: 1, hours: 2, minutes: 5)),
        deliveredAt: now.subtract(Duration(days: 1, hours: 1, minutes: 35)),
        paymentMethod: PaymentMethod.gcash,
        orderNumber: 'LGN-${(now.millisecondsSinceEpoch - 86400000).toString().substring(8)}101',
      ),

      OrderModel(
        id: 'ORD102',
        customerId: 'CUST102',
        customerName: 'Miguel Rodriguez',
        customerPhone: '+639181234569',
        pickupAddress: 'Ayala Center Cebu, Cardinal Rosales Ave',
        deliveryAddress: 'Cebu Business Park, Cardinal Rosales Ave',
        pickupLat: 10.3157,
        pickupLng: 123.9026,
        deliveryLat: 10.3199,
        deliveryLng: 123.9075,
        distance: 1.5,
        deliveryFee: OrderModel.calculateDeliveryFee(1.5), // PHP 80
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(1.5)), // PHP 14.40
        status: OrderStatus.delivered,
        createdAt: now.subtract(Duration(days: 1, hours: 4, minutes: 15)),
        acceptedAt: now.subtract(Duration(days: 1, hours: 4, minutes: 13)),
        pickedUpAt: now.subtract(Duration(days: 1, hours: 3, minutes: 50)),
        deliveredAt: now.subtract(Duration(days: 1, hours: 3, minutes: 25)),
        paymentMethod: PaymentMethod.cash,
        orderNumber: 'LGN-${(now.millisecondsSinceEpoch - 86400000).toString().substring(8)}102',
        specialInstructions: 'Office building - 15th floor',
      ),

      OrderModel(
        id: 'ORD103',
        customerId: 'CUST103',
        customerName: 'Grace Fernandez',
        customerPhone: '+639191234570',
        pickupAddress: 'Robinson\'s Galleria Cebu, General Maxilom Ave',
        deliveryAddress: 'Mango Square Mall, N. Escario Street',
        pickupLat: 10.3132,
        pickupLng: 123.8937,
        deliveryLat: 10.3098,
        deliveryLng: 123.8924,
        distance: 0.8,
        deliveryFee: OrderModel.calculateDeliveryFee(0.8), // PHP 73
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(0.8)), // PHP 13.14
        status: OrderStatus.delivered,
        createdAt: now.subtract(Duration(days: 1, hours: 6, minutes: 45)),
        acceptedAt: now.subtract(Duration(days: 1, hours: 6, minutes: 43)),
        pickedUpAt: now.subtract(Duration(days: 1, hours: 6, minutes: 20)),
        deliveredAt: now.subtract(Duration(days: 1, hours: 6, minutes: 5)),
        paymentMethod: PaymentMethod.gcash,
        orderNumber: 'LGN-${(now.millisecondsSinceEpoch - 86400000).toString().substring(8)}103',
      ),

      // 2 days ago
      OrderModel(
        id: 'ORD201',
        customerId: 'CUST201',
        customerName: 'Robert Chen',
        customerPhone: '+639201234571',
        pickupAddress: 'IT Park, Apas, Lahug',
        deliveryAddress: 'Escario Central Mall, Escario Street',
        pickupLat: 10.3265,
        pickupLng: 123.9068,
        deliveryLat: 10.3142,
        deliveryLng: 123.8945,
        distance: 2.8,
        deliveryFee: OrderModel.calculateDeliveryFee(2.8), // PHP 93
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(2.8)), // PHP 16.74
        status: OrderStatus.delivered,
        createdAt: now.subtract(Duration(days: 2, hours: 3, minutes: 20)),
        acceptedAt: now.subtract(Duration(days: 2, hours: 3, minutes: 18)),
        pickedUpAt: now.subtract(Duration(days: 2, hours: 2, minutes: 55)),
        deliveredAt: now.subtract(Duration(days: 2, hours: 2, minutes: 25)),
        paymentMethod: PaymentMethod.card,
        orderNumber: 'LGN-${(now.millisecondsSinceEpoch - 172800000).toString().substring(8)}201',
        isPriority: true,
      ),

      OrderModel(
        id: 'ORD202',
        customerId: 'CUST202',
        customerName: 'Sandra Uy',
        customerPhone: '+639211234572',
        pickupAddress: 'Capitol Site, Cebu City',
        deliveryAddress: 'Fuente Circle, Lahug',
        pickupLat: 10.3117,
        pickupLng: 123.8953,
        deliveryLat: 10.3201,
        deliveryLng: 123.8945,
        distance: 1.2,
        deliveryFee: OrderModel.calculateDeliveryFee(1.2), // PHP 77
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(1.2)), // PHP 13.86
        status: OrderStatus.delivered,
        createdAt: now.subtract(Duration(days: 2, hours: 5, minutes: 40)),
        acceptedAt: now.subtract(Duration(days: 2, hours: 5, minutes: 38)),
        pickedUpAt: now.subtract(Duration(days: 2, hours: 5, minutes: 15)),
        deliveredAt: now.subtract(Duration(days: 2, hours: 4, minutes: 58)),
        paymentMethod: PaymentMethod.cash,
        orderNumber: 'LGN-${(now.millisecondsSinceEpoch - 172800000).toString().substring(8)}202',
      ),

      // 3 days ago
      OrderModel(
        id: 'ORD301',
        customerId: 'CUST301',
        customerName: 'David Tan',
        customerPhone: '+639221234573',
        pickupAddress: 'Banilad Town Centre, Gov. M. Cuenco Ave',
        deliveryAddress: 'SM Seaside City Cebu, South Road Properties',
        pickupLat: 10.3368,
        pickupLng: 123.9118,
        deliveryLat: 10.2648,
        deliveryLng: 123.8820,
        distance: 8.2,
        deliveryFee: OrderModel.calculateDeliveryFee(8.2), // PHP 147
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(8.2)), // PHP 26.46
        status: OrderStatus.delivered,
        createdAt: now.subtract(Duration(days: 3, hours: 1, minutes: 50)),
        acceptedAt: now.subtract(Duration(days: 3, hours: 1, minutes: 48)),
        pickedUpAt: now.subtract(Duration(days: 3, hours: 1, minutes: 25)),
        deliveredAt: now.subtract(Duration(days: 3, minutes: 45)),
        paymentMethod: PaymentMethod.gcash,
        orderNumber: 'LGN-${(now.millisecondsSinceEpoch - 259200000).toString().substring(8)}301',
        specialInstructions: 'Large package - fragile',
        isPriority: true,
      ),
    ];
  }

  // Accept an order (move from available to accepted)
  static bool acceptOrder(String orderId) {
    final orderIndex = _availableOrders.indexWhere((order) => order.id == orderId);
    if (orderIndex != -1) {
      final order = _availableOrders[orderIndex];
      final acceptedOrder = order.copyWith(
        status: OrderStatus.accepted,
        acceptedAt: DateTime.now(),
      );
      
      _availableOrders.removeAt(orderIndex);
      // In a real app, this would go to active orders
      return true;
    }
    return false;
  }

  // Decline an order (remove from available)
  static bool declineOrder(String orderId) {
    final orderIndex = _availableOrders.indexWhere((order) => order.id == orderId);
    if (orderIndex != -1) {
      _availableOrders.removeAt(orderIndex);
      return true;
    }
    return false;
  }

  // Update order status
  static bool updateOrderStatus(String orderId, OrderStatus newStatus) {
    // This would typically update the order in the backend
    // For mock purposes, we'll just return true
    return true;
  }

  // Get order statistics
  static Map<String, dynamic> getOrderStatistics() {
    final totalOrders = _orderHistory.length;
    final totalEarnings = _orderHistory.fold<double>(
      0.0, 
      (sum, order) => sum + order.riderCommission,
    );
    final totalDistance = _orderHistory.fold<double>(
      0.0,
      (sum, order) => sum + order.distance,
    );

    return {
      'totalOrders': totalOrders,
      'totalEarnings': totalEarnings,
      'totalDistance': totalDistance,
      'averageEarningsPerOrder': totalOrders > 0 ? totalEarnings / totalOrders : 0.0,
      'averageDistance': totalOrders > 0 ? totalDistance / totalOrders : 0.0,
    };
  }
}