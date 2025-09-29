import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Represents a specific business hub location with enhanced geocoding accuracy
class BusinessHubLocation {
  /// Formatted address from Google Maps Geocoding API
  final String formattedAddress;

  /// Google Plus Code for more accurate and dynamic location identification
  /// Format: "Q9F3+78R Digos, Davao Del Sur"
  final String? plusCode;

  /// Precise latitude and longitude coordinates
  final LatLng coordinates;

  /// Detailed address components from Google Places API
  final Map<String, dynamic>? addressComponents;

  /// Whether the location is within the Business Hub territory boundaries
  final bool isWithinTerritoryBounds;

  /// Distance from territory center in kilometers
  final double? distanceFromCenter;

  /// Timestamp when location was selected
  final DateTime selectionTimestamp;

  /// Accuracy of the coordinates in meters (from GPS or user selection)
  final double? accuracyMeters;

  /// Source of the location data
  final LocationSource source;

  /// Business Hub code this location belongs to
  final String bhcode;

  const BusinessHubLocation({
    required this.formattedAddress,
    required this.coordinates,
    required this.isWithinTerritoryBounds,
    required this.selectionTimestamp,
    required this.bhcode,
    this.plusCode,
    this.addressComponents,
    this.distanceFromCenter,
    this.accuracyMeters,
    this.source = LocationSource.userSelection,
  });

  /// Create BusinessHubLocation from JSON
  factory BusinessHubLocation.fromJson(Map<String, dynamic> json) {
    return BusinessHubLocation(
      formattedAddress: json['formatted_address'] as String,
      plusCode: json['plus_code'] as String?,
      coordinates: LatLng(
        (json['coordinates']['latitude'] as num).toDouble(),
        (json['coordinates']['longitude'] as num).toDouble(),
      ),
      isWithinTerritoryBounds: json['is_within_territory_bounds'] as bool? ?? false,
      selectionTimestamp: DateTime.parse(json['selection_timestamp'] as String),
      bhcode: json['bhcode'] as String,
      addressComponents: json['address_components'] as Map<String, dynamic>?,
      distanceFromCenter: (json['distance_from_center'] as num?)?.toDouble(),
      accuracyMeters: (json['accuracy_meters'] as num?)?.toDouble(),
      source: LocationSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => LocationSource.userSelection,
      ),
    );
  }

  /// Convert BusinessHubLocation to JSON
  Map<String, dynamic> toJson() {
    return {
      'formatted_address': formattedAddress,
      'plus_code': plusCode,
      'coordinates': {
        'latitude': coordinates.latitude,
        'longitude': coordinates.longitude,
      },
      'address_components': addressComponents,
      'is_within_territory_bounds': isWithinTerritoryBounds,
      'distance_from_center': distanceFromCenter,
      'selection_timestamp': selectionTimestamp.toIso8601String(),
      'accuracy_meters': accuracyMeters,
      'source': source.name,
      'bhcode': bhcode,
    };
  }

  /// Convert to Supabase database format
  Map<String, dynamic> toSupabaseFormat() {
    return {
      'formatted_address': formattedAddress,
      'plus_code': plusCode,
      'coordinates': {
        'lat': coordinates.latitude,
        'lng': coordinates.longitude,
      },
      'is_within_territory_bounds': isWithinTerritoryBounds,
      'distance_from_center': distanceFromCenter,
      'location_selected_at': selectionTimestamp.toIso8601String(),
      'location_accuracy_meters': accuracyMeters,
      'location_source': source.name,
      'location_validation_status': isWithinTerritoryBounds ? 'valid' : 'needs_review',
    };
  }

  /// Create a copy with updated fields
  BusinessHubLocation copyWith({
    String? formattedAddress,
    String? plusCode,
    LatLng? coordinates,
    Map<String, dynamic>? addressComponents,
    bool? isWithinTerritoryBounds,
    double? distanceFromCenter,
    DateTime? selectionTimestamp,
    double? accuracyMeters,
    LocationSource? source,
    String? bhcode,
  }) {
    return BusinessHubLocation(
      formattedAddress: formattedAddress ?? this.formattedAddress,
      plusCode: plusCode ?? this.plusCode,
      coordinates: coordinates ?? this.coordinates,
      addressComponents: addressComponents ?? this.addressComponents,
      isWithinTerritoryBounds: isWithinTerritoryBounds ?? this.isWithinTerritoryBounds,
      distanceFromCenter: distanceFromCenter ?? this.distanceFromCenter,
      selectionTimestamp: selectionTimestamp ?? this.selectionTimestamp,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      source: source ?? this.source,
      bhcode: bhcode ?? this.bhcode,
    );
  }

  /// Get address summary (first line of formatted address)
  String get addressSummary {
    // Prefer Plus Code format if available, otherwise use formatted address
    if (plusCode != null && plusCode!.isNotEmpty) {
      return plusCode!;
    }
    final parts = formattedAddress.split(',');
    return parts.isNotEmpty ? parts.first.trim() : formattedAddress;
  }

  /// Get Plus Code short form (without area name)
  String? get plusCodeShort {
    if (plusCode == null) return null;
    // Extract just the code part (e.g., "Q9F3+78R" from "Q9F3+78R Digos, Davao Del Sur")
    final parts = plusCode!.split(' ');
    return parts.isNotEmpty ? parts.first : plusCode;
  }

  /// Check if location has high accuracy
  bool get hasHighAccuracy => accuracyMeters != null && accuracyMeters! <= 10.0;

  /// Get validation status as text
  String get validationStatus {
    if (!isWithinTerritoryBounds) return 'Outside Territory';
    if (hasHighAccuracy) return 'High Accuracy';
    return 'Valid';
  }

  /// Get distance text for UI display
  String get distanceText {
    if (distanceFromCenter == null) return 'Distance unknown';
    if (distanceFromCenter! < 1.0) {
      return '${(distanceFromCenter! * 1000).toInt()}m from center';
    }
    return '${distanceFromCenter!.toStringAsFixed(1)}km from center';
  }

  /// Get location description for business hub context
  String get locationDescription {
    final municipality = _extractMunicipality();
    final province = _extractProvince();

    String description = municipality ?? 'Unknown Municipality';
    if (province != null && province != municipality) {
      description += ', $province';
    }

    if (plusCode != null) {
      description += ' (${plusCodeShort ?? plusCode})';
    }

    return description;
  }

  /// Extract municipality from address components
  String? _extractMunicipality() {
    if (addressComponents == null) return null;
    return addressComponents!['locality'] ??
           addressComponents!['administrative_area_level_2'];
  }

  /// Extract province from address components
  String? _extractProvince() {
    if (addressComponents == null) return null;
    return addressComponents!['administrative_area_level_2'] ??
           addressComponents!['administrative_area_level_1'];
  }

  @override
  String toString() {
    return 'BusinessHubLocation(formattedAddress: $formattedAddress, coordinates: $coordinates, isWithinBounds: $isWithinTerritoryBounds)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BusinessHubLocation &&
          runtimeType == other.runtimeType &&
          formattedAddress == other.formattedAddress &&
          coordinates == other.coordinates &&
          bhcode == other.bhcode;

  @override
  int get hashCode =>
      formattedAddress.hashCode ^ coordinates.hashCode ^ bhcode.hashCode;
}

/// Source of location data
enum LocationSource {
  userSelection,
  geocoded,
  gps,
  imported,
}

/// Extension for LocationSource enum
extension LocationSourceExtension on LocationSource {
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