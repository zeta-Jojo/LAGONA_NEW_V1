class EarningsModel {
  final String id;
  final String riderId;
  final DateTime date;
  final double totalEarnings;
  final double totalDeliveryFees;
  final double riderCommission;
  final int totalDeliveries;
  final double totalDistance;
  final Duration totalOnlineTime;
  final List<DeliveryEarning> deliveries;

  EarningsModel({
    required this.id,
    required this.riderId,
    required this.date,
    required this.totalEarnings,
    required this.totalDeliveryFees,
    required this.riderCommission,
    required this.totalDeliveries,
    required this.totalDistance,
    required this.totalOnlineTime,
    required this.deliveries,
  });

  // Calculate average earnings per delivery
  double get averageEarningsPerDelivery {
    return totalDeliveries > 0 ? totalEarnings / totalDeliveries : 0.0;
  }

  // Calculate average earnings per hour
  double get averageEarningsPerHour {
    final hours = totalOnlineTime.inMinutes / 60.0;
    return hours > 0 ? totalEarnings / hours : 0.0;
  }

  // Calculate average distance per delivery
  double get averageDistancePerDelivery {
    return totalDeliveries > 0 ? totalDistance / totalDeliveries : 0.0;
  }

  EarningsModel copyWith({
    String? id,
    String? riderId,
    DateTime? date,
    double? totalEarnings,
    double? totalDeliveryFees,
    double? riderCommission,
    int? totalDeliveries,
    double? totalDistance,
    Duration? totalOnlineTime,
    List<DeliveryEarning>? deliveries,
  }) {
    return EarningsModel(
      id: id ?? this.id,
      riderId: riderId ?? this.riderId,
      date: date ?? this.date,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      totalDeliveryFees: totalDeliveryFees ?? this.totalDeliveryFees,
      riderCommission: riderCommission ?? this.riderCommission,
      totalDeliveries: totalDeliveries ?? this.totalDeliveries,
      totalDistance: totalDistance ?? this.totalDistance,
      totalOnlineTime: totalOnlineTime ?? this.totalOnlineTime,
      deliveries: deliveries ?? this.deliveries,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'riderId': riderId,
      'date': date.toIso8601String(),
      'totalEarnings': totalEarnings,
      'totalDeliveryFees': totalDeliveryFees,
      'riderCommission': riderCommission,
      'totalDeliveries': totalDeliveries,
      'totalDistance': totalDistance,
      'totalOnlineTime': totalOnlineTime.inMinutes,
      'deliveries': deliveries.map((d) => d.toJson()).toList(),
    };
  }

  factory EarningsModel.fromJson(Map<String, dynamic> json) {
    return EarningsModel(
      id: json['id'],
      riderId: json['riderId'],
      date: DateTime.parse(json['date']),
      totalEarnings: json['totalEarnings'].toDouble(),
      totalDeliveryFees: json['totalDeliveryFees'].toDouble(),
      riderCommission: json['riderCommission'].toDouble(),
      totalDeliveries: json['totalDeliveries'],
      totalDistance: json['totalDistance'].toDouble(),
      totalOnlineTime: Duration(minutes: json['totalOnlineTime']),
      deliveries: (json['deliveries'] as List)
          .map((d) => DeliveryEarning.fromJson(d))
          .toList(),
    );
  }
}

class DeliveryEarning {
  final String orderId;
  final String orderNumber;
  final DateTime deliveredAt;
  final double deliveryFee;
  final double riderCommission;
  final double distance;
  final Duration deliveryTime;
  final String pickupAddress;
  final String deliveryAddress;

  DeliveryEarning({
    required this.orderId,
    required this.orderNumber,
    required this.deliveredAt,
    required this.deliveryFee,
    required this.riderCommission,
    required this.distance,
    required this.deliveryTime,
    required this.pickupAddress,
    required this.deliveryAddress,
  });

  DeliveryEarning copyWith({
    String? orderId,
    String? orderNumber,
    DateTime? deliveredAt,
    double? deliveryFee,
    double? riderCommission,
    double? distance,
    Duration? deliveryTime,
    String? pickupAddress,
    String? deliveryAddress,
  }) {
    return DeliveryEarning(
      orderId: orderId ?? this.orderId,
      orderNumber: orderNumber ?? this.orderNumber,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      riderCommission: riderCommission ?? this.riderCommission,
      distance: distance ?? this.distance,
      deliveryTime: deliveryTime ?? this.deliveryTime,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'orderNumber': orderNumber,
      'deliveredAt': deliveredAt.toIso8601String(),
      'deliveryFee': deliveryFee,
      'riderCommission': riderCommission,
      'distance': distance,
      'deliveryTime': deliveryTime.inMinutes,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
    };
  }

  factory DeliveryEarning.fromJson(Map<String, dynamic> json) {
    return DeliveryEarning(
      orderId: json['orderId'],
      orderNumber: json['orderNumber'],
      deliveredAt: DateTime.parse(json['deliveredAt']),
      deliveryFee: json['deliveryFee'].toDouble(),
      riderCommission: json['riderCommission'].toDouble(),
      distance: json['distance'].toDouble(),
      deliveryTime: Duration(minutes: json['deliveryTime']),
      pickupAddress: json['pickupAddress'],
      deliveryAddress: json['deliveryAddress'],
    );
  }
}

class WeeklyEarnings {
  final DateTime weekStartDate;
  final DateTime weekEndDate;
  final double totalEarnings;
  final int totalDeliveries;
  final double totalDistance;
  final Duration totalOnlineTime;
  final List<EarningsModel> dailyEarnings;

  WeeklyEarnings({
    required this.weekStartDate,
    required this.weekEndDate,
    required this.totalEarnings,
    required this.totalDeliveries,
    required this.totalDistance,
    required this.totalOnlineTime,
    required this.dailyEarnings,
  });

  double get averageDailyEarnings {
    return dailyEarnings.isNotEmpty ? totalEarnings / dailyEarnings.length : 0.0;
  }

  double get averageEarningsPerHour {
    final hours = totalOnlineTime.inMinutes / 60.0;
    return hours > 0 ? totalEarnings / hours : 0.0;
  }

  EarningsModel? get bestDay {
    if (dailyEarnings.isEmpty) return null;
    return dailyEarnings.reduce((a, b) => a.totalEarnings > b.totalEarnings ? a : b);
  }
}

class MonthlyEarnings {
  final int month;
  final int year;
  final double totalEarnings;
  final int totalDeliveries;
  final double totalDistance;
  final Duration totalOnlineTime;
  final List<WeeklyEarnings> weeklyEarnings;

  MonthlyEarnings({
    required this.month,
    required this.year,
    required this.totalEarnings,
    required this.totalDeliveries,
    required this.totalDistance,
    required this.totalOnlineTime,
    required this.weeklyEarnings,
  });

  double get averageWeeklyEarnings {
    return weeklyEarnings.isNotEmpty ? totalEarnings / weeklyEarnings.length : 0.0;
  }

  double get averageEarningsPerHour {
    final hours = totalOnlineTime.inMinutes / 60.0;
    return hours > 0 ? totalEarnings / hours : 0.0;
  }

  WeeklyEarnings? get bestWeek {
    if (weeklyEarnings.isEmpty) return null;
    return weeklyEarnings.reduce((a, b) => a.totalEarnings > b.totalEarnings ? a : b);
  }
}