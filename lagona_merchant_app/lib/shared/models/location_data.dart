import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Unified location data model that consolidates all location-related information
/// This model matches the database JSONB structure and replaces multiple location models
class LocationData {
  /// Unified display address in format: "Q963+87, Digos, Davao del Sur, Philippines"
  final String display;

  /// Google Plus Code (short form) e.g., "Q963+87"
  final String? plusCode;

  /// Precise latitude and longitude coordinates
  final LatLng coordinates;

  /// GPS accuracy in meters
  final double? accuracyMeters;

  /// Source of location data
  final LocationSource source;

  /// Validation status of the location
  final LocationValidationStatus validationStatus;

  /// Administrative divisions (region, province, municipality, etc.)
  final AdministrativeData? administrative;

  /// Territory information (radius, boundaries, etc.)
  final TerritoryData? territory;

  const LocationData({
    required this.display,
    required this.coordinates,
    this.plusCode,
    this.accuracyMeters,
    this.source = LocationSource.geocoded,
    this.validationStatus = LocationValidationStatus.pending,
    this.administrative,
    this.territory,
  });

  /// Create LocationData from JSONB database format
  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      display: json['display'] as String,
      plusCode: json['plus_code'] as String?,
      coordinates: LatLng(
        (json['coordinates']['lat'] as num).toDouble(),
        (json['coordinates']['lng'] as num).toDouble(),
      ),
      accuracyMeters: (json['accuracy_meters'] as num?)?.toDouble(),
      source: LocationSource.fromString(json['source'] as String? ?? 'geocoded'),
      validationStatus: LocationValidationStatus.fromString(
        json['validation_status'] as String? ?? 'pending',
      ),
      administrative: json['administrative'] != null
          ? AdministrativeData.fromJson(json['administrative'] as Map<String, dynamic>)
          : null,
      territory: json['territory'] != null
          ? TerritoryData.fromJson(json['territory'] as Map<String, dynamic>)
          : null,
    );
  }

  /// Convert to JSONB database format
  Map<String, dynamic> toJson() {
    return {
      'display': display,
      'plus_code': plusCode,
      'coordinates': {
        'lat': coordinates.latitude,
        'lng': coordinates.longitude,
      },
      'accuracy_meters': accuracyMeters,
      'source': source.value,
      'validation_status': validationStatus.value,
      'administrative': administrative?.toJson(),
      'territory': territory?.toJson(),
    };
  }

  /// Create LocationData for business hub registration
  factory LocationData.forBusinessHub({
    required String municipality,
    required String province,
    required LatLng coordinates,
    required double radiusKm,
    String? region,
    String? barangay,
    String? zone,
    String? district,
    String? plusCode,
    String? formattedAddress,
    double? accuracyMeters,
    LocationSource source = LocationSource.geocoded,
    Map<String, dynamic>? territoryBounds,
  }) {
    // Generate display address in unified format
    String display;
    if (plusCode != null && plusCode.isNotEmpty) {
      display = '$plusCode, $municipality, $province, Philippines';
    } else if (formattedAddress != null && formattedAddress.isNotEmpty) {
      display = formattedAddress;
    } else {
      display = '$municipality, $province, Philippines';
    }

    return LocationData(
      display: display,
      plusCode: plusCode,
      coordinates: coordinates,
      accuracyMeters: accuracyMeters,
      source: source,
      validationStatus: LocationValidationStatus.valid,
      administrative: AdministrativeData(
        region: region,
        province: province,
        municipality: municipality,
        barangay: barangay,
        zone: zone,
        district: district,
      ),
      territory: TerritoryData(
        radiusKm: radiusKm,
        isWithinBounds: true,
        distanceFromCenter: 0.0,
        boundaries: territoryBounds,
        selectedAt: DateTime.now(),
      ),
    );
  }

  /// Create LocationData from RestaurantLocation for unified handling
  factory LocationData.fromRestaurantLocation({
    required String display,
    required double lat,
    required double lng,
    String? plusCode,
    double? accuracyMeters,
    String source = 'user_selection',
    String validationStatus = 'valid',
    Map<String, dynamic>? administrative,
    double? radiusKm,
    bool? isWithinBounds,
    double? distanceFromCenter,
  }) {
    // Validate coordinates to prevent (0,0) default values
    if (lat == 0.0 && lng == 0.0) {
      debugPrint('❌ [LOCATION_DATA] Invalid coordinates (0,0) detected. This will cause data corruption!');
      throw ArgumentError(
        'Invalid coordinates (0,0) provided to LocationData.fromRestaurantLocation(). '
        'Merchant registration requires valid GPS coordinates.'
      );
    }

    // Validate coordinates are within reasonable bounds for Philippines
    if (lat < 4.0 || lat > 21.0 || lng < 115.0 || lng > 128.0) {
      debugPrint('❌ [LOCATION_DATA] Coordinates outside Philippines bounds: lat=$lat, lng=$lng');
      throw ArgumentError(
        'Coordinates ($lat, $lng) are outside Philippines bounds. '
        'Valid range: lat 4.0-21.0, lng 115.0-128.0'
      );
    }

    debugPrint('✅ [LOCATION_DATA] Creating LocationData with valid coordinates: lat=$lat, lng=$lng, plusCode=$plusCode');

    // Validate and preserve plus code
    String? validatedPlusCode = plusCode;
    if (plusCode != null && plusCode.isNotEmpty) {
      // Validate plus code format (should contain '+' symbol)
      if (!plusCode.contains('+')) {
        debugPrint('⚠️ [LOCATION_DATA] Invalid plus code format: $plusCode');
        validatedPlusCode = null;
      } else {
        debugPrint('✅ [LOCATION_DATA] Valid plus code preserved: $plusCode');
      }
    } else {
      debugPrint('⚠️ [LOCATION_DATA] No plus code provided - location validation may be limited');
    }

    // Enhanced display formatting to match business hub format
    String enhancedDisplay = display;
    if (validatedPlusCode != null && validatedPlusCode.isNotEmpty && administrative != null) {
      final municipality = administrative['municipality'] as String?;
      final province = administrative['province'] as String?;

      if (municipality != null && province != null) {
        // Format like business hub: "Q963+98 City of Digos, Philippines, Digos, Davao del Sur, Philippines"
        enhancedDisplay = '$validatedPlusCode, $municipality, $province, Philippines';
        debugPrint('✅ [LOCATION_DATA] Enhanced display format: $enhancedDisplay');
      } else if (validatedPlusCode.isNotEmpty) {
        // Fallback: Use Plus Code with existing display
        enhancedDisplay = '$validatedPlusCode, $display';
        debugPrint('✅ [LOCATION_DATA] Fallback display format: $enhancedDisplay');
      }
    }

    return LocationData(
      display: enhancedDisplay,
      plusCode: validatedPlusCode,
      coordinates: LatLng(lat, lng),
      accuracyMeters: accuracyMeters,
      source: LocationSource.fromString(source),
      validationStatus: LocationValidationStatus.fromString(validationStatus),
      administrative: administrative != null
          ? AdministrativeData.fromJson(administrative)
          : null,
      territory: radiusKm != null
          ? TerritoryData(
              radiusKm: radiusKm,
              isWithinBounds: isWithinBounds ?? true,
              distanceFromCenter: distanceFromCenter ?? 0.0,
              selectedAt: DateTime.now(),
            )
          : null,
    );
  }

  /// Get Plus Code short form (without area name)
  String? get plusCodeShort {
    if (plusCode == null) return null;
    return plusCode!.split(' ').first;
  }

  /// Check if location has high accuracy (≤ 10 meters)
  bool get hasHighAccuracy => accuracyMeters != null && accuracyMeters! <= 10.0;

  /// Get validation status as user-friendly text
  String get validationStatusText {
    switch (validationStatus) {
      case LocationValidationStatus.valid:
        return hasHighAccuracy ? 'High Accuracy' : 'Valid';
      case LocationValidationStatus.invalid:
        return 'Invalid Location';
      case LocationValidationStatus.needsReview:
        return 'Needs Review';
      case LocationValidationStatus.pending:
        return 'Validating...';
    }
  }

  /// Get distance text for UI display
  String get distanceText {
    final distance = territory?.distanceFromCenter;
    if (distance == null) return 'Distance unknown';
    if (distance < 1.0) {
      return '${(distance * 1000).toInt()}m from center';
    }
    return '${distance.toStringAsFixed(1)}km from center';
  }

  /// Get municipality name
  String? get municipality => administrative?.municipality;

  /// Get province name
  String? get province => administrative?.province;

  /// Get territory radius
  double? get radiusKm => territory?.radiusKm;

  /// Check if location is within territory bounds
  bool get isWithinTerritoryBounds => territory?.isWithinBounds ?? true;

  /// Create a copy with updated fields
  LocationData copyWith({
    String? display,
    String? plusCode,
    LatLng? coordinates,
    double? accuracyMeters,
    LocationSource? source,
    LocationValidationStatus? validationStatus,
    AdministrativeData? administrative,
    TerritoryData? territory,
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
  String toString() {
    return 'LocationData(display: $display, coordinates: $coordinates, plusCode: $plusCode)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocationData &&
          runtimeType == other.runtimeType &&
          display == other.display &&
          coordinates == other.coordinates &&
          plusCode == other.plusCode;

  @override
  int get hashCode => display.hashCode ^ coordinates.hashCode ^ plusCode.hashCode;
}

/// Administrative divisions data
class AdministrativeData {
  final String? region;
  final String? province;
  final String? municipality;
  final String? barangay;
  final String? zone;
  final String? district;

  const AdministrativeData({
    this.region,
    this.province,
    this.municipality,
    this.barangay,
    this.zone,
    this.district,
  });

  factory AdministrativeData.fromJson(Map<String, dynamic> json) {
    return AdministrativeData(
      region: json['region'] as String?,
      province: json['province'] as String?,
      municipality: json['municipality'] as String?,
      barangay: json['barangay'] as String?,
      zone: json['zone'] as String?,
      district: json['district'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'region': region,
      'province': province,
      'municipality': municipality,
      'barangay': barangay,
      'zone': zone,
      'district': district,
    };
  }

  /// Get hierarchical address string
  String get hierarchicalAddress {
    final parts = <String>[];
    if (municipality != null) parts.add(municipality!);
    if (province != null && province != municipality) parts.add(province!);
    if (region != null) parts.add(region!);
    return parts.join(', ');
  }
}

/// Territory-specific data
class TerritoryData {
  final double radiusKm;
  final bool isWithinBounds;
  final double distanceFromCenter;
  final Map<String, dynamic>? boundaries;
  final DateTime? selectedAt;

  const TerritoryData({
    required this.radiusKm,
    this.isWithinBounds = true,
    this.distanceFromCenter = 0.0,
    this.boundaries,
    this.selectedAt,
  });

  factory TerritoryData.fromJson(Map<String, dynamic> json) {
    return TerritoryData(
      radiusKm: (json['radius_km'] as num).toDouble(),
      isWithinBounds: json['is_within_bounds'] as bool? ?? true,
      distanceFromCenter: (json['distance_from_center'] as num?)?.toDouble() ?? 0.0,
      boundaries: json['boundaries'] as Map<String, dynamic>?,
      selectedAt: json['selected_at'] != null
          ? DateTime.parse(json['selected_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'radius_km': radiusKm,
      'is_within_bounds': isWithinBounds,
      'distance_from_center': distanceFromCenter,
      'boundaries': boundaries,
      'selected_at': selectedAt?.toIso8601String(),
    };
  }

  /// Create TerritoryData from database territory_boundaries JSONB
  factory TerritoryData.fromTerritoryBounds(Map<String, dynamic> territoryBounds) {
    return TerritoryData(
      radiusKm: (territoryBounds['radiusKm'] as num?)?.toDouble() ?? 5.0,
      isWithinBounds: true,
      distanceFromCenter: 0.0,
      boundaries: territoryBounds,
    );
  }
}

/// Source of location data
enum LocationSource {
  userSelection('user_selection'),
  geocoded('geocoded'),
  gps('gps'),
  imported('imported');

  const LocationSource(this.value);
  final String value;

  static LocationSource fromString(String value) {
    return LocationSource.values.firstWhere(
      (source) => source.value == value,
      orElse: () => LocationSource.geocoded,
    );
  }

  String get displayName {
    switch (this) {
      case LocationSource.userSelection:
        return 'User Selected';
      case LocationSource.geocoded:
        return 'Geocoded';
      case LocationSource.gps:
        return 'GPS';
      case LocationSource.imported:
        return 'Imported';
    }
  }
}

/// Location validation status
enum LocationValidationStatus {
  pending('pending'),
  valid('valid'),
  invalid('invalid'),
  needsReview('needs_review');

  const LocationValidationStatus(this.value);
  final String value;

  static LocationValidationStatus fromString(String value) {
    return LocationValidationStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => LocationValidationStatus.pending,
    );
  }

  String get displayName {
    switch (this) {
      case LocationValidationStatus.pending:
        return 'Pending';
      case LocationValidationStatus.valid:
        return 'Valid';
      case LocationValidationStatus.invalid:
        return 'Invalid';
      case LocationValidationStatus.needsReview:
        return 'Needs Review';
    }
  }
}

/// Territory radius option from database
class TerritoryRadiusOption {
  final String id;
  final double radiusKm;
  final String displayName;
  final String? description;
  final bool isDefault;
  final bool isActive;
  final int sortOrder;

  const TerritoryRadiusOption({
    required this.id,
    required this.radiusKm,
    required this.displayName,
    this.description,
    required this.isDefault,
    required this.isActive,
    required this.sortOrder,
  });

  factory TerritoryRadiusOption.fromJson(Map<String, dynamic> json) {
    return TerritoryRadiusOption(
      id: json['id'] as String,
      radiusKm: (json['radius_km'] as num).toDouble(),
      displayName: json['display_name'] as String,
      description: json['description'] as String?,
      isDefault: json['is_default'] as bool,
      isActive: json['is_active'] as bool,
      sortOrder: json['sort_order'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'radius_km': radiusKm,
      'display_name': displayName,
      'description': description,
      'is_default': isDefault,
      'is_active': isActive,
      'sort_order': sortOrder,
    };
  }

  @override
  String toString() => 'TerritoryRadiusOption($displayName, ${radiusKm}km)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TerritoryRadiusOption &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}