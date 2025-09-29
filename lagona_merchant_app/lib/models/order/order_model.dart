import 'package:json_annotation/json_annotation.dart';

part 'order_model.g.dart';

@JsonSerializable(explicitToJson: true)
class OrderModel {
  final String id;
  final String customerId;
  final String merchantId;
  final String? riderId;
  final String? loadingStationId;
  final String? businessHubId;
  final OrderStatus status;
  final double totalAmount;
  final double deliveryFee;
  final double distanceKm;
  final bool commissionDistributed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<OrderItemModel>? items;
  final CustomerInfo? customer;
  final DeliveryInfo? delivery;

  const OrderModel({
    required this.id,
    required this.customerId,
    required this.merchantId,
    this.riderId,
    this.loadingStationId,
    this.businessHubId,
    required this.status,
    required this.totalAmount,
    required this.deliveryFee,
    required this.distanceKm,
    required this.commissionDistributed,
    required this.createdAt,
    required this.updatedAt,
    this.items,
    this.customer,
    this.delivery,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderModelToJson(this);

  OrderModel copyWith({
    String? id,
    String? customerId,
    String? merchantId,
    String? riderId,
    String? loadingStationId,
    String? businessHubId,
    OrderStatus? status,
    double? totalAmount,
    double? deliveryFee,
    double? distanceKm,
    bool? commissionDistributed,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<OrderItemModel>? items,
    CustomerInfo? customer,
    DeliveryInfo? delivery,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      merchantId: merchantId ?? this.merchantId,
      riderId: riderId ?? this.riderId,
      loadingStationId: loadingStationId ?? this.loadingStationId,
      businessHubId: businessHubId ?? this.businessHubId,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      distanceKm: distanceKm ?? this.distanceKm,
      commissionDistributed: commissionDistributed ?? this.commissionDistributed,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      items: items ?? this.items,
      customer: customer ?? this.customer,
      delivery: delivery ?? this.delivery,
    );
  }

  // Helper methods
  bool get isPending => status == OrderStatus.pending;
  bool get isConfirmed => status == OrderStatus.confirmed;
  bool get isPreparing => status == OrderStatus.preparing;
  bool get isReady => status == OrderStatus.ready;
  bool get isPickedUp => status == OrderStatus.pickedUp;
  bool get isDelivered => status == OrderStatus.delivered;
  bool get isCancelled => status == OrderStatus.cancelled;
  bool get isCompleted => isDelivered;
  bool get canAccept => isPending;
  bool get canReject => isPending;
  bool get canPrepare => isConfirmed;
  bool get canMarkReady => isPreparing;

  int get itemCount => items?.fold<int>(0, (sum, item) => sum + item.quantity) ?? 0;

  String get statusDisplayText {
    switch (status) {
      case OrderStatus.pending:
        return 'New Order';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready for Pickup';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

@JsonEnum()
enum OrderStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('confirmed')
  confirmed,
  @JsonValue('preparing')
  preparing,
  @JsonValue('ready')
  ready,
  @JsonValue('picked_up')
  pickedUp,
  @JsonValue('delivered')
  delivered,
  @JsonValue('cancelled')
  cancelled,
}

@JsonSerializable()
class OrderItemModel {
  final String id;
  final String orderId;
  final String itemId;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final Map<String, dynamic> variations;
  final String? specialInstructions;
  final String? itemName;
  final String? itemImageUrl;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.itemId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.variations,
    this.specialInstructions,
    this.itemName,
    this.itemImageUrl,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) =>
      _$OrderItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$OrderItemModelToJson(this);
}

@JsonSerializable()
class CustomerInfo {
  final String id;
  final String fullName;
  final String? phoneNumber;
  final String? profileImageUrl;
  final String? deliveryAddress;

  const CustomerInfo({
    required this.id,
    required this.fullName,
    this.phoneNumber,
    this.profileImageUrl,
    this.deliveryAddress,
  });

  factory CustomerInfo.fromJson(Map<String, dynamic> json) =>
      _$CustomerInfoFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerInfoToJson(this);
}

@JsonSerializable()
class DeliveryInfo {
  final String? riderId;
  final String? riderName;
  final String? riderPhone;
  final String? riderLocation;
  final DateTime? estimatedDeliveryTime;
  final String? deliveryAddress;
  final Map<String, dynamic>? coordinates;

  const DeliveryInfo({
    this.riderId,
    this.riderName,
    this.riderPhone,
    this.riderLocation,
    this.estimatedDeliveryTime,
    this.deliveryAddress,
    this.coordinates,
  });

  factory DeliveryInfo.fromJson(Map<String, dynamic> json) =>
      _$DeliveryInfoFromJson(json);

  Map<String, dynamic> toJson() => _$DeliveryInfoToJson(this);
}