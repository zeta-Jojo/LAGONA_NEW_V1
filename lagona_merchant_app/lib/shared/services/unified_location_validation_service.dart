import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/location_data.dart';
import '../models/territory_selection_data.dart';
import '../models/restaurant_location.dart' as restaurant_models;

/// Unified location validation service for all LAGONA apps
/// Provides consistent location validation logic across Business Hub and Merchant apps
class UnifiedLocationValidationService {
  final String googleApiKey;

  UnifiedLocationValidationService({required this.googleApiKey});

  /// Validate a location against territory boundaries and create unified LocationData
  Future<LocationData?> validateLocationWithinTerritory({
    required LatLng coordinates,
    required TerritorySelectionData territory,
    String source = 'user_selection',
    double? accuracyMeters,
  }) async {
    try {
      // Calculate distance from territory center
      final distanceFromCenter = _calculateDistance(coordinates, territory.center);
      final isWithinBounds = distanceFromCenter <= territory.bounds.radiusKm;

      // Perform reverse geocoding to get address
      final addressData = await _reverseGeocode(coordinates);

      // Create unified location data with proper data structures
      final locationData = LocationData(
        display: addressData['formatted_address'] ?? 'Unknown location',
        plusCode: addressData['plus_code'],
        coordinates: coordinates,
        accuracyMeters: accuracyMeters ?? 10.0,
        source: LocationSource.fromString(source),
        validationStatus: isWithinBounds ? LocationValidationStatus.valid : LocationValidationStatus.needsReview,
        administrative: AdministrativeData(
          region: territory.region,
          province: territory.province,
          municipality: territory.municipality,
          barangay: territory.barangay,
          zone: territory.zone,
          district: territory.district,
        ),
        territory: TerritoryData(
          radiusKm: territory.bounds.radiusKm,
          isWithinBounds: isWithinBounds,
          distanceFromCenter: distanceFromCenter,
          boundaries: territory.bounds.polygonPoints != null
              ? {'polygonPoints': territory.bounds.polygonPoints}
              : null,
          selectedAt: DateTime.now(),
        ),
      );

      return locationData;
    } catch (e) {
      debugPrint('Location validation error: $e');
      return null;
    }
  }

  /// Convert LocationData to RestaurantLocation for backward compatibility
  restaurant_models.RestaurantLocation? locationDataToRestaurantLocation(
    LocationData locationData,
    String bhcode,
  ) {
    try {
      return restaurant_models.RestaurantLocation(
        formattedAddress: locationData.display,
        plusCode: locationData.plusCode,
        coordinates: locationData.coordinates,
        isWithinTerritoryBounds: locationData.isWithinTerritoryBounds,
        distanceFromHubCenter: locationData.territory?.distanceFromCenter,
        selectionTimestamp: DateTime.now(), // Use current time as selection time
        accuracyMeters: locationData.accuracyMeters,
        source: restaurant_models.LocationSource.values.firstWhere(
          (e) => e.name == locationData.source.value,
          orElse: () => restaurant_models.LocationSource.userSelection,
        ),
        bhcode: bhcode,
        addressComponents: locationData.administrative?.toJson(),
      );
    } catch (e) {
      debugPrint('Conversion error: $e');
      return null;
    }
  }

  /// Convert RestaurantLocation to LocationData for unified storage
  LocationData restaurantLocationToLocationData(
    restaurant_models.RestaurantLocation restaurant,
    TerritorySelectionData territory,
  ) {
    return LocationData.fromRestaurantLocation(
      display: restaurant.formattedAddress,
      plusCode: restaurant.plusCode,
      lat: restaurant.coordinates.latitude,
      lng: restaurant.coordinates.longitude,
      accuracyMeters: restaurant.accuracyMeters,
      source: restaurant.source.name,
      validationStatus: restaurant.isWithinTerritoryBounds ? 'valid' : 'needs_review',
      administrative: {
        'region': territory.region,
        'province': territory.province,
        'municipality': territory.municipality,
        'barangay': territory.barangay,
        'zone': territory.zone,
        'district': territory.district,
      },
      radiusKm: territory.bounds.radiusKm,
      isWithinBounds: restaurant.isWithinTerritoryBounds,
      distanceFromCenter: restaurant.distanceFromHubCenter ?? 0.0,
    );
  }

  /// Validate multiple locations in batch
  Future<List<LocationData>> validateMultipleLocations({
    required List<LatLng> coordinates,
    required TerritorySelectionData territory,
    String source = 'batch_validation',
  }) async {
    final validatedLocations = <LocationData>[];

    for (final coord in coordinates) {
      final validated = await validateLocationWithinTerritory(
        coordinates: coord,
        territory: territory,
        source: source,
      );

      if (validated != null) {
        validatedLocations.add(validated);
      }
    }

    return validatedLocations;
  }

  /// Check if a location is within territory polygon (if available)
  bool isWithinPolygon(LatLng point, List<LatLng> polygon) {
    if (polygon.length < 3) return false;

    bool inside = false;
    int j = polygon.length - 1;

    for (int i = 0; i < polygon.length; i++) {
      final xi = polygon[i].latitude;
      final yi = polygon[i].longitude;
      final xj = polygon[j].latitude;
      final yj = polygon[j].longitude;

      if (((yi > point.longitude) != (yj > point.longitude)) &&
          (point.latitude < (xj - xi) * (point.longitude - yi) / (yj - yi) + xi)) {
        inside = !inside;
      }
      j = i;
    }

    return inside;
  }

  /// Calculate distance between two points using Haversine formula
  double _calculateDistance(LatLng start, LatLng end) {
    const double earthRadius = 6371.0; // Earth's radius in kilometers

    final double lat1Rad = start.latitude * (3.14159265359 / 180.0);
    final double lat2Rad = end.latitude * (3.14159265359 / 180.0);
    final double deltaLatRad = (end.latitude - start.latitude) * (3.14159265359 / 180.0);
    final double deltaLngRad = (end.longitude - start.longitude) * (3.14159265359 / 180.0);

    final double a = sin(deltaLatRad / 2) * sin(deltaLatRad / 2) +
        cos(lat1Rad) * cos(lat2Rad) * sin(deltaLngRad / 2) * sin(deltaLngRad / 2);

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  /// Perform reverse geocoding to get address information
  Future<Map<String, dynamic>> _reverseGeocode(LatLng coordinates) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=${coordinates.latitude},${coordinates.longitude}&key=$googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];

          // Extract Plus Code from result
          String? plusCode;
          final plusCodeData = result['plus_code'];
          if (plusCodeData != null) {
            plusCode = plusCodeData['compound_code'] ?? plusCodeData['global_code'];
          }

          // Extract address components
          final components = <String, dynamic>{};
          if (result['address_components'] != null) {
            for (final component in result['address_components']) {
              final types = List<String>.from(component['types']);
              for (final type in types) {
                components[type] = component['long_name'];
              }
            }
          }

          return {
            'formatted_address': result['formatted_address'] ?? 'Unknown location',
            'plus_code': plusCode,
            'administrative_area_level_1': components['administrative_area_level_1'] ?? '',
            'administrative_area_level_2': components['administrative_area_level_2'] ?? '',
            'locality': components['locality'] ?? '',
            'sublocality': components['sublocality'] ?? '',
          };
        }
      }

      debugPrint('Failed to get geocoding data: ${response.body}');
      return {
        'formatted_address': 'Location at ${coordinates.latitude.toStringAsFixed(6)}, ${coordinates.longitude.toStringAsFixed(6)}',
        'plus_code': null,
        'administrative_area_level_1': '',
        'administrative_area_level_2': '',
        'locality': '',
        'sublocality': '',
      };
    } catch (e) {
      debugPrint('Reverse geocoding error: $e');
      return {
        'formatted_address': 'Location at ${coordinates.latitude.toStringAsFixed(6)}, ${coordinates.longitude.toStringAsFixed(6)}',
        'plus_code': null,
        'administrative_area_level_1': '',
        'administrative_area_level_2': '',
        'locality': '',
        'sublocality': '',
      };
    }
  }

  /// Helper methods for mathematical calculations
  double sin(double x) => math.sin(x);
  double cos(double x) => math.cos(x);
  double sqrt(double x) => math.sqrt(x);
  double atan2(double y, double x) => math.atan2(y, x);
}

/// Extension methods for easy validation
extension LocationDataValidation on LocationData {
  /// Check if location is within territory bounds
  bool get isValidLocation => isWithinTerritoryBounds && validationStatus == LocationValidationStatus.valid;

  /// Check if location has high GPS accuracy
  bool get hasHighAccuracy => accuracyMeters != null && accuracyMeters! <= 10.0;

  /// Get validation summary for UI display
  String get validationSummary {
    if (!isWithinTerritoryBounds) return 'Outside territory bounds';
    if (validationStatus == LocationValidationStatus.needsReview) return 'Needs manual review';
    if (validationStatus == LocationValidationStatus.invalid) return 'Invalid location';
    if (hasHighAccuracy) return 'High accuracy location';
    return 'Valid location';
  }

  /// Get color indicator for UI
  Color get validationColor {
    if (!isWithinTerritoryBounds || validationStatus == LocationValidationStatus.invalid) return Colors.red;
    if (validationStatus == LocationValidationStatus.needsReview) return Colors.orange;
    return Colors.green;
  }
}

/// Helper class for location validation results
class LocationValidationResult {
  final LocationData? locationData;
  final bool isValid;
  final String? errorMessage;
  final List<String> warnings;

  const LocationValidationResult({
    this.locationData,
    required this.isValid,
    this.errorMessage,
    this.warnings = const [],
  });

  factory LocationValidationResult.success(LocationData locationData) {
    return LocationValidationResult(
      locationData: locationData,
      isValid: true,
    );
  }

  factory LocationValidationResult.error(String message) {
    return LocationValidationResult(
      isValid: false,
      errorMessage: message,
    );
  }

  factory LocationValidationResult.warning(LocationData locationData, List<String> warnings) {
    return LocationValidationResult(
      locationData: locationData,
      isValid: true,
      warnings: warnings,
    );
  }
}