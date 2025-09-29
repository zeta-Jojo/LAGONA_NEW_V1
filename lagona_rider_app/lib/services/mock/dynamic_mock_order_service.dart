import 'dart:math';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../models/order/order_model.dart';
import '../location/location_service.dart';

class DynamicMockOrderService {
  static List<OrderModel> _availableOrders = [];
  static List<OrderModel> _activeOrders = []; // Orders in progress (accepted, enRoute, etc.)
  static List<OrderModel> _orderHistory = [];
  static LatLng? _lastKnownLocation;

  // Generate orders near current location
  static List<OrderModel> getAvailableOrders() {
    final currentLocation = _getCurrentLocation();
    
    // Regenerate if location changed significantly or no orders exist
    if (_shouldRegenerateOrders(currentLocation)) {
      _lastKnownLocation = currentLocation;
      _generateNearbyOrders(currentLocation);
      _generateActiveOrders(currentLocation); // Generate some active orders for demo
    }
    
    return _availableOrders;
  }

  // Get orders that rider has accepted and are in progress
  static List<OrderModel> getActiveOrders() {
    return _activeOrders;
  }

  // Get all orders for display (available + active)
  static List<OrderModel> getAllCurrentOrders() {
    final currentLocation = _getCurrentLocation();
    
    // Ensure we always have some orders for demo purposes
    if (_availableOrders.isEmpty && _activeOrders.isEmpty) {
      _generateNearbyOrders(currentLocation);
      _generateActiveOrders(currentLocation);
    }
    
    return [..._activeOrders, ..._availableOrders];
  }

  static LatLng _getCurrentLocation() {
    final locationResult = LocationService.instance.currentLocationResult;
    if (locationResult.hasLocation) {
      return LatLng(
        locationResult.position!.latitude,
        locationResult.position!.longitude,
      );
    }
    // Default to Cebu City if no location
    return const LatLng(10.3157, 123.8854);
  }

  static bool _shouldRegenerateOrders(LatLng currentLocation) {
    if (_availableOrders.isEmpty) return true;
    if (_lastKnownLocation == null) return true;
    
    // Regenerate if moved more than 500 meters
    final distance = LocationService.instance.calculateDistance(
      _lastKnownLocation!.latitude,
      _lastKnownLocation!.longitude,
      currentLocation.latitude,
      currentLocation.longitude,
    );
    
    return distance > 500; // 500 meters
  }

  static void _generateNearbyOrders(LatLng centerLocation) {
    final now = DateTime.now();
    final random = Random();
    
    _availableOrders.clear();
    
    // Generate 3-5 pending orders within 3km radius  
    final orderCount = 3 + random.nextInt(3);
    
    for (int i = 0; i < orderCount; i++) {
      // Generate pickup location within 3km radius
      final pickupLocation = _generateNearbyLocation(centerLocation, 0.5, 3.0);
      
      // Generate delivery location within 5km from pickup
      final deliveryLocation = _generateNearbyLocation(pickupLocation, 0.3, 5.0);
      
      final distance = LocationService.instance.calculateDistance(
        pickupLocation.latitude,
        pickupLocation.longitude,
        deliveryLocation.latitude,
        deliveryLocation.longitude,
      ) / 1000; // Convert to kilometers
      
      final deliveryFee = OrderModel.calculateDeliveryFee(distance);
      final riderCommission = OrderModel.calculateRiderCommission(deliveryFee);
      
      // Generate realistic addresses based on location
      final pickupAddress = _generateRealisticAddress(pickupLocation, 'pickup');
      final deliveryAddress = _generateRealisticAddress(deliveryLocation, 'delivery');
      
      _availableOrders.add(OrderModel(
        id: 'ORD00${i + 1}',
        customerId: 'CUST00${i + 1}',
        customerName: _generateCustomerName(),
        customerPhone: '+6391${random.nextInt(90000000) + 10000000}',
        pickupAddress: pickupAddress,
        deliveryAddress: deliveryAddress,
        pickupLat: pickupLocation.latitude,
        pickupLng: pickupLocation.longitude,
        deliveryLat: deliveryLocation.latitude,
        deliveryLng: deliveryLocation.longitude,
        distance: distance,
        deliveryFee: deliveryFee,
        riderCommission: riderCommission,
        status: OrderStatus.pending,
        createdAt: now.subtract(Duration(minutes: random.nextInt(30) + 1)),
        paymentMethod: PaymentMethod.values[random.nextInt(PaymentMethod.values.length)],
        isPriority: random.nextBool() && i < 2, // First 2 orders might be priority
        orderNumber: 'LGN-${now.millisecondsSinceEpoch.toString().substring(8)}${i.toString().padLeft(3, '0')}',
        specialInstructions: _generateSpecialInstructions(),
      ));
    }
    
    // Sort by creation time (newest first)
    _availableOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Generate active orders in different workflow states for demo
  static void _generateActiveOrders(LatLng centerLocation) {
    final now = DateTime.now();
    final random = Random();
    
    _activeOrders.clear();
    
    // Generate 2-4 active orders in different states
    final activeOrderStates = [
      OrderStatus.waitingForMerchant,  // Waiting for merchant to prepare
      OrderStatus.merchantPreparing,   // Merchant is preparing order
      OrderStatus.readyForPickup,      // Ready for rider pickup
      OrderStatus.enRoute,             // Going to pickup location  
      OrderStatus.pickedUp,            // Items picked up from merchant
      OrderStatus.delivering,          // Currently delivering to customer
    ];
    
    for (int i = 0; i < activeOrderStates.length && i < 4; i++) {
      final pickupLocation = _generateNearbyLocation(centerLocation, 0.3, 2.5);
      final deliveryLocation = _generateNearbyLocation(pickupLocation, 0.2, 4.0);
      
      final distance = LocationService.instance.calculateDistance(
        pickupLocation.latitude,
        pickupLocation.longitude,
        deliveryLocation.latitude,
        deliveryLocation.longitude,
      ) / 1000;
      
      final deliveryFee = OrderModel.calculateDeliveryFee(distance);
      final riderCommission = OrderModel.calculateRiderCommission(deliveryFee);
      final status = activeOrderStates[i];
      
      // Calculate timestamps based on status
      final createdAt = now.subtract(Duration(minutes: 45 + random.nextInt(30)));
      DateTime? acceptedAt;
      DateTime? pickedUpAt;
      
      if (status == OrderStatus.waitingForMerchant) {
        acceptedAt = now.subtract(Duration(minutes: 8 + random.nextInt(5)));
      } else if (status == OrderStatus.merchantPreparing) {
        acceptedAt = now.subtract(Duration(minutes: 12 + random.nextInt(8)));
      } else if (status == OrderStatus.readyForPickup) {
        acceptedAt = now.subtract(Duration(minutes: 15 + random.nextInt(10)));
      } else if (status == OrderStatus.enRoute) {
        acceptedAt = now.subtract(Duration(minutes: 20 + random.nextInt(5)));
      } else if (status == OrderStatus.pickedUp) {
        acceptedAt = now.subtract(Duration(minutes: 25 + random.nextInt(10)));
        pickedUpAt = now.subtract(Duration(minutes: 5 + random.nextInt(3)));
      } else if (status == OrderStatus.delivering) {
        acceptedAt = now.subtract(Duration(minutes: 35 + random.nextInt(10)));
        pickedUpAt = now.subtract(Duration(minutes: 15 + random.nextInt(5)));
      }
      
      _activeOrders.add(OrderModel(
        id: 'ACTIVE_${i + 1}',
        customerId: 'CUST_ACTIVE_${i + 1}',
        customerName: _generateCustomerName(),
        customerPhone: '+6391${random.nextInt(90000000) + 10000000}',
        pickupAddress: _generateRealisticAddress(pickupLocation, 'pickup'),
        deliveryAddress: _generateRealisticAddress(deliveryLocation, 'delivery'),
        pickupLat: pickupLocation.latitude,
        pickupLng: pickupLocation.longitude,
        deliveryLat: deliveryLocation.latitude,
        deliveryLng: deliveryLocation.longitude,
        distance: distance,
        deliveryFee: deliveryFee,
        riderCommission: riderCommission,
        status: status,
        createdAt: createdAt,
        acceptedAt: acceptedAt,
        pickedUpAt: pickedUpAt,
        paymentMethod: PaymentMethod.values[random.nextInt(PaymentMethod.values.length)],
        isPriority: i == 0, // First active order is priority
        orderNumber: 'LGN-ACT-${now.millisecondsSinceEpoch.toString().substring(8)}${i.toString().padLeft(3, '0')}',
        specialInstructions: _generateSpecialInstructions(),
      ));
    }
    
    // Sort active orders by urgency (pickup ready first, then by creation time)
    _activeOrders.sort((a, b) {
      // Pickup ready orders come first
      if (a.status == OrderStatus.pickedUp && b.status != OrderStatus.pickedUp) return -1;
      if (b.status == OrderStatus.pickedUp && a.status != OrderStatus.pickedUp) return 1;
      
      // Then by creation time
      return a.createdAt.compareTo(b.createdAt);
    });
  }

  // Generate a location within specified radius (min and max km from center)
  static LatLng _generateNearbyLocation(LatLng center, double minKm, double maxKm) {
    final random = Random();
    
    // Convert km to approximate degrees (rough estimate for Philippines)
    final minDegrees = minKm / 111.0; // 1 degree ≈ 111 km
    final maxDegrees = maxKm / 111.0;
    
    // Generate random angle
    final angle = random.nextDouble() * 2 * pi;
    
    // Generate random distance within range
    final distance = minDegrees + random.nextDouble() * (maxDegrees - minDegrees);
    
    // Calculate new coordinates
    final newLat = center.latitude + (distance * cos(angle));
    final newLng = center.longitude + (distance * sin(angle));
    
    return LatLng(newLat, newLng);
  }

  static String _generateRealisticAddress(LatLng location, String type) {
    final random = Random();
    
    // Common street names in Cebu
    final streetNames = [
      'Colon Street', 'Osmeña Boulevard', 'Juan Luna Avenue', 'Gorordo Avenue',
      'Escario Street', 'General Maxilom Avenue', 'Archbishop Reyes Avenue',
      'Salinas Drive', 'Gov. M. Cuenco Avenue', 'Cardinal Rosales Avenue',
      'P. del Rosario Street', 'Jakosalem Street', 'Mango Avenue',
      'V. Rama Avenue', 'Sikatuna Street', 'D. Jakosalem Street'
    ];
    
    // Common establishments
    final pickupPlaces = [
      'McDonald\'s', 'Jollibee', 'KFC', '7-Eleven', 'Mini Stop', 'Chowking',
      'Pizza Hut', 'Greenwich', 'Red Ribbon', 'Goldilocks', 'Mang Inasal',
      'Shakey\'s', 'Kenny Rogers', 'Max\'s Restaurant', 'Pancake House'
    ];
    
    final deliveryPlaces = [
      'Residential Area', 'Barangay Hall', 'Apartment Complex', 'Office Building',
      'Condominium', 'University Campus', 'School', 'Hospital', 'Clinic',
      'Government Office', 'Shopping Center', 'Business District'
    ];
    
    final street = streetNames[random.nextInt(streetNames.length)];
    final building = type == 'pickup' 
        ? pickupPlaces[random.nextInt(pickupPlaces.length)]
        : deliveryPlaces[random.nextInt(deliveryPlaces.length)];
    
    return '$building, $street, Cebu City';
  }

  static String _generateCustomerName() {
    final random = Random();
    final firstNames = [
      'Maria', 'John', 'Ana', 'Carlos', 'Elena', 'Miguel', 'Grace', 'Robert',
      'Patricia', 'David', 'Sandra', 'Luis', 'Carmen', 'Jose', 'Linda',
      'Antonio', 'Rosa', 'Manuel', 'Isabel', 'Francisco'
    ];
    
    final lastNames = [
      'Santos', 'Dela Cruz', 'Reyes', 'Mendoza', 'Torres', 'Rodriguez',
      'Fernandez', 'Chen', 'Lim', 'Uy', 'Tan', 'Garcia', 'Cruz',
      'Ramos', 'Flores', 'Castillo', 'Morales', 'Herrera', 'Gutierrez'
    ];
    
    final firstName = firstNames[random.nextInt(firstNames.length)];
    final lastName = lastNames[random.nextInt(lastNames.length)];
    
    return '$firstName $lastName';
  }

  static String? _generateSpecialInstructions() {
    final random = Random();
    
    if (random.nextDouble() < 0.4) return null; // 40% chance of no instructions
    
    final instructions = [
      'Call when you arrive',
      'Meet at the main entrance',
      'Please handle with care - fragile items',
      'Ring the doorbell twice',
      'Leave at the reception desk',
      'Contact me when you\'re nearby',
      'Park at the side entrance',
      'Ask for the building guard',
      'Use the service elevator',
      'Knock on the door, doorbell is broken',
    ];
    
    return instructions[random.nextInt(instructions.length)];
  }

  // Keep existing methods for order management
  static List<OrderModel> getOrderHistory() {
    if (_orderHistory.isEmpty) {
      _generateOrderHistory();
    }
    return _orderHistory;
  }

  static void _generateOrderHistory() {
    // Generate some sample history orders near current location
    final now = DateTime.now();
    final currentLocation = _getCurrentLocation();
    
    for (int i = 0; i < 10; i++) {
      final pickupLocation = _generateNearbyLocation(currentLocation, 0.5, 4.0);
      final deliveryLocation = _generateNearbyLocation(pickupLocation, 0.2, 3.0);
      
      final distance = LocationService.instance.calculateDistance(
        pickupLocation.latitude,
        pickupLocation.longitude,
        deliveryLocation.latitude,
        deliveryLocation.longitude,
      ) / 1000;
      
      _orderHistory.add(OrderModel(
        id: 'HIST_${i.toString().padLeft(3, '0')}',
        customerId: 'HIST_CUST_$i',
        customerName: _generateCustomerName(),
        customerPhone: '+6391${Random().nextInt(90000000) + 10000000}',
        pickupAddress: _generateRealisticAddress(pickupLocation, 'pickup'),
        deliveryAddress: _generateRealisticAddress(deliveryLocation, 'delivery'),
        pickupLat: pickupLocation.latitude,
        pickupLng: pickupLocation.longitude,
        deliveryLat: deliveryLocation.latitude,
        deliveryLng: deliveryLocation.longitude,
        distance: distance,
        deliveryFee: OrderModel.calculateDeliveryFee(distance),
        riderCommission: OrderModel.calculateRiderCommission(OrderModel.calculateDeliveryFee(distance)),
        status: OrderStatus.delivered,
        createdAt: now.subtract(Duration(hours: Random().nextInt(72) + 1)),
        acceptedAt: now.subtract(Duration(hours: Random().nextInt(72) + 1)),
        deliveredAt: now.subtract(Duration(hours: Random().nextInt(72) + 1)),
        paymentMethod: PaymentMethod.values[Random().nextInt(PaymentMethod.values.length)],
        orderNumber: 'LGN-HIST-${i.toString().padLeft(3, '0')}',
      ));
    }
  }

  // Order management methods following FLOW.md workflow
  static bool acceptOrder(String orderId) {
    final orderIndex = _availableOrders.indexWhere((order) => order.id == orderId);
    if (orderIndex != -1) {
      final order = _availableOrders.removeAt(orderIndex);
      
      // Move to active orders with "accepted" status (waiting for merchant)
      final acceptedOrder = order.copyWith(
        status: OrderStatus.accepted,
        acceptedAt: DateTime.now(),
      );
      _activeOrders.add(acceptedOrder);
      
      return true;
    }
    return false;
  }

  static bool declineOrder(String orderId) {
    final orderIndex = _availableOrders.indexWhere((order) => order.id == orderId);
    if (orderIndex != -1) {
      _availableOrders.removeAt(orderIndex);
      return true;
    }
    return false;
  }

  // Update order status following the workflow: accepted → enRoute → pickedUp → delivering → delivered
  static bool updateOrderStatus(String orderId, OrderStatus newStatus) {
    // Check active orders first
    final activeIndex = _activeOrders.indexWhere((order) => order.id == orderId);
    if (activeIndex != -1) {
      final order = _activeOrders[activeIndex];
      final now = DateTime.now();
      
      // Update order with new status and appropriate timestamp
      final updatedOrder = order.copyWith(
        status: newStatus,
        pickedUpAt: (newStatus == OrderStatus.pickedUp || newStatus == OrderStatus.delivering) && order.pickedUpAt == null 
            ? now : order.pickedUpAt,
        deliveredAt: newStatus == OrderStatus.delivered ? now : order.deliveredAt,
      );
      
      if (newStatus == OrderStatus.delivered) {
        // Move to history when delivered
        _activeOrders.removeAt(activeIndex);
        _orderHistory.insert(0, updatedOrder);
      } else {
        // Update in active orders
        _activeOrders[activeIndex] = updatedOrder;
      }
      
      return true;
    }
    
    return false;
  }

  // Photo capture simulation (for pickup and delivery)
  static bool capturePhoto(String orderId, String photoType) {
    // In real app, this would use camera and save image
    // For now, just return true to simulate photo capture
    return true;
  }

  // Get order by ID (from any list)
  static OrderModel? getOrderById(String orderId) {
    // Check active orders first
    for (final order in _activeOrders) {
      if (order.id == orderId) return order;
    }
    
    // Check available orders
    for (final order in _availableOrders) {
      if (order.id == orderId) return order;
    }
    
    // Check history
    for (final order in _orderHistory) {
      if (order.id == orderId) return order;
    }
    
    return null;
  }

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

  // Force regenerate orders (useful for testing)
  static void forceRegenerateOrders() {
    _availableOrders.clear();
    _activeOrders.clear();
    _lastKnownLocation = null;
  }
}