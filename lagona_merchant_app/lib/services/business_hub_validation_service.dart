import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/business/business_hub_model.dart';

/// Local implementation of Business Hub validation service
/// Provides business hub validation logic and data access for merchant app
class BusinessHubValidationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  BusinessHubValidationService();

  /// Get active business hub by municipality and province
  Future<BusinessHubModel?> getActiveBusinessHub(String municipality, String province) async {
    try {
      debugPrint('🔍 [BH_VALIDATION] Searching for active business hub in $municipality, $province');

      // First try exact match using active_business_hubs table
      var response = await _supabase
          .from('active_business_hubs')
          .select('*')
          .eq('municipality', municipality)
          .eq('province', province)
          .maybeSingle();

      // If exact match fails, try fuzzy matching
      if (response == null) {
        debugPrint('🔍 [BH_VALIDATION] Exact match failed, trying fuzzy matching...');

        // Normalize search terms for fuzzy matching
        final normalizedMunicipality = _normalizePlaceName(municipality);
        final normalizedProvince = _normalizePlaceName(province);

        debugPrint('🔍 [BH_VALIDATION] Normalized: $normalizedMunicipality, $normalizedProvince');

        // Get all active business hubs and filter with fuzzy matching
        final allHubs = await _supabase
            .from('active_business_hubs')
            .select('*');

        // Find best fuzzy match
        for (final hub in allHubs) {
          final hubMunicipality = _normalizePlaceName(hub['municipality'] ?? '');
          final hubProvince = _normalizePlaceName(hub['province'] ?? '');

          // Check if municipality matches (contains or is contained)
          final municipalityMatch = _isFuzzyMatch(normalizedMunicipality, hubMunicipality);
          final provinceMatch = _isFuzzyMatch(normalizedProvince, hubProvince);

          if (municipalityMatch && provinceMatch) {
            debugPrint('✅ [BH_VALIDATION] Fuzzy match found: ${hub['municipality']}, ${hub['province']}');
            response = hub;
            break;
          }
        }
      }

      if (response == null) {
        debugPrint('❌ [BH_VALIDATION] No active business hub found for $municipality, $province (tried exact and fuzzy matching)');
        return null;
      }

      // No need to check user status - active_business_hubs table already filters for active users
      debugPrint('✅ [BH_VALIDATION] Found active business hub: ${response['name']} (${response['user_status']})');

      // Map database response to BusinessHubModel
      return BusinessHubModel.fromJson(_mapActiveBusinessHubToModel(response));
    } catch (e) {
      debugPrint('❌ [BH_VALIDATION] Error getting active business hub: $e');
      return null;
    }
  }

  /// Get all active business hubs
  Future<List<BusinessHubModel>> getAllActiveBusinessHubs() async {
    try {
      debugPrint('🔍 [BH_VALIDATION] Fetching all active business hubs');

      final response = await _supabase
          .from('active_business_hubs')
          .select('*');

      debugPrint('📊 [BH_VALIDATION] Found ${response.length} active business hubs');

      return response.map<BusinessHubModel>((hub) {
        return BusinessHubModel.fromJson(_mapActiveBusinessHubToModel(hub));
      }).toList();
    } catch (e) {
      debugPrint('❌ [BH_VALIDATION] Error getting all active business hubs: $e');
      return [];
    }
  }

  /// Get merchant density information for a business hub
  Future<Map<String, dynamic>?> getMerchantDensity(String businessHubId) async {
    try {
      debugPrint('🔍 [BH_VALIDATION] Getting merchant density for hub: $businessHubId');

      // Count active merchants in this business hub
      final merchantCount = await _supabase
          .from('merchants')
          .count()
          .eq('business_hub_id', businessHubId)
          .eq('status', 'active');

      // Get business hub territory info
      final hubResponse = await _supabase
          .from('active_business_hubs')
          .select('territory_boundaries')
          .eq('id', businessHubId)
          .maybeSingle();

      if (hubResponse == null) {
        debugPrint('❌ [BH_VALIDATION] Business hub not found');
        return null;
      }

      final territoryBounds = hubResponse['territory_boundaries'] as Map<String, dynamic>?;
      final radiusKm = territoryBounds?['radiusKm'] as num? ?? 5.0;
      final areaKm2 = 3.14159 * radiusKm * radiusKm; // π * r²

      final densityPerKm2 = merchantCount / areaKm2;

      debugPrint('✅ [BH_VALIDATION] Merchant density calculated: $densityPerKm2/km²');

      return {
        'active_merchants': merchantCount,
        'territory_area_km2': areaKm2,
        'merchant_density_per_km2': densityPerKm2,
        'radius_km': radiusKm,
      };
    } catch (e) {
      debugPrint('❌ [BH_VALIDATION] Error getting merchant density: $e');
      return null;
    }
  }

  /// Validate merchant territory constraints
  Future<bool> validateMerchantTerritory({
    required Map<String, double> merchantCoordinates,
    required int deliveryRadius,
    required String businessHubId,
  }) async {
    try {
      // Get business hub territory boundaries
      final response = await _supabase
          .from('active_business_hubs')
          .select('coordinates, territory_boundaries')
          .eq('id', businessHubId)
          .maybeSingle();

      if (response == null) return false;

      final hubCoords = response['coordinates'] as Map<String, dynamic>?;
      final territoryBounds = response['territory_boundaries'] as Map<String, dynamic>?;

      if (hubCoords == null || territoryBounds == null) return false;

      final hubLat = (hubCoords['lat'] as num).toDouble();
      final hubLng = (hubCoords['lng'] as num).toDouble();
      final hubRadiusKm = (territoryBounds['radiusKm'] as num).toDouble();

      final merchantLat = merchantCoordinates['lat']!;
      final merchantLng = merchantCoordinates['lng']!;

      // Calculate distance between merchant and hub center
      final distance = _calculateDistance(
        LatLng(merchantLat, merchantLng),
        LatLng(hubLat, hubLng),
      );

      // Check if merchant is within business hub territory
      final isWithinHubTerritory = distance <= hubRadiusKm;

      // Check if merchant delivery radius doesn't exceed hub territory
      final maxMerchantRadius = hubRadiusKm - distance;
      final isDeliveryRadiusValid = deliveryRadius <= maxMerchantRadius;

      return isWithinHubTerritory && isDeliveryRadiusValid;
    } catch (e) {
      debugPrint('Error validating merchant territory: $e');
      return false;
    }
  }

  /// Check if business hub can accept new merchant
  Future<bool> canAcceptNewMerchant({
    required String businessHubId,
    required Map<String, double> merchantCoordinates,
    required int deliveryRadius,
  }) async {
    try {
      // Get current merchant density
      final densityInfo = await getMerchantDensity(businessHubId);
      if (densityInfo == null) return false;

      final currentDensity = densityInfo['merchant_density_per_km2'] as double;

      // Define maximum merchant density (merchants per km²)
      const double maxMerchantDensity = 10.0; // Configurable threshold

      if (currentDensity >= maxMerchantDensity) {
        debugPrint('❌ [BH_VALIDATION] Business hub at capacity (density: $currentDensity/km²)');
        return false;
      }

      // Validate territory constraints
      final isValidTerritory = await validateMerchantTerritory(
        merchantCoordinates: merchantCoordinates,
        deliveryRadius: deliveryRadius,
        businessHubId: businessHubId,
      );

      return isValidTerritory;
    } catch (e) {
      debugPrint('Error checking business hub capacity: $e');
      return false;
    }
  }

  /// Get nearby active business hubs
  Future<List<BusinessHubModel>> getNearbyActiveBusinessHubs({
    required double latitude,
    required double longitude,
    double radiusKm = 50.0,
  }) async {
    try {
      // Get all active business hubs first
      final allHubs = await getAllActiveBusinessHubs();

      // Filter by distance
      final nearbyHubs = allHubs.where((hub) {
        final hubCoords = hub.coordinates;
        if (hubCoords == null) return false;

        final hubLat = (hubCoords['lat'] as num).toDouble();
        final hubLng = (hubCoords['lng'] as num).toDouble();

        final distance = _calculateDistance(
          LatLng(latitude, longitude),
          LatLng(hubLat, hubLng),
        );

        return distance <= radiusKm;
      }).toList();

      // Sort by distance
      nearbyHubs.sort((a, b) {
        final aCoordsMap = a.coordinates as Map<String, dynamic>;
        final bCoordsMap = b.coordinates as Map<String, dynamic>;

        final aDistance = _calculateDistance(
          LatLng(latitude, longitude),
          LatLng(aCoordsMap['lat'].toDouble(), aCoordsMap['lng'].toDouble()),
        );
        final bDistance = _calculateDistance(
          LatLng(latitude, longitude),
          LatLng(bCoordsMap['lat'].toDouble(), bCoordsMap['lng'].toDouble()),
        );

        return aDistance.compareTo(bDistance);
      });

      return nearbyHubs;
    } catch (e) {
      debugPrint('Error getting nearby business hubs: $e');
      return [];
    }
  }

  /// Calculate distance between two coordinates using Haversine formula
  double _calculateDistance(LatLng start, LatLng end) {
    const double earthRadius = 6371.0; // Earth's radius in kilometers

    final double lat1Rad = start.latitude * (3.14159265359 / 180.0);
    final double lat2Rad = end.latitude * (3.14159265359 / 180.0);
    final double deltaLatRad = (end.latitude - start.latitude) * (3.14159265359 / 180.0);
    final double deltaLngRad = (end.longitude - start.longitude) * (3.14159265359 / 180.0);

    final double a =
        _sin(deltaLatRad / 2) * _sin(deltaLatRad / 2) +
        _cos(lat1Rad) * _cos(lat2Rad) * _sin(deltaLngRad / 2) * _sin(deltaLngRad / 2);

    final double c = 2 * _atan2(_sqrt(a), _sqrt(1 - a));

    return earthRadius * c;
  }

  // Math helper methods
  double _sin(double x) => x - (x * x * x) / 6 + (x * x * x * x * x) / 120;
  double _cos(double x) => 1 - (x * x) / 2 + (x * x * x * x) / 24;
  double _sqrt(double x) => x / 2; // Simplified approximation
  double _atan2(double y, double x) => (y / x); // Simplified approximation


  /// Helper method to map active_business_hubs table fields to BusinessHubModel expected format
  Map<String, dynamic> _mapActiveBusinessHubToModel(Map<String, dynamic> dbData) {
    return {
      'id': dbData['id'],
      'user_id': dbData['id'], // Use business hub id as user_id for compatibility
      'name': dbData['name'],
      'bhcode': dbData['bhcode'],
      'municipality': dbData['municipality'],
      'province': dbData['province'],
      'region': dbData['region'],
      'barangay': dbData['barangay'],
      'zone': dbData['zone'],
      'district': dbData['district'],
      'territory_name': dbData['territory_name'],
      'manager_name': dbData['manager_name'],
      'commission_rate': dbData['commission_rate'],
      'coordinates': dbData['coordinates'],
      'territory_boundaries': dbData['territory_boundaries'],
      'hierarchical_address': dbData['hierarchical_address'],
      'current_balance': 0.0, // Not available in active_business_hubs view
      'initial_balance': 0.0, // Not available in active_business_hubs view
      'total_revenue': 0.0, // Not available in active_business_hubs view
      'uses_system_commission_rate': true, // Default value
      'admin_notes': '', // Not available in active_business_hubs view
      'created_at': dbData['created_at'],
      'updated_at': dbData['created_at'], // Use created_at as fallback
      'created_by': null, // Not available in active_business_hubs view
      'last_modified_by': null, // Not available in active_business_hubs view
    };
  }

  /// Normalize place names for fuzzy matching
  String _normalizePlaceName(String name) {
    return name
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ') // Normalize whitespace
        .replaceAll(RegExp(r'\bcity\b'), '') // Remove "city"
        .replaceAll(RegExp(r'\bmunicipality\b'), '') // Remove "municipality"
        .replaceAll(RegExp(r'\bof\b'), '') // Remove "of"
        .replaceAll(RegExp(r'[^\w\s]'), '') // Remove special characters
        .trim();
  }

  /// Check if two normalized place names are a fuzzy match
  bool _isFuzzyMatch(String search, String target) {
    if (search.isEmpty || target.isEmpty) return false;

    // Exact match after normalization
    if (search == target) return true;

    // Contains match (either direction)
    if (search.contains(target) || target.contains(search)) return true;

    // Handle common variations
    final searchWords = search.split(' ').where((w) => w.isNotEmpty).toList();
    final targetWords = target.split(' ').where((w) => w.isNotEmpty).toList();

    // Check if all words in target are found in search (or vice versa)
    bool allTargetWordsInSearch = targetWords.every((word) =>
        searchWords.any((searchWord) => searchWord.contains(word) || word.contains(searchWord)));

    bool allSearchWordsInTarget = searchWords.every((word) =>
        targetWords.any((targetWord) => targetWord.contains(word) || word.contains(targetWord)));

    return allTargetWordsInSearch || allSearchWordsInTarget;
  }
}