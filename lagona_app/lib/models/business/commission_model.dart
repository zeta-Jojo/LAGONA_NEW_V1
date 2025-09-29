class Commission {
  final String id;
  final double businessHubRate;
  final double loadingStationRate;
  final double riderRate;
  final double deliveryFee;
  final double totalAmount;
  final DateTime createdAt;
  final String orderId;
  
  Commission({
    required this.id,
    required this.businessHubRate,
    required this.loadingStationRate,
    required this.riderRate,
    required this.deliveryFee,
    required this.totalAmount,
    required this.createdAt,
    required this.orderId,
  });

  // Default commission rates based on business requirements
  static const double defaultBusinessHubRate = 0.50; // 50%
  static const double defaultLoadingStationRate = 0.20; // 20%
  static const double defaultRiderRate = 0.18; // 18%
  static const double platformRate = 0.12; // Remaining 12%

  // Base delivery fee calculation
  static const double baseDeliveryFee = 65.0; // PHP 65 base
  static const double perKilometerRate = 10.0; // PHP 10 per km

  /// Calculate delivery fee based on distance
  static double calculateDeliveryFee(double distanceInKm) {
    return baseDeliveryFee + (distanceInKm * perKilometerRate);
  }

  /// Calculate commission distribution
  static CommissionDistribution calculateDistribution({
    required double deliveryFee,
    double? customBusinessHubRate,
    double? customLoadingStationRate,
    double? customRiderRate,
  }) {
    final businessHubRate = customBusinessHubRate ?? defaultBusinessHubRate;
    final loadingStationRate = customLoadingStationRate ?? defaultLoadingStationRate;
    final riderRate = customRiderRate ?? defaultRiderRate;

    final businessHubAmount = deliveryFee * businessHubRate;
    final loadingStationAmount = deliveryFee * loadingStationRate;
    final riderAmount = deliveryFee * riderRate;
    final platformAmount = deliveryFee - businessHubAmount - loadingStationAmount - riderAmount;

    return CommissionDistribution(
      businessHubAmount: businessHubAmount,
      loadingStationAmount: loadingStationAmount,
      riderAmount: riderAmount,
      platformAmount: platformAmount,
      totalDeliveryFee: deliveryFee,
      businessHubRate: businessHubRate,
      loadingStationRate: loadingStationRate,
      riderRate: riderRate,
    );
  }

  /// Create commission record from order
  factory Commission.fromOrder({
    required String orderId,
    required double distanceInKm,
    double? customBusinessHubRate,
    double? customLoadingStationRate,
    double? customRiderRate,
  }) {
    final deliveryFee = calculateDeliveryFee(distanceInKm);
    final distribution = calculateDistribution(
      deliveryFee: deliveryFee,
      customBusinessHubRate: customBusinessHubRate,
      customLoadingStationRate: customLoadingStationRate,
      customRiderRate: customRiderRate,
    );

    return Commission(
      id: 'comm_${DateTime.now().millisecondsSinceEpoch}',
      businessHubRate: distribution.businessHubRate,
      loadingStationRate: distribution.loadingStationRate,
      riderRate: distribution.riderRate,
      deliveryFee: deliveryFee,
      totalAmount: deliveryFee,
      createdAt: DateTime.now(),
      orderId: orderId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'businessHubRate': businessHubRate,
      'loadingStationRate': loadingStationRate,
      'riderRate': riderRate,
      'deliveryFee': deliveryFee,
      'totalAmount': totalAmount,
      'createdAt': createdAt.toIso8601String(),
      'orderId': orderId,
    };
  }

  factory Commission.fromJson(Map<String, dynamic> json) {
    return Commission(
      id: json['id'],
      businessHubRate: json['businessHubRate'].toDouble(),
      loadingStationRate: json['loadingStationRate'].toDouble(),
      riderRate: json['riderRate'].toDouble(),
      deliveryFee: json['deliveryFee'].toDouble(),
      totalAmount: json['totalAmount'].toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      orderId: json['orderId'],
    );
  }
}

class CommissionDistribution {
  final double businessHubAmount;
  final double loadingStationAmount;
  final double riderAmount;
  final double platformAmount;
  final double totalDeliveryFee;
  final double businessHubRate;
  final double loadingStationRate;
  final double riderRate;

  CommissionDistribution({
    required this.businessHubAmount,
    required this.loadingStationAmount,
    required this.riderAmount,
    required this.platformAmount,
    required this.totalDeliveryFee,
    required this.businessHubRate,
    required this.loadingStationRate,
    required this.riderRate,
  });

  double get platformRate => platformAmount / totalDeliveryFee;

  /// Validate that distribution adds up to 100%
  bool get isValid {
    final total = businessHubRate + loadingStationRate + riderRate + platformRate;
    return (total - 1.0).abs() < 0.001; // Allow for floating point precision
  }

  @override
  String toString() {
    return 'Commission Distribution:\n'
           'Business Hub: PHP ${businessHubAmount.toStringAsFixed(2)} (${(businessHubRate * 100).toStringAsFixed(1)}%)\n'
           'Loading Station: PHP ${loadingStationAmount.toStringAsFixed(2)} (${(loadingStationRate * 100).toStringAsFixed(1)}%)\n'
           'Rider: PHP ${riderAmount.toStringAsFixed(2)} (${(riderRate * 100).toStringAsFixed(1)}%)\n'
           'Platform: PHP ${platformAmount.toStringAsFixed(2)} (${(platformRate * 100).toStringAsFixed(1)}%)\n'
           'Total: PHP ${totalDeliveryFee.toStringAsFixed(2)}';
  }
}