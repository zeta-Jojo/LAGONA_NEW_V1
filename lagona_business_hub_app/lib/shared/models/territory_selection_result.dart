import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'territory_selection_data.dart';
import 'location_data.dart';

/// Combined result from territory selection using unified location data
class TerritorySelectionResult {
  final TerritorySelectionData territory;
  final LocationData locationData;

  const TerritorySelectionResult({
    required this.territory,
    required this.locationData,
  });

  /// Legacy constructor for backward compatibility - converts to LocationData
  factory TerritorySelectionResult.fromLegacy({
    required TerritorySelectionData territory,
    String? plusCode,
    String? formattedAddress,
    double? accuracyMeters,
  }) {
    final locationData = LocationData.forBusinessHub(
      municipality: territory.municipality,
      province: territory.province,
      coordinates: territory.coordinates,
      radiusKm: territory.bounds.radiusKm,
      region: territory.region,
      barangay: territory.barangay,
      zone: territory.zone,
      district: territory.district,
      plusCode: plusCode,
      formattedAddress: formattedAddress,
      accuracyMeters: accuracyMeters,
      territoryBounds: territory.bounds.toJson(),
    );

    return TerritorySelectionResult(
      territory: territory,
      locationData: locationData,
    );
  }

  /// Get Plus Code from location data
  String? get plusCode => locationData.plusCode;

  /// Get formatted address from location data
  String? get formattedAddress => locationData.display;

  /// Get location accuracy from location data
  double? get accuracyMeters => locationData.accuracyMeters;

  /// Check if enhanced location data is available
  bool get hasEnhancedLocationData => true; // Always true now since we use unified LocationData

  /// Get territory radius for business logic
  double get radiusKm => locationData.territory?.radiusKm ?? territory.bounds.radiusKm;

  /// Get coordinates
  LatLng get coordinates => locationData.coordinates;

  /// Get administrative data
  AdministrativeData? get administrative => locationData.administrative;

  @override
  String toString() {
    return 'TerritorySelectionResult(territory: ${territory.municipality}, locationData: ${locationData.display})';
  }
}