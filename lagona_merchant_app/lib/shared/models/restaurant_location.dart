import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Represents a specific restaurant location within a business hub territory
class RestaurantLocation {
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

  /// Distance from Business Hub center in kilometers
  final double? distanceFromHubCenter;

  /// Timestamp when location was selected
  final DateTime selectionTimestamp;

  /// Accuracy of the coordinates in meters (from GPS or user selection)
  final double? accuracyMeters;

  /// Source of the location data
  final LocationSource source;

  /// Business Hub code this location belongs to
  final String bhcode;

  const RestaurantLocation({
    required this.formattedAddress,
    required this.coordinates,
    required this.isWithinTerritoryBounds,
    required this.selectionTimestamp,
    required this.bhcode,
    this.plusCode,
    this.addressComponents,
    this.distanceFromHubCenter,
    this.accuracyMeters,
    this.source = LocationSource.userSelection,
  });

  /// Create RestaurantLocation from JSON
  factory RestaurantLocation.fromJson(Map<String, dynamic> json) {
    return RestaurantLocation(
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
      distanceFromHubCenter: (json['distance_from_hub_center'] as num?)?.toDouble(),
      accuracyMeters: (json['accuracy_meters'] as num?)?.toDouble(),
      source: LocationSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => LocationSource.userSelection,
      ),
    );
  }

  /// Convert RestaurantLocation to JSON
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
      'distance_from_hub_center': distanceFromHubCenter,
      'selection_timestamp': selectionTimestamp.toIso8601String(),
      'accuracy_meters': accuracyMeters,
      'source': source.name,
      'bhcode': bhcode,
    };
  }

  /// Create a copy with updated fields
  RestaurantLocation copyWith({
    String? formattedAddress,
    String? plusCode,
    LatLng? coordinates,
    Map<String, dynamic>? addressComponents,
    bool? isWithinTerritoryBounds,
    double? distanceFromHubCenter,
    DateTime? selectionTimestamp,
    double? accuracyMeters,
    LocationSource? source,
    String? bhcode,
  }) {
    return RestaurantLocation(
      formattedAddress: formattedAddress ?? this.formattedAddress,
      plusCode: plusCode ?? this.plusCode,
      coordinates: coordinates ?? this.coordinates,
      addressComponents: addressComponents ?? this.addressComponents,
      isWithinTerritoryBounds: isWithinTerritoryBounds ?? this.isWithinTerritoryBounds,
      distanceFromHubCenter: distanceFromHubCenter ?? this.distanceFromHubCenter,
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
    if (distanceFromHubCenter == null) return 'Distance unknown';
    if (distanceFromHubCenter! < 1.0) {
      return '${(distanceFromHubCenter! * 1000).toInt()}m from hub center';
    }
    return '${distanceFromHubCenter!.toStringAsFixed(1)}km from hub center';
  }

  // Coordinate display helpers

  /// Get latitude as formatted string (6 decimal places)
  String get latitudeFormatted => coordinates.latitude.toStringAsFixed(6);

  /// Get longitude as formatted string (6 decimal places)
  String get longitudeFormatted => coordinates.longitude.toStringAsFixed(6);

  /// Get coordinates as formatted string for display
  String get coordinatesFormatted => '$latitudeFormatted, $longitudeFormatted';

  /// Get coordinates with labels for detailed display
  String get coordinatesWithLabels => 'Lat: $latitudeFormatted, Lng: $longitudeFormatted';

  /// Get accuracy text for UI display
  String get accuracyText {
    if (accuracyMeters == null) return 'Accuracy unknown';
    final accuracy = accuracyMeters!;
    if (accuracy <= 10.0) {
      return 'High accuracy (±${accuracy.toInt()}m)';
    } else if (accuracy <= 50.0) {
      return 'Medium accuracy (±${accuracy.toInt()}m)';
    } else {
      return 'Low accuracy (±${accuracy.toInt()}m)';
    }
  }

  /// Get comprehensive location summary for display
  String get locationSummary {
    final summary = StringBuffer();

    if (plusCode != null && plusCode!.isNotEmpty) {
      summary.write('Plus Code: $plusCode\n');
    }

    summary.write('Coordinates: $coordinatesFormatted\n');
    summary.write(distanceText);

    if (accuracyMeters != null) {
      summary.write('\n$accuracyText');
    }

    return summary.toString();
  }

  @override
  String toString() {
    return 'RestaurantLocation(formattedAddress: $formattedAddress, coordinates: $coordinates, isWithinBounds: $isWithinTerritoryBounds)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RestaurantLocation &&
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