import 'dart:convert';
import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/business_hub_location.dart';
import '../models/territory_selection_data.dart';
import '../../models/business/business_hub_model.dart';

/// Service for validating and geocoding business hub locations
class LocationValidationService {
  final String _googleApiKey;
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api';

  LocationValidationService({required String googleApiKey})
      : _googleApiKey = googleApiKey;

  /// Check if a location is within territory boundaries
  Future<bool> isLocationWithinTerritory(
    LatLng location,
    TerritoryBounds bounds,
  ) async {
    try {
      // Simple radius check for basic validation
      final distance = calculateDistance(
        location,
        LatLng(bounds.centerLat, bounds.centerLng),
      );

      // Use radius as basic boundary check (can be enhanced with polygon later)
      return distance <= bounds.radiusKm;
    } catch (e) {
      print('❌ [LOCATION_VALIDATION] Territory validation error: $e');
      return false;
    }
  }

  /// Generate Plus Code from coordinates using Google Maps API
  Future<String?> getPlusCodeFromCoordinates(LatLng coordinates) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/geocode/json?latlng=${coordinates.latitude},${coordinates.longitude}&result_type=plus_code&key=$_googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];
          final plusCode = result['plus_code'];

          if (plusCode != null) {
            // Combine compound_code with global_code for full Plus Code format
            final compoundCode = plusCode['compound_code'] as String?;
            final globalCode = plusCode['global_code'] as String?;

            if (compoundCode != null) {
              return compoundCode; // e.g., "Q9F3+78R Digos, Davao Del Sur"
            } else if (globalCode != null) {
              return globalCode; // e.g., "8Q7XQ9F3+78"
            }
          }
        }
      }

      print('❌ [PLUS_CODE] Failed to get Plus Code: ${response.body}');
      return null;
    } catch (e) {
      print('❌ [PLUS_CODE] Error generating Plus Code: $e');
      return null;
    }
  }

  /// Get formatted address from coordinates using Google Geocoding API
  Future<String?> getFormattedAddress(LatLng coordinates) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/geocode/json?latlng=${coordinates.latitude},${coordinates.longitude}&key=$_googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          return data['results'][0]['formatted_address'] as String;
        }
      }

      print('❌ [GEOCODING] Failed to get address: ${response.body}');
      return null;
    } catch (e) {
      print('❌ [GEOCODING] Error getting formatted address: $e');
      return null;
    }
  }

  /// Get detailed address components from coordinates
  Future<Map<String, dynamic>?> getAddressComponents(LatLng coordinates) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/geocode/json?latlng=${coordinates.latitude},${coordinates.longitude}&key=$_googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];
          final components = <String, dynamic>{};

          for (final component in result['address_components']) {
            final types = List<String>.from(component['types']);
            for (final type in types) {
              components[type] = component['long_name'];
            }
          }

          return components;
        }
      }

      return null;
    } catch (e) {
      print('❌ [GEOCODING] Error getting address components: $e');
      return null;
    }
  }

  /// Calculate distance between two coordinates in kilometers
  double calculateDistance(LatLng start, LatLng end) {
    const double earthRadius = 6371.0; // Earth's radius in kilometers

    final double lat1Rad = start.latitude * (math.pi / 180.0);
    final double lat2Rad = end.latitude * (math.pi / 180.0);
    final double deltaLatRad = (end.latitude - start.latitude) * (math.pi / 180.0);
    final double deltaLngRad = (end.longitude - start.longitude) * (math.pi / 180.0);

    final double a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  /// Calculate distance from territory center
  Future<double> calculateDistanceFromCenter(
    LatLng location,
    LatLng centerCoordinates,
  ) async {
    return calculateDistance(location, centerCoordinates);
  }

  /// Validate business hub location within territory and get complete info
  Future<BusinessHubLocation?> validateBusinessHubLocation({
    required LatLng coordinates,
    required TerritorySelectionData territory,
    String? userSelectedAddress,
  }) async {
    try {
      print('🔍 [LOCATION_VALIDATION] Validating business hub location: $coordinates');

      // Check if location is within territory bounds
      final isWithinBounds = await isLocationWithinTerritory(
        coordinates,
        territory.bounds,
      );

      print('📍 [LOCATION_VALIDATION] Within bounds: $isWithinBounds');

      // Get formatted address
      String? formattedAddress = userSelectedAddress;
      if (formattedAddress == null) {
        formattedAddress = await getFormattedAddress(coordinates);
        if (formattedAddress == null) {
          print('❌ [LOCATION_VALIDATION] Could not get formatted address');
          return null;
        }
      }

      // Get address components
      final addressComponents = await getAddressComponents(coordinates);

      // Generate Plus Code from coordinates
      final plusCode = await getPlusCodeFromCoordinates(coordinates);

      // Calculate distance from territory center
      final distanceFromCenter = calculateDistance(
        coordinates,
        territory.coordinates,
      );

      print('✅ [LOCATION_VALIDATION] Validation complete');
      print('   📍 Address: $formattedAddress');
      print('   🔗 Plus Code: $plusCode');
      print('   📏 Distance: ${distanceFromCenter.toStringAsFixed(2)}km');
      print('   ✓ Within bounds: $isWithinBounds');

      return BusinessHubLocation(
        formattedAddress: formattedAddress,
        plusCode: plusCode,
        coordinates: coordinates,
        addressComponents: addressComponents,
        isWithinTerritoryBounds: isWithinBounds,
        distanceFromCenter: distanceFromCenter,
        selectionTimestamp: DateTime.now(),
        source: userSelectedAddress != null
            ? LocationSource.userSelection
            : LocationSource.geocoded,
        bhcode: territory.bhcode,
        accuracyMeters: 10.0, // Default accuracy for map selection
      );
    } catch (e) {
      print('❌ [LOCATION_VALIDATION] Error validating location: $e');
      return null;
    }
  }

  /// Search for places within territory bounds
  Future<List<Map<String, dynamic>>> searchPlacesInTerritory({
    required String query,
    required TerritorySelectionData territory,
    int maxResults = 5,
  }) async {
    try {
      final center = territory.coordinates;
      final radius = (territory.bounds.radiusKm * 1000).toInt(); // Convert to meters

      final url = Uri.parse(
        '$_baseUrl/place/textsearch/json?query=$query&location=${center.latitude},${center.longitude}&radius=$radius&key=$_googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          final results = List<Map<String, dynamic>>.from(data['results']);
          return results.take(maxResults).toList();
        }
      }

      return [];
    } catch (e) {
      print('❌ [PLACES_SEARCH] Error searching places: $e');
      return [];
    }
  }

  /// Get place details by place ID
  Future<Map<String, dynamic>?> getPlaceDetails(String placeId) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/place/details/json?place_id=$placeId&fields=name,formatted_address,geometry,address_components&key=$_googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK') {
          return data['result'];
        }
      }

      return null;
    } catch (e) {
      print('❌ [PLACE_DETAILS] Error getting place details: $e');
      return null;
    }
  }
}