
/// Territory boundary data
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
        polygonPoints: json['polygonPoints'] != null
            ? List<Map<String, dynamic>>.from(json['polygonPoints'])
            : null,
      );
}


/// Business Hub model for merchant app functionality
class BusinessHubModel {
  final String id;
  final String businessName;
  final String bhcode;
  final String municipality;
  final String province;
  final TerritoryBounds territoryBounds;
  final String? region;
  final String? barangay;
  final String? zone;
  final String? district;
  final String? managerName;
  final double commissionRate;
  final Map<String, dynamic>? coordinates;
  final String? hierarchicalAddress;

  const BusinessHubModel({
    required this.id,
    required this.businessName,
    required this.bhcode,
    required this.municipality,
    required this.province,
    required this.territoryBounds,
    this.region,
    this.barangay,
    this.zone,
    this.district,
    this.managerName,
    this.commissionRate = 50.0,
    this.coordinates,
    this.hierarchicalAddress,
  });

  factory BusinessHubModel.fromJson(Map<String, dynamic> json) {
    return BusinessHubModel(
      id: json['id'] as String,
      businessName: json['name'] as String? ?? json['business_name'] as String? ?? '',
      bhcode: json['bhcode'] as String,
      municipality: json['municipality'] as String,
      province: json['province'] as String,
      territoryBounds: TerritoryBounds.fromJson(json['territory_boundaries'] as Map<String, dynamic>),
      region: json['region'] as String?,
      barangay: json['barangay'] as String?,
      zone: json['zone'] as String?,
      district: json['district'] as String?,
      managerName: json['manager_name'] as String?,
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 50.0,
      coordinates: json['coordinates'] as Map<String, dynamic>?,
      hierarchicalAddress: json['hierarchical_address'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': businessName,
        'business_name': businessName,
        'bhcode': bhcode,
        'municipality': municipality,
        'province': province,
        'territory_boundaries': territoryBounds.toJson(),
        'region': region,
        'barangay': barangay,
        'zone': zone,
        'district': district,
        'manager_name': managerName,
        'commission_rate': commissionRate,
        'coordinates': coordinates,
        'hierarchical_address': hierarchicalAddress,
      };
}