import 'package:flutter/foundation.dart';

/// Business Hub Code - Municipality/City level management
class BusinessHubCode {
  final String id;
  final String code; // BHCODE format: BH-{CITY}-{NUMBER} e.g., BH-CEBU-001
  final String municipalityCity;
  final String province;
  final double commissionRate;
  final double topUpBonusRate;
  final bool isActive;
  final DateTime createdAt;
  final String adminId;

  BusinessHubCode({
    required this.id,
    required this.code,
    required this.municipalityCity,
    required this.province,
    this.commissionRate = 0.50, // 50% default
    this.topUpBonusRate = 0.50, // 50% bonus default
    this.isActive = true,
    required this.createdAt,
    required this.adminId,
  });

  static String generateCode(String municipalityCity) {
    final cityCode = municipalityCity.toUpperCase().substring(0, 4.clamp(0, municipalityCity.length));
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'BH-$cityCode-${timestamp.toString().substring(8)}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'municipalityCity': municipalityCity,
      'province': province,
      'commissionRate': commissionRate,
      'topUpBonusRate': topUpBonusRate,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'adminId': adminId,
    };
  }

  factory BusinessHubCode.fromJson(Map<String, dynamic> json) {
    return BusinessHubCode(
      id: json['id'],
      code: json['code'],
      municipalityCity: json['municipalityCity'],
      province: json['province'],
      commissionRate: json['commissionRate']?.toDouble() ?? 0.50,
      topUpBonusRate: json['topUpBonusRate']?.toDouble() ?? 0.50,
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      adminId: json['adminId'],
    );
  }
}

/// Loading Station Code - Area level management
class LoadingStationCode {
  final String id;
  final String code; // LSCODE format: LS-{BHCODE}-{AREA}-{NUMBER} e.g., LS-BH-CEBU-001-LAHUG-001
  final String areaName;
  final String businessHubCode; // Parent BHCODE
  final double commissionRate;
  final double topUpBonusRate;
  final bool isActive;
  final DateTime createdAt;
  final String businessHubId;

  LoadingStationCode({
    required this.id,
    required this.code,
    required this.areaName,
    required this.businessHubCode,
    this.commissionRate = 0.20, // 20% default
    this.topUpBonusRate = 0.25, // 25% bonus default (20-30% range)
    this.isActive = true,
    required this.createdAt,
    required this.businessHubId,
  });

  static String generateCode(String businessHubCode, String areaName) {
    final areaCode = areaName.toUpperCase().substring(0, 5.clamp(0, areaName.length));
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'LS-$businessHubCode-$areaCode-${timestamp.toString().substring(8)}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'areaName': areaName,
      'businessHubCode': businessHubCode,
      'commissionRate': commissionRate,
      'topUpBonusRate': topUpBonusRate,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'businessHubId': businessHubId,
    };
  }

  factory LoadingStationCode.fromJson(Map<String, dynamic> json) {
    return LoadingStationCode(
      id: json['id'],
      code: json['code'],
      areaName: json['areaName'],
      businessHubCode: json['businessHubCode'],
      commissionRate: json['commissionRate']?.toDouble() ?? 0.20,
      topUpBonusRate: json['topUpBonusRate']?.toDouble() ?? 0.25,
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      businessHubId: json['businessHubId'],
    );
  }
}

/// Rider Code - Individual rider identification
class RiderCode {
  final String id;
  final String code; // RCODE format: R-{LSCODE}-{RIDER_NUMBER} e.g., R-LS-BH-CEBU-001-LAHUG-001-R001
  final String loadingStationCode; // Parent LSCODE
  final String riderId;
  final bool isActive;
  final DateTime createdAt;
  final String loadingStationId;

  RiderCode({
    required this.id,
    required this.code,
    required this.loadingStationCode,
    required this.riderId,
    this.isActive = true,
    required this.createdAt,
    required this.loadingStationId,
  });

  static String generateCode(String loadingStationCode) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final riderNumber = 'R${timestamp.toString().substring(9)}';
    return 'R-$loadingStationCode-$riderNumber';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'loadingStationCode': loadingStationCode,
      'riderId': riderId,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'loadingStationId': loadingStationId,
    };
  }

  factory RiderCode.fromJson(Map<String, dynamic> json) {
    return RiderCode(
      id: json['id'],
      code: json['code'],
      loadingStationCode: json['loadingStationCode'],
      riderId: json['riderId'],
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt']),
      loadingStationId: json['loadingStationId'],
    );
  }
}

/// Hierarchical validation and utility functions
class HierarchicalCodeValidator {
  /// Validate BHCODE format
  static bool isValidBusinessHubCode(String code) {
    final regex = RegExp(r'^BH-[A-Z]{2,6}-\d{3,6}$');
    return regex.hasMatch(code);
  }

  /// Validate LSCODE format and parent relationship
  static bool isValidLoadingStationCode(String code, String parentBHCode) {
    final regex = RegExp(r'^LS-BH-[A-Z]{2,6}-\d{3,6}-[A-Z]{2,8}-\d{3,6}$');
    return regex.hasMatch(code) && code.contains(parentBHCode);
  }

  /// Validate RCODE format and parent relationship
  static bool isValidRiderCode(String code, String parentLSCode) {
    final regex = RegExp(r'^R-LS-BH-[A-Z]{2,6}-\d{3,6}-[A-Z]{2,8}-\d{3,6}-R\d{3,6}$');
    return regex.hasMatch(code) && code.contains(parentLSCode);
  }

  /// Extract business hub code from loading station code
  static String? extractBusinessHubCode(String loadingStationCode) {
    if (!loadingStationCode.startsWith('LS-')) return null;
    final parts = loadingStationCode.split('-');
    if (parts.length >= 4) {
      return '${parts[1]}-${parts[2]}-${parts[3]}';
    }
    return null;
  }

  /// Extract loading station code from rider code
  static String? extractLoadingStationCode(String riderCode) {
    if (!riderCode.startsWith('R-')) return null;
    final withoutPrefix = riderCode.substring(2);
    final lastDashIndex = withoutPrefix.lastIndexOf('-R');
    if (lastDashIndex != -1) {
      return withoutPrefix.substring(0, lastDashIndex);
    }
    return null;
  }

  /// Get full hierarchy from rider code
  static Map<String, String?> getFullHierarchy(String riderCode) {
    final loadingStationCode = extractLoadingStationCode(riderCode);
    final businessHubCode = loadingStationCode != null 
        ? extractBusinessHubCode(loadingStationCode) 
        : null;
    
    return {
      'businessHubCode': businessHubCode,
      'loadingStationCode': loadingStationCode,
      'riderCode': riderCode,
    };
  }
}

/// Top-up bonus calculation
class TopUpBonus {
  /// Calculate Business Hub top-up bonus (50% default)
  static double calculateBusinessHubBonus(double amount, [double rate = 0.50]) {
    return amount * rate;
  }

  /// Calculate Loading Station top-up bonus (20-30% range)
  static double calculateLoadingStationBonus(double amount, [double rate = 0.25]) {
    return amount * rate;
  }

  /// Get total amount after bonus
  static double getTotalWithBonus(double originalAmount, double bonusRate) {
    return originalAmount + (originalAmount * bonusRate);
  }
}