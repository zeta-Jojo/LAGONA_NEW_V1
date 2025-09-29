class LocationData {
  final String display;
  final String? plusCode;
  final Map<String, double> coordinates; // {lat: double, lng: double}
  final double? accuracyMeters;
  final String source;
  final String validationStatus;
  final Map<String, String> administrative; // region, province, municipality, barangay, zone, district
  final Map<String, dynamic> territory; // radius_km, is_within_bounds, distance_from_center, boundaries, selected_at

  const LocationData({
    required this.display,
    this.plusCode,
    required this.coordinates,
    this.accuracyMeters,
    required this.source,
    required this.validationStatus,
    required this.administrative,
    required this.territory,
  });

  Map<String, dynamic> toJson() => {
        'display': display,
        'plus_code': plusCode,
        'coordinates': coordinates,
        'accuracy_meters': accuracyMeters,
        'source': source,
        'validation_status': validationStatus,
        'administrative': administrative,
        'territory': territory,
      };

  factory LocationData.fromJson(Map<String, dynamic> json) => LocationData(
        display: json['display'] as String,
        plusCode: json['plus_code'] as String?,
        coordinates: Map<String, double>.from(json['coordinates'] as Map),
        accuracyMeters: (json['accuracy_meters'] as num?)?.toDouble(),
        source: json['source'] as String,
        validationStatus: json['validation_status'] as String,
        administrative: Map<String, String>.from(json['administrative'] as Map),
        territory: json['territory'] as Map<String, dynamic>,
      );

  LocationData copyWith({
    String? display,
    String? plusCode,
    Map<String, double>? coordinates,
    double? accuracyMeters,
    String? source,
    String? validationStatus,
    Map<String, String>? administrative,
    Map<String, dynamic>? territory,
  }) {
    return LocationData(
      display: display ?? this.display,
      plusCode: plusCode ?? this.plusCode,
      coordinates: coordinates ?? this.coordinates,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      source: source ?? this.source,
      validationStatus: validationStatus ?? this.validationStatus,
      administrative: administrative ?? this.administrative,
      territory: territory ?? this.territory,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationData &&
          runtimeType == other.runtimeType &&
          display == other.display &&
          plusCode == other.plusCode &&
          coordinates == other.coordinates &&
          accuracyMeters == other.accuracyMeters &&
          source == other.source &&
          validationStatus == other.validationStatus &&
          administrative == other.administrative &&
          territory == other.territory;

  @override
  int get hashCode =>
      display.hashCode ^
      plusCode.hashCode ^
      coordinates.hashCode ^
      accuracyMeters.hashCode ^
      source.hashCode ^
      validationStatus.hashCode ^
      administrative.hashCode ^
      territory.hashCode;

  // Helper getters for easy access
  double get lat => coordinates['lat'] ?? 0.0;
  double get lng => coordinates['lng'] ?? 0.0;
  String get region => administrative['region'] ?? '';
  String get barangay => administrative['barangay'] ?? '';
  String get district => administrative['district'] ?? '';
  String get zone => administrative['zone'] ?? '';
  double get territoryRadiusKm => (territory['radius_km'] as num?)?.toDouble() ?? 0.0;
  bool get isWithinBounds => territory['is_within_bounds'] as bool? ?? false;
  double get distanceFromCenter => (territory['distance_from_center'] as num?)?.toDouble() ?? 0.0;
}

enum BusinessHubStatus {
  active,
  inactive,
  pending,
  suspended;

  String toJson() {
    switch (this) {
      case BusinessHubStatus.active:
        return 'active';
      case BusinessHubStatus.inactive:
        return 'inactive';
      case BusinessHubStatus.pending:
        return 'pending';
      case BusinessHubStatus.suspended:
        return 'suspended';
    }
  }

  static BusinessHubStatus fromJson(String value) {
    switch (value) {
      case 'active':
        return BusinessHubStatus.active;
      case 'inactive':
        return BusinessHubStatus.inactive;
      case 'pending':
        return BusinessHubStatus.pending;
      case 'suspended':
        return BusinessHubStatus.suspended;
      default:
        return BusinessHubStatus.pending;
    }
  }
}

class TerritoryBounds {
  final double centerLat;
  final double centerLng;
  final double radiusKm;
  final List<Map<String, dynamic>>? polygonPoints;

  const TerritoryBounds({
    required this.centerLat,
    required this.centerLng,
    required this.radiusKm,
    this.polygonPoints,
  });

  Map<String, dynamic> toJson() => {
        'centerLat': centerLat,
        'centerLng': centerLng,
        'radiusKm': radiusKm,
        'polygonPoints': polygonPoints,
      };

  factory TerritoryBounds.fromJson(Map<String, dynamic> json) =>
      TerritoryBounds(
        centerLat: (json['centerLat'] as num).toDouble(),
        centerLng: (json['centerLng'] as num).toDouble(),
        radiusKm: (json['radiusKm'] as num).toDouble(),
        polygonPoints: json['polygonPoints'] as List<Map<String, dynamic>>?,
      );

  TerritoryBounds copyWith({
    double? centerLat,
    double? centerLng,
    double? radiusKm,
    List<Map<String, dynamic>>? polygonPoints,
  }) {
    return TerritoryBounds(
      centerLat: centerLat ?? this.centerLat,
      centerLng: centerLng ?? this.centerLng,
      radiusKm: radiusKm ?? this.radiusKm,
      polygonPoints: polygonPoints ?? this.polygonPoints,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TerritoryBounds &&
          runtimeType == other.runtimeType &&
          centerLat == other.centerLat &&
          centerLng == other.centerLng &&
          radiusKm == other.radiusKm &&
          polygonPoints == other.polygonPoints;

  @override
  int get hashCode =>
      centerLat.hashCode ^
      centerLng.hashCode ^
      radiusKm.hashCode ^
      polygonPoints.hashCode;
}

class BusinessHubModel {
  final String id;
  final String userId;
  final String businessName;
  final String bhcode;
  final String municipality;
  final String province;
  final double commissionRate;
  final TerritoryBounds? territoryBounds;

  // Location Information (JSONB from database)
  final LocationData? location;

  // Manager Information
  final String? managerName;
  final String? territoryName;
  
  // Financial Information
  final double currentBalance;
  final double initialBalance;
  final double totalRevenue;
  
  // Database configuration fields  
  final bool usesSystemCommissionRate;
  final String? adminNotes;
  
  // Statistics (calculated fields, not stored in DB)
  final int activeLoadingStations;
  final int totalRiders;
  final int activeMerchants;
  final int totalOrders;
  
  // Metadata
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? createdBy;
  final String? lastModifiedBy;

  const BusinessHubModel({
    required this.id,
    required this.userId,
    required this.businessName,
    required this.bhcode,
    required this.municipality,
    required this.province,
    required this.commissionRate,
    this.territoryBounds,
    this.location,
    this.managerName,
    this.territoryName,
    this.currentBalance = 0.0,
    this.initialBalance = 0.0,
    this.totalRevenue = 0.0,
    this.usesSystemCommissionRate = true,
    this.adminNotes,
    this.activeLoadingStations = 0,
    this.totalRiders = 0,
    this.activeMerchants = 0,
    this.totalOrders = 0,
    required this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.lastModifiedBy,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'name': businessName,
        'bhcode': bhcode,
        'municipality': municipality,
        'province': province,
        'commission_rate': commissionRate,
        'territory_boundaries': territoryBounds?.toJson(),
        'location': location?.toJson(),
        'manager_name': managerName,
        'territory_name': territoryName,
        'current_balance': currentBalance,
        'initial_balance': initialBalance,
        'total_revenue': totalRevenue,
        'uses_system_commission_rate': usesSystemCommissionRate,
        'admin_notes': adminNotes,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'created_by': createdBy,
        'last_modified_by': lastModifiedBy,
      };

  factory BusinessHubModel.fromJson(Map<String, dynamic> json) =>
      BusinessHubModel(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        businessName: json['name'] as String,
        bhcode: json['bhcode'] as String,
        municipality: json['municipality'] as String,
        province: json['province'] as String,
        commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 50.0,
        territoryBounds: json['territory_boundaries'] != null
            ? TerritoryBounds.fromJson(json['territory_boundaries'] as Map<String, dynamic>)
            : null,
        location: json['location'] != null
            ? LocationData.fromJson(json['location'] as Map<String, dynamic>)
            : null,
        managerName: json['manager_name'] as String?,
        territoryName: json['territory_name'] as String?,
        currentBalance: (json['current_balance'] as num?)?.toDouble() ?? 0.0,
        initialBalance: (json['initial_balance'] as num?)?.toDouble() ?? 0.0,
        totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
        usesSystemCommissionRate: json['uses_system_commission_rate'] as bool? ?? true,
        adminNotes: json['admin_notes'] as String?,
        activeLoadingStations: json['activeLoadingStations'] as int? ?? 0,
        totalRiders: json['totalRiders'] as int? ?? 0,
        activeMerchants: json['activeMerchants'] as int? ?? 0,
        totalOrders: json['totalOrders'] as int? ?? 0,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: json['updated_at'] != null 
            ? DateTime.parse(json['updated_at'] as String)
            : null,
        createdBy: json['created_by'] as String?,
        lastModifiedBy: json['last_modified_by'] as String?,
      );

  BusinessHubModel copyWith({
    String? id,
    String? userId,
    String? businessName,
    String? bhcode,
    String? municipality,
    String? province,
    double? commissionRate,
    TerritoryBounds? territoryBounds,
    LocationData? location,
    String? managerName,
    String? territoryName,
    double? currentBalance,
    double? initialBalance,
    double? totalRevenue,
    bool? usesSystemCommissionRate,
    String? adminNotes,
    int? activeLoadingStations,
    int? totalRiders,
    int? activeMerchants,
    int? totalOrders,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? lastModifiedBy,
  }) {
    return BusinessHubModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      bhcode: bhcode ?? this.bhcode,
      municipality: municipality ?? this.municipality,
      province: province ?? this.province,
      commissionRate: commissionRate ?? this.commissionRate,
      territoryBounds: territoryBounds ?? this.territoryBounds,
      location: location ?? this.location,
      managerName: managerName ?? this.managerName,
      territoryName: territoryName ?? this.territoryName,
      currentBalance: currentBalance ?? this.currentBalance,
      initialBalance: initialBalance ?? this.initialBalance,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      usesSystemCommissionRate: usesSystemCommissionRate ?? this.usesSystemCommissionRate,
      adminNotes: adminNotes ?? this.adminNotes,
      activeLoadingStations: activeLoadingStations ?? this.activeLoadingStations,
      totalRiders: totalRiders ?? this.totalRiders,
      activeMerchants: activeMerchants ?? this.activeMerchants,
      totalOrders: totalOrders ?? this.totalOrders,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BusinessHubModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  // Extension methods as getters - DIRECT ACCESS, NO GENERATION ISSUES!
  bool get isActive => true; // Status is managed in users table now
  
  String get formattedBalance => '₱${currentBalance.toStringAsFixed(2)}';
  String get formattedTotalRevenue => '₱${totalRevenue.toStringAsFixed(2)}';
  String get formattedInitialBalance => '₱${initialBalance.toStringAsFixed(2)}';
  
  double get commissionPercentage => commissionRate;
  String get formattedCommissionRate => '${commissionPercentage.toStringAsFixed(1)}%';
  
  String get fullAddress => '$municipality, $province';
  
  // Calculate total managed entities
  int get totalManagedEntities => activeLoadingStations + totalRiders + activeMerchants;
  
  // Performance metrics
  double get averageOrdersPerMerchant => 
      activeMerchants > 0 ? totalOrders / activeMerchants : 0.0;
  
  double get averageOrdersPerRider => 
      totalRiders > 0 ? totalOrders / totalRiders : 0.0;
      
  // Territory information helpers
  bool get hasTerritory => territoryBounds != null;
  
  String get displayName => businessName;
  
  String get territoryInfo => territoryName ?? 'Territory: $municipality';

  @override
  String toString() {
    return 'BusinessHubModel(id: $id, businessName: $businessName, municipality: $municipality, currentBalance: $currentBalance)';
  }
}