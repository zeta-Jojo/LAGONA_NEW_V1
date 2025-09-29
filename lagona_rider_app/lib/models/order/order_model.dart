class OrderModel {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String pickupAddress;
  final String deliveryAddress;
  final double pickupLat;
  final double pickupLng;
  final double deliveryLat;
  final double deliveryLng;
  final double distance;
  final double deliveryFee;
  final double riderCommission;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final String? specialInstructions;
  final PaymentMethod paymentMethod;
  final bool isPriority;
  final String orderNumber;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.pickupAddress,
    required this.deliveryAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.deliveryLat,
    required this.deliveryLng,
    required this.distance,
    required this.deliveryFee,
    required this.riderCommission,
    required this.status,
    required this.createdAt,
    this.acceptedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.specialInstructions,
    required this.paymentMethod,
    this.isPriority = false,
    required this.orderNumber,
  });

  // Calculate rider commission: 18% of delivery fee
  static double calculateRiderCommission(double deliveryFee) {
    return deliveryFee * 0.18;
  }

  // Calculate delivery fee: PHP 65 base + PHP 10 per km
  static double calculateDeliveryFee(double distanceKm) {
    return 65.0 + (distanceKm * 10.0);
  }

  OrderModel copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? pickupAddress,
    String? deliveryAddress,
    double? pickupLat,
    double? pickupLng,
    double? deliveryLat,
    double? deliveryLng,
    double? distance,
    double? deliveryFee,
    double? riderCommission,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
    String? specialInstructions,
    PaymentMethod? paymentMethod,
    bool? isPriority,
    String? orderNumber,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      deliveryLat: deliveryLat ?? this.deliveryLat,
      deliveryLng: deliveryLng ?? this.deliveryLng,
      distance: distance ?? this.distance,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      riderCommission: riderCommission ?? this.riderCommission,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      specialInstructions: specialInstructions ?? this.specialInstructions,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPriority: isPriority ?? this.isPriority,
      orderNumber: orderNumber ?? this.orderNumber,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'deliveryLat': deliveryLat,
      'deliveryLng': deliveryLng,
      'distance': distance,
      'deliveryFee': deliveryFee,
      'riderCommission': riderCommission,
      'status': status.toString(),
      'createdAt': createdAt.toIso8601String(),
      'acceptedAt': acceptedAt?.toIso8601String(),
      'pickedUpAt': pickedUpAt?.toIso8601String(),
      'deliveredAt': deliveredAt?.toIso8601String(),
      'specialInstructions': specialInstructions,
      'paymentMethod': paymentMethod.toString(),
      'isPriority': isPriority,
      'orderNumber': orderNumber,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      customerId: json['customerId'],
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      pickupAddress: json['pickupAddress'],
      deliveryAddress: json['deliveryAddress'],
      pickupLat: json['pickupLat'].toDouble(),
      pickupLng: json['pickupLng'].toDouble(),
      deliveryLat: json['deliveryLat'].toDouble(),
      deliveryLng: json['deliveryLng'].toDouble(),
      distance: json['distance'].toDouble(),
      deliveryFee: json['deliveryFee'].toDouble(),
      riderCommission: json['riderCommission'].toDouble(),
      status: OrderStatus.values.firstWhere((e) => e.toString() == json['status']),
      createdAt: DateTime.parse(json['createdAt']),
      acceptedAt: json['acceptedAt'] != null ? DateTime.parse(json['acceptedAt']) : null,
      pickedUpAt: json['pickedUpAt'] != null ? DateTime.parse(json['pickedUpAt']) : null,
      deliveredAt: json['deliveredAt'] != null ? DateTime.parse(json['deliveredAt']) : null,
      specialInstructions: json['specialInstructions'],
      paymentMethod: PaymentMethod.values.firstWhere((e) => e.toString() == json['paymentMethod']),
      isPriority: json['isPriority'] ?? false,
      orderNumber: json['orderNumber'],
    );
  }
}

enum OrderStatus {
  pending,              // New order, not yet accepted
  accepted,             // Rider accepted, waiting for merchant preparation
  waitingForMerchant,   // Order accepted, merchant needs to prepare items
  merchantPreparing,    // Merchant is actively preparing the order
  readyForPickup,       // Items ready, rider can pickup
  enRoute,              // Rider going to pickup location
  pickedUp,             // Items collected from merchant
  delivering,           // Rider delivering to customer
  delivered,            // Order completed successfully
  cancelled,            // Order cancelled
}

enum PaymentMethod {
  cash,
  gcash,
  card,
}

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'New Order';
      case OrderStatus.accepted:
        return 'Order Accepted';
      case OrderStatus.waitingForMerchant:
        return 'Waiting for Merchant';
      case OrderStatus.merchantPreparing:
        return 'Merchant Preparing Order';
      case OrderStatus.readyForPickup:
        return 'Ready for Pickup';
      case OrderStatus.enRoute:
        return 'En Route to Pickup';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.delivering:
        return 'Delivering to Customer';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get riderAction {
    switch (this) {
      case OrderStatus.pending:
        return 'Accept Order';
      case OrderStatus.accepted:
        return 'Waiting...';
      case OrderStatus.waitingForMerchant:
        return 'Wait for Merchant';
      case OrderStatus.merchantPreparing:
        return 'Merchant Preparing';
      case OrderStatus.readyForPickup:
        return 'Go to Pickup';
      case OrderStatus.enRoute:
        return 'Confirm Pickup';
      case OrderStatus.pickedUp:
        return 'Start Delivery';
      case OrderStatus.delivering:
        return 'Complete Delivery';
      case OrderStatus.delivered:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

extension PaymentMethodExtension on PaymentMethod {
  String get displayName {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.gcash:
        return 'GCash';
      case PaymentMethod.card:
        return 'Card';
    }
  }
}