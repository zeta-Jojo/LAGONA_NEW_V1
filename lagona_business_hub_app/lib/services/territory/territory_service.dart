import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase_flutter;

import '../../models/business/business_hub_model.dart';

/// Service for handling territory selection and Google Maps integration
class TerritoryService {
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api';
  static const String _apiKey = 'AIzaSyCxDy_j6d_ihjneRAXhWvASUGcnt7tfSDw';

  /// Search for places using Google Places Autocomplete API
  /// Support all Philippine administrative levels (cities, barangays, zones, etc.)
  Future<List<PlaceAutocomplete>> searchPlaces(String query, {String? placeTypes}) async {
    if (query.isEmpty) return [];

    try {
      String typeFilter = '';
      if (placeTypes != null) {
        typeFilter = '&types=$placeTypes';
      }

      final String request =
          '$_baseUrl/place/autocomplete/json?input=$query'
          '$typeFilter&components=country:ph&key=$_apiKey';

      final response = await http.get(Uri.parse(request));

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'OK') {
          final predictions = result['predictions'] as List;
          return predictions
              .map<PlaceAutocomplete>((json) => PlaceAutocomplete.fromJson(json))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Error searching places: $e');
    }

    return [];
  }

  /// Search for Philippine regions
  Future<List<PlaceAutocomplete>> searchRegions(String query) async {
    return searchPlaces(query, placeTypes: 'administrative_area_level_1');
  }

  /// Search for provinces within a specific region
  Future<List<PlaceAutocomplete>> searchProvinces(String query) async {
    return searchPlaces(query, placeTypes: 'administrative_area_level_2');
  }

  /// Search for cities/municipalities within a province
  Future<List<PlaceAutocomplete>> searchCities(String query) async {
    return searchPlaces(query, placeTypes: 'locality');
  }

  /// Search for barangays within a city
  Future<List<PlaceAutocomplete>> searchBarangays(String query) async {
    return searchPlaces(query, placeTypes: 'administrative_area_level_3');
  }

  /// Search for zones, districts, or neighborhoods within a barangay
  Future<List<PlaceAutocomplete>> searchZonesAndDistricts(String query) async {
    return searchPlaces(query, placeTypes: 'sublocality_level_1|sublocality_level_2|neighborhood');
  }

  /// Search for all types of places (comprehensive search)
  Future<List<PlaceAutocomplete>> searchAllPlaces(String query) async {
    return searchPlaces(query);
  }

  /// Search within a specific administrative boundary
  Future<List<PlaceAutocomplete>> searchWithinBounds(
    String query,
    double lat,
    double lng,
    double radiusKm,
    {String? placeTypes}
  ) async {
    if (query.isEmpty) return [];

    try {
      String typeFilter = '';
      if (placeTypes != null) {
        typeFilter = '&types=$placeTypes';
      }

      // Calculate bounds for radius-based search
      final double latDelta = radiusKm / 111.0; // Approximate km per degree of latitude
      final double lngDelta = radiusKm / (111.0 * math.cos(lat * math.pi / 180));

      final String bounds =
          '${lat - latDelta},${lng - lngDelta}|${lat + latDelta},${lng + lngDelta}';

      final String request =
          '$_baseUrl/place/autocomplete/json?input=$query'
          '$typeFilter&components=country:ph&locationbias=rectangle:$bounds&key=$_apiKey';

      final response = await http.get(Uri.parse(request));

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'OK') {
          final predictions = result['predictions'] as List;
          return predictions
              .map<PlaceAutocomplete>((json) => PlaceAutocomplete.fromJson(json))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Error searching places within bounds: $e');
    }

    return [];
  }

  /// Get place details including coordinates and formatted address
  Future<PlaceDetails?> getPlaceDetails(String placeId) async {
    try {
      final String request =
          '$_baseUrl/place/details/json?place_id=$placeId'
          '&fields=name,formatted_address,geometry,address_components'
          '&key=$_apiKey';

      final response = await http.get(Uri.parse(request));

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['status'] == 'OK') {
          return PlaceDetails.fromJson(result['result']);
        }
      }
    } catch (e) {
      debugPrint('Error getting place details: $e');
    }

    return null;
  }

  /// Get current device location
  Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition();
    } catch (e) {
      debugPrint('Error getting current location: $e');
      return null;
    }
  }

  /// Get detailed address from GPS coordinates using Google Places API
  /// This method is used specifically for current location functionality
  Future<PlaceDetails?> getDetailedAddressFromCoordinates(double latitude, double longitude) async {
    debugPrint('🔍 [GEOCODING] Getting detailed address from coordinates: $latitude, $longitude');

    try {
      // First validate coordinates are within Philippines
      if (!isWithinPhilippines(latitude, longitude)) {
        debugPrint('❌ [GEOCODING] Coordinates outside Philippines bounds');
        return null;
      }

      // Use Google Places API reverse geocoding for maximum detail (no result_type restrictions)
      final String request =
          '$_baseUrl/geocode/json?latlng=$latitude,$longitude'
          '&key=$_apiKey&language=en&location_type=ROOFTOP,RANGE_INTERPOLATED,GEOMETRIC_CENTER';

      final response = await http.get(Uri.parse(request));

      if (response.statusCode == 200) {
        final result = json.decode(response.body);

        if (result['status'] == 'OK' && result['results'] != null) {
          final results = result['results'] as List;

          if (results.isNotEmpty) {
            // Find the most specific address (barangay > municipality > province > region)
            Map<String, dynamic>? bestResult;
            int bestSpecificity = -1;

            for (final resultItem in results) {
              final types = List<String>.from(resultItem['types'] as List);
              int specificity = _getAddressSpecificity(types);

              if (specificity > bestSpecificity) {
                bestSpecificity = specificity;
                bestResult = resultItem;
              }
            }

            if (bestResult != null) {
              // Parse the best result into PlaceDetails
              final placeDetails = _parseGeocodingResult(bestResult, latitude, longitude);

              if (placeDetails != null) {
                debugPrint('✅ [GEOCODING] Found detailed address: ${placeDetails.hierarchicalAddress}');
                debugPrint('   - Name: ${placeDetails.name}');
                debugPrint('   - Municipality: ${placeDetails.municipality}');
                debugPrint('   - Barangay: ${placeDetails.barangay}');
                debugPrint('   - Zone: ${placeDetails.zone}');
                debugPrint('   - District: ${placeDetails.district}');
                debugPrint('   - Province: ${placeDetails.province}');
                debugPrint('   - Specificity: ${_getLocationSpecificity(placeDetails)}');
                return placeDetails;
              }
            }
          }
        } else {
          debugPrint('⚠️ [GEOCODING] API Error: ${result['status']} - ${result['error_message'] ?? 'No error message'}');
        }
      } else {
        debugPrint('❌ [GEOCODING] HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('💥 [GEOCODING] Exception during reverse geocoding: $e');
    }

    // Enhanced fallback strategy: Try administrative-only search
    debugPrint('🔄 [GEOCODING] Trying administrative-only geocoding...');
    final administrativeResult = await _getAdministrativeAddressFromCoordinates(latitude, longitude);
    if (administrativeResult != null) {
      return administrativeResult;
    }

    // Final fallback to basic geocoding if all else fails
    debugPrint('🔄 [GEOCODING] Falling back to basic geocoding');
    return await _getBasicAddressFromCoordinates(latitude, longitude);
  }

  /// Secondary fallback: Get administrative-only address data
  Future<PlaceDetails?> _getAdministrativeAddressFromCoordinates(double latitude, double longitude) async {
    try {
      // Use administrative-only result types as fallback
      final String request =
          '$_baseUrl/geocode/json?latlng=$latitude,$longitude'
          '&key=$_apiKey&result_type=administrative_area_level_3|locality|administrative_area_level_2|administrative_area_level_1&language=en';

      final response = await http.get(Uri.parse(request));

      if (response.statusCode == 200) {
        final result = json.decode(response.body);

        if (result['status'] == 'OK' && result['results'] != null) {
          final results = result['results'] as List;

          if (results.isNotEmpty) {
            // Find the most specific administrative result
            Map<String, dynamic>? bestResult;
            int bestSpecificity = -1;

            for (final resultItem in results) {
              final types = List<String>.from(resultItem['types'] as List);
              int specificity = _getAddressSpecificity(types);

              if (specificity > bestSpecificity) {
                bestSpecificity = specificity;
                bestResult = resultItem;
              }
            }

            if (bestResult != null) {
              final placeDetails = _parseGeocodingResult(bestResult, latitude, longitude);

              if (placeDetails != null) {
                debugPrint('✅ [ADMINISTRATIVE_GEOCODING] Found address: ${placeDetails.hierarchicalAddress}');
                return placeDetails;
              }
            }
          }
        }
      }
    } catch (e) {
      debugPrint('💥 [ADMINISTRATIVE_GEOCODING] Exception: $e');
    }

    return null;
  }

  /// Calculate specificity level from address components
  int _calculateSpecificityLevel({
    String? premise,
    String? neighborhood,
    String? district,
    String? zone,
    String? barangay,
    String? municipality,
    String? province,
    String? region,
  }) {
    if (premise?.isNotEmpty == true) return 8; // Building level
    if (neighborhood?.isNotEmpty == true) return 7; // Neighborhood level
    if (district?.isNotEmpty == true) return 6; // Purok/Sitio level
    if (zone?.isNotEmpty == true) return 5; // Zone/District level
    if (barangay?.isNotEmpty == true) return 4; // Barangay level
    if (municipality?.isNotEmpty == true) return 3; // Municipality/City level
    if (province?.isNotEmpty == true) return 2; // Province level
    if (region?.isNotEmpty == true) return 1; // Region level
    return 0; // Unknown/Generic
  }

  /// Get coordinate precision description based on specificity level
  String _getCoordinatesPrecision(int specificityLevel) {
    switch (specificityLevel) {
      case 8:
      case 7:
        return 'Building-level accuracy';
      case 6:
      case 5:
        return 'Zone-level accuracy';
      case 4:
        return 'Barangay-level accuracy';
      case 3:
        return 'Municipality-level accuracy + GPS coordinates';
      case 2:
        return 'Province-level accuracy + GPS coordinates';
      case 1:
        return 'Region-level accuracy + GPS coordinates';
      default:
        return 'GPS coordinates only';
    }
  }

  /// Get location specificity for PlaceDetails
  int _getLocationSpecificity(PlaceDetails location) {
    if (location.district != null && location.district!.isNotEmpty) return 6; // Purok/Sitio level
    if (location.zone != null && location.zone!.isNotEmpty) return 5; // Zone/District level
    if (location.barangay != null && location.barangay!.isNotEmpty) return 4; // Barangay level
    if (location.municipality != null && location.municipality!.isNotEmpty) return 3; // City level
    if (location.province != null && location.province!.isNotEmpty) return 2; // Province level
    if (location.region != null && location.region!.isNotEmpty) return 1; // Region level
    return 0; // Unknown/Generic location
  }

  /// Get specificity score for address types (higher = more specific)
  int _getAddressSpecificity(List<String> types) {
    // Most specific: Building/Premise level
    if (types.contains('premise') || types.contains('establishment') || types.contains('point_of_interest')) return 8;

    // Street address level
    if (types.contains('street_address') || types.contains('route')) return 7;

    // Neighborhood/Purok/Sitio level
    if (types.contains('sublocality_level_2') || types.contains('neighborhood')) return 6;

    // Zone/District level
    if (types.contains('sublocality_level_1') || types.contains('sublocality')) return 5;

    // Barangay level (administrative_area_level_3)
    if (types.contains('administrative_area_level_3')) return 4;

    // Municipality/City level
    if (types.contains('locality')) return 3;

    // Province level
    if (types.contains('administrative_area_level_2')) return 2;

    // Region level
    if (types.contains('administrative_area_level_1')) return 1;

    // Generic/Unknown
    return 0;
  }

  /// Parse geocoding result into PlaceDetails
  PlaceDetails? _parseGeocodingResult(Map<String, dynamic> result, double latitude, double longitude) {
    try {
      final addressComponents = result['address_components'] as List<dynamic>?;
      final formattedAddress = result['formatted_address'] as String? ?? '';

      String? country;
      String? region;
      String? province;
      String? municipality;
      String? barangay;
      String? zone;
      String? district;
      String? postalCode;
      String? street;
      String? premise;
      String? neighborhood;
      String name = '';

      // Parse address components with enhanced granularity
      if (addressComponents != null) {
        for (final component in addressComponents) {
          final types = List<String>.from(component['types'] as List);
          final longName = component['long_name'] as String;

          if (types.contains('country')) {
            country = longName;
          } else if (types.contains('administrative_area_level_1')) {
            region = longName;
          } else if (types.contains('administrative_area_level_2')) {
            province = longName;
          } else if (types.contains('locality')) {
            municipality = longName;
          } else if (types.contains('administrative_area_level_3')) {
            barangay = longName;
          } else if (types.contains('sublocality_level_1') || types.contains('sublocality')) {
            zone = longName;
          } else if (types.contains('sublocality_level_2')) {
            district = longName;
          } else if (types.contains('neighborhood')) {
            neighborhood = longName;
          } else if (types.contains('route') || types.contains('street_address')) {
            street = longName;
          } else if (types.contains('premise') || types.contains('establishment')) {
            premise = longName;
          } else if (types.contains('postal_code')) {
            postalCode = longName;
          }
        }
      }

      // Determine the most specific name to use (prioritizing granular locations)
      if (premise?.isNotEmpty == true) {
        name = premise!;
      } else if (neighborhood?.isNotEmpty == true) {
        name = neighborhood!;
      } else if (district?.isNotEmpty == true) {
        name = district!;
      } else if (zone?.isNotEmpty == true) {
        name = zone!;
      } else if (barangay?.isNotEmpty == true) {
        name = barangay!;
      } else if (municipality?.isNotEmpty == true) {
        name = municipality!;
      } else if (province?.isNotEmpty == true) {
        name = province!;
      } else {
        name = formattedAddress.split(',').first.trim();
      }

      // Determine specificity level and detailed address availability
      int specificityLevel = _calculateSpecificityLevel(
        premise: premise,
        neighborhood: neighborhood,
        district: district,
        zone: zone,
        barangay: barangay,
        municipality: municipality,
        province: province,
        region: region,
      );

      bool hasDetailedAddress = specificityLevel >= 4; // Barangay level or higher
      String coordinatesPrecision = _getCoordinatesPrecision(specificityLevel);

      return PlaceDetails(
        name: name,
        formattedAddress: formattedAddress,
        location: LatLng(latitude, longitude),
        country: country,
        region: region,
        province: province,
        municipality: municipality,
        barangay: barangay,
        zone: zone,
        district: district,
        postalCode: postalCode,
        hasDetailedAddress: hasDetailedAddress,
        specificityLevel: specificityLevel,
        coordinatesPrecision: coordinatesPrecision,
      );
    } catch (e) {
      debugPrint('❌ [GEOCODING] Error parsing geocoding result: $e');
      return null;
    }
  }

  /// Fallback basic reverse geocoding (private method)
  Future<PlaceDetails?> _getBasicAddressFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        // Calculate specificity for basic geocoding result
        int specificityLevel = _calculateSpecificityLevel(
          district: place.subThoroughfare,
          zone: place.thoroughfare,
          barangay: place.subLocality,
          municipality: place.locality,
          province: place.subAdministrativeArea,
          region: place.administrativeArea,
        );

        bool hasDetailedAddress = specificityLevel >= 4; // Barangay level or higher
        String coordinatesPrecision = _getCoordinatesPrecision(specificityLevel);

        // Create a basic PlaceDetails from placemark data
        return PlaceDetails(
          name: place.subLocality ?? place.locality ?? 'Unknown Location',
          formattedAddress: _buildFormattedAddress(place),
          location: LatLng(latitude, longitude),
          country: place.country,
          region: place.administrativeArea,
          province: place.subAdministrativeArea,
          municipality: place.locality,
          barangay: place.subLocality,
          zone: place.thoroughfare,
          district: place.subThoroughfare,
          postalCode: place.postalCode,
          hasDetailedAddress: hasDetailedAddress,
          specificityLevel: specificityLevel,
          coordinatesPrecision: coordinatesPrecision,
        );
      }
    } catch (e) {
      debugPrint('Error in basic reverse geocoding: $e');
    }
    return null;
  }

  /// Build formatted address from placemark components
  String _buildFormattedAddress(Placemark place) {
    List<String> parts = [];
    if (place.subThoroughfare?.isNotEmpty == true) parts.add(place.subThoroughfare!);
    if (place.thoroughfare?.isNotEmpty == true) parts.add(place.thoroughfare!);
    if (place.subLocality?.isNotEmpty == true) parts.add(place.subLocality!);
    if (place.locality?.isNotEmpty == true) parts.add(place.locality!);
    if (place.subAdministrativeArea?.isNotEmpty == true) parts.add(place.subAdministrativeArea!);
    if (place.administrativeArea?.isNotEmpty == true) parts.add(place.administrativeArea!);
    if (place.country?.isNotEmpty == true) parts.add(place.country!);
    return parts.join(', ');
  }

  /// Legacy method for backward compatibility - now deprecated
  @Deprecated('Use search functionality instead of coordinate-based address lookup')
  Future<String?> getAddressFromCoordinates(double latitude, double longitude) async {
    debugPrint('⚠️ [DEPRECATED] getAddressFromCoordinates called - use search instead');
    final placeDetails = await _getBasicAddressFromCoordinates(latitude, longitude);
    return placeDetails?.hierarchicalAddress ?? placeDetails?.formattedAddress;
  }

  /// Validate if coordinates are within Philippines bounds
  bool isWithinPhilippines(double latitude, double longitude) {
    // Philippines approximate bounds
    const double minLat = 4.2258064;   // Southernmost point
    const double maxLat = 21.3210946;  // Northernmost point
    const double minLng = 114.0952145; // Westernmost point
    const double maxLng = 127.6444784; // Easternmost point

    return latitude >= minLat &&
        latitude <= maxLat &&
        longitude >= minLng &&
        longitude <= maxLng;
  }

  /// Generate BHCODE using database function for consistency
  Future<String> generateBHCode(String municipality) async {
    try {
      // Import supabase_flutter for database access
      final supabase = supabase_flutter.Supabase.instance.client;

      // Use the database function to generate BHCODE consistently
      final result = await supabase.rpc('generate_bhcode', params: {
        'municipality_name': municipality,
      });

      if (result != null && result is String) {
        debugPrint('Generated BHCODE: $result for municipality: $municipality');
        return result;
      } else {
        throw Exception('Database function returned null or invalid result');
      }
    } catch (e) {
      debugPrint('Error generating BHCODE via database: $e');

      // Fallback to local generation as backup
      String cityCode = _getCityCode(municipality);
      final fallbackCode = '$cityCode${DateTime.now().millisecondsSinceEpoch.toString().substring(10)}';
      debugPrint('Using fallback BHCODE: $fallbackCode');
      return fallbackCode;
    }
  }

  /// Get standardized city code for BHCODE generation
  String _getCityCode(String municipality) {
    // Remove common suffixes and get abbreviation
    String cleaned = municipality
        .toUpperCase()
        .replaceAll(' CITY', '')
        .replaceAll(' MUNICIPALITY', '')
        .replaceAll(' TOWN', '');

    // Special cases for known cities
    final cityCodeMap = {
      'CEBU': 'CEBU',
      'MANILA': 'MNL',
      'QUEZON': 'QC',
      'MAKATI': 'MAK',
      'TAGUIG': 'TAG',
      'PASIG': 'PSG',
      'DAVAO': 'DVO',
      'ILOILO': 'ILO',
      'BACOLOD': 'BCD',
      'CAGAYAN DE ORO': 'CDO',
    };

    if (cityCodeMap.containsKey(cleaned)) {
      return cityCodeMap[cleaned]!;
    }

    // Generate code from first letters of words or first 4 characters
    List<String> words = cleaned.split(' ');
    if (words.length > 1) {
      return words.map((word) => word.isNotEmpty ? word[0] : '').join('').padRight(4, 'X');
    }

    return cleaned.length >= 4 ? cleaned.substring(0, 4) : cleaned.padRight(4, 'X');
  }

  /// Create territory bounds from coordinates and radius
  TerritoryBounds createRadiusTerritory(double centerLat, double centerLng, double radiusKm) {
    return TerritoryBounds(
      centerLat: centerLat,
      centerLng: centerLng,
      radiusKm: radiusKm,
    );
  }

  /// Create territory bounds from polygon points
  TerritoryBounds createPolygonTerritory(List<LatLng> polygonPoints) {
    if (polygonPoints.isEmpty) {
      throw ArgumentError('Polygon points cannot be empty');
    }

    // Calculate center point (centroid)
    double centerLat = polygonPoints.map((p) => p.latitude).reduce((a, b) => a + b) / polygonPoints.length;
    double centerLng = polygonPoints.map((p) => p.longitude).reduce((a, b) => a + b) / polygonPoints.length;

    // Convert LatLng to Map for JSON serialization
    List<Map<String, dynamic>> points = polygonPoints
        .map((point) => {'lat': point.latitude, 'lng': point.longitude})
        .toList();

    // Calculate approximate radius (distance from center to farthest point)
    double maxDistance = 0;
    for (LatLng point in polygonPoints) {
      double distance = Geolocator.distanceBetween(
        centerLat, centerLng, point.latitude, point.longitude,
      ) / 1000; // Convert to km
      if (distance > maxDistance) {
        maxDistance = distance;
      }
    }

    return TerritoryBounds(
      centerLat: centerLat,
      centerLng: centerLng,
      radiusKm: maxDistance,
      polygonPoints: points,
    );
  }

  /// Validate territory bounds don't overlap with existing ones
  Future<bool> validateTerritoryBounds(TerritoryBounds bounds, {String? excludeBhcode}) async {
    // In a real implementation, this would check against the database
    // For now, we'll just validate the bounds are reasonable

    if (!isWithinPhilippines(bounds.centerLat, bounds.centerLng)) {
      return false;
    }

    // Validate radius is reasonable (not too large or small)
    if (bounds.radiusKm < 0.5 || bounds.radiusKm > 100) {
      return false;
    }

    return true;
  }

  /// Get location specificity for PlaceDetails (delegates to PlaceDetails method)
  int getLocationSpecificity(PlaceDetails location) {
    return location.getLocationSpecificity(location);
  }

  /// Get distance tolerance for location (delegates to PlaceDetails method)
  double getDistanceToleranceForLocation(PlaceDetails location) {
    return location.getDistanceToleranceForLocation(location);
  }

  /// Check if location should be replaced (delegates to PlaceDetails method)
  bool shouldReplaceLocation(PlaceDetails newLocation, PlaceDetails currentLocation, double distance) {
    return newLocation.shouldReplaceLocation(newLocation, currentLocation, distance);
  }
}

/// Model for Google Places Autocomplete predictions
class PlaceAutocomplete {
  final String description;
  final String placeId;
  final List<String> types;
  final String? structuredFormatting;

  PlaceAutocomplete({
    required this.description,
    required this.placeId,
    required this.types,
    this.structuredFormatting,
  });

  factory PlaceAutocomplete.fromJson(Map<String, dynamic> json) {
    return PlaceAutocomplete(
      description: json['description'] as String,
      placeId: json['place_id'] as String,
      types: List<String>.from(json['types'] as List),
      structuredFormatting: json['structured_formatting']?['main_text'] as String?,
    );
  }
}

/// Model for Google Places Details with complete Philippine administrative hierarchy
class PlaceDetails {
  final String name;
  final String formattedAddress;
  final LatLng location;
  final String? country;
  final String? region; // administrative_area_level_1
  final String? province; // administrative_area_level_2
  final String? municipality; // locality
  final String? barangay; // administrative_area_level_3
  final String? zone; // sublocality_level_1
  final String? district; // sublocality_level_2
  final String? postalCode;
  final List<String> addressTypes;

  // Enhanced accuracy indicators
  final bool hasDetailedAddress;
  final int specificityLevel;
  final String coordinatesPrecision;

  PlaceDetails({
    required this.name,
    required this.formattedAddress,
    required this.location,
    this.country,
    this.region,
    this.province,
    this.municipality,
    this.barangay,
    this.zone,
    this.district,
    this.postalCode,
    this.addressTypes = const [],
    this.hasDetailedAddress = false,
    this.specificityLevel = 0,
    this.coordinatesPrecision = 'Unknown',
  });

  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    final geometry = json['geometry'] as Map<String, dynamic>;
    final location = geometry['location'] as Map<String, dynamic>;

    final addressComponents = json['address_components'] as List<dynamic>?;

    String? country;
    String? region;
    String? province;
    String? municipality;
    String? barangay;
    String? zone;
    String? district;
    String? postalCode;
    List<String> allTypes = [];

    // Parse address components to extract complete Philippine administrative hierarchy
    if (addressComponents != null) {
      for (final component in addressComponents) {
        final types = List<String>.from(component['types'] as List);
        final longName = component['long_name'] as String;
        allTypes.addAll(types);

        if (types.contains('country')) {
          country = longName;
        } else if (types.contains('administrative_area_level_1')) {
          region = longName; // Region (e.g., "Central Visayas", "National Capital Region")
        } else if (types.contains('administrative_area_level_2')) {
          province = longName; // Province (e.g., "Cebu", "Metro Manila")
        } else if (types.contains('locality')) {
          municipality = longName; // City/Municipality (e.g., "Cebu City", "Lapu-Lapu City")
        } else if (types.contains('administrative_area_level_3')) {
          barangay = longName; // Barangay (e.g., "Barangay Lahug", "Barangay IT Park")
        } else if (types.contains('sublocality_level_1') || types.contains('sublocality')) {
          zone = longName; // Zone/District (e.g., "Zone 1", "District 7")
        } else if (types.contains('sublocality_level_2')) {
          district = longName; // Purok/Sitio (e.g., "Purok 1", "Sitio San Miguel")
        } else if (types.contains('postal_code')) {
          postalCode = longName;
        }
      }
    }

    return PlaceDetails(
      name: json['name'] as String,
      formattedAddress: json['formatted_address'] as String,
      location: LatLng(
        (location['lat'] as num).toDouble(),
        (location['lng'] as num).toDouble(),
      ),
      country: country,
      region: region,
      province: province,
      municipality: municipality,
      barangay: barangay,
      zone: zone,
      district: district,
      postalCode: postalCode,
      addressTypes: allTypes.toSet().toList(), // Remove duplicates
    );
  }

  /// Get the most specific administrative location name with GPS coordinates fallback
  String get mostSpecificLocation {
    String baseLocation = '';

    if (district != null) {
      baseLocation = district!;
    } else if (zone != null) {
      baseLocation = zone!;
    } else if (barangay != null) {
      baseLocation = barangay!;
    } else if (municipality != null) {
      baseLocation = municipality!;
    } else if (province != null) {
      baseLocation = province!;
    } else if (region != null) {
      baseLocation = region!;
    } else {
      baseLocation = name;
    }

    // Add GPS coordinates when detailed address is not available (municipality level or lower specificity)
    if (!hasDetailedAddress && specificityLevel <= 3) {
      final lat = location.latitude.toStringAsFixed(4);
      final lng = location.longitude.toStringAsFixed(4);
      final latDir = location.latitude >= 0 ? 'N' : 'S';
      final lngDir = location.longitude >= 0 ? 'E' : 'W';
      return '$baseLocation (GPS: ${lat.replaceAll('-', '')}°$latDir, ${lng.replaceAll('-', '')}°$lngDir)';
    }

    return baseLocation;
  }

  /// Get hierarchical address string (most specific to least specific)
  String get hierarchicalAddress {
    List<String> parts = [];
    if (district != null) parts.add(district!);
    if (zone != null && zone != district) parts.add(zone!);
    if (barangay != null && barangay != zone) parts.add(barangay!);
    if (municipality != null && municipality != barangay) parts.add(municipality!);
    if (province != null && province != municipality) parts.add(province!);
    if (region != null && region != province) parts.add(region!);
    return parts.join(', ');
  }

  /// Check if this location contains another location in its hierarchy
  bool contains(PlaceDetails other) {
    // If regions match, check if this location is higher in hierarchy
    if (region == other.region) {
      // Same region - check province level
      if (province == null) return true; // This is region level, contains everything in region
      if (province == other.province) {
        // Same province - check municipality level
        if (municipality == null) return true; // This is province level
        if (municipality == other.municipality) {
          // Same municipality - check barangay level
          if (barangay == null) return true; // This is municipality level
          if (barangay == other.barangay) {
            // Same barangay - check zone level
            if (zone == null) return true; // This is barangay level
            return zone == other.zone; // Same zone
          }
        }
      }
    }
    return false;
  }

  /// Get the specificity level of a location (higher number = more specific)
  int getLocationSpecificity(PlaceDetails location) {
    if (location.district != null && location.district!.isNotEmpty) return 6; // Purok/Sitio level
    if (location.zone != null && location.zone!.isNotEmpty) return 5; // Zone/District level
    if (location.barangay != null && location.barangay!.isNotEmpty) return 4; // Barangay level
    if (location.municipality != null && location.municipality!.isNotEmpty) return 3; // City level
    if (location.province != null && location.province!.isNotEmpty) return 2; // Province level
    if (location.region != null && location.region!.isNotEmpty) return 1; // Region level
    return 0; // Unknown/Generic location
  }

  /// Check if a new location is more specific than the current one
  bool isMoreSpecificLocation(PlaceDetails newLocation, PlaceDetails? currentLocation) {
    if (currentLocation == null) return true;
    return getLocationSpecificity(newLocation) > getLocationSpecificity(currentLocation);
  }

  /// Check if locations are at the same administrative level
  bool isSameSpecificityLevel(PlaceDetails location1, PlaceDetails location2) {
    return getLocationSpecificity(location1) == getLocationSpecificity(location2);
  }

  /// Get appropriate distance tolerance based on location specificity
  double getDistanceToleranceForLocation(PlaceDetails location) {
    final specificity = getLocationSpecificity(location);
    switch (specificity) {
      case 6: // Purok/Sitio level
      case 5: // Zone/District level
        return 0.5; // 500m - high precision required
      case 4: // Barangay level
        return 2.0; // 2km - medium precision
      case 3: // City level
        return 5.0; // 5km - standard precision
      case 2: // Province level
        return 10.0; // 10km - broad area
      case 1: // Region level
        return 25.0; // 25km - very broad area
      default:
        return 1.0; // 1km - default for unknown locations
    }
  }

  /// Check if a location should replace another based on specificity and proximity
  bool shouldReplaceLocation(PlaceDetails newLocation, PlaceDetails currentLocation, double distance) {
    // Never replace a more specific location with a less specific one
    if (!isMoreSpecificLocation(newLocation, currentLocation) &&
        !isSameSpecificityLevel(newLocation, currentLocation)) {
      return false;
    }

    // Check if within appropriate distance tolerance
    final tolerance = getDistanceToleranceForLocation(currentLocation);
    return distance <= tolerance;
  }
}

/// Model for territory selection result
class TerritorySelection {
  final String municipality;
  final String province;
  final LatLng coordinates;
  final TerritoryBounds bounds;
  final String bhcode;

  TerritorySelection({
    required this.municipality,
    required this.province,
    required this.coordinates,
    required this.bounds,
    required this.bhcode,
  });

  Map<String, dynamic> toJson() => {
        'municipality': municipality,
        'province': province,
        'coordinates': {
          'lat': coordinates.latitude,
          'lng': coordinates.longitude,
        },
        'territory_boundaries': bounds.toJson(),
        'bhcode': bhcode,
      };
}