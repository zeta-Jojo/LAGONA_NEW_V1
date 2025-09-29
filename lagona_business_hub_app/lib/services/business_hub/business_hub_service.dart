import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/business/business_hub_model.dart';
import '../supabase/supabase_service.dart';
import 'dart:math' as math;

part 'business_hub_service.g.dart';

@riverpod
BusinessHubService businessHubService(Ref ref) {
  return BusinessHubService(ref.read(supabaseServiceProvider));
}

class BusinessHubService {
  final SupabaseClient _supabase;

  BusinessHubService(this._supabase);

  // Get current business hub for authenticated user
  Future<BusinessHubModel?> getCurrentBusinessHub() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('business_hubs')
          .select('''
            *,
            users!business_hubs_user_id_fkey (
              full_name,
              email,
              phone_number
            )
          ''')
          .eq('user_id', user.id)
          .maybeSingle();

      if (response == null) return null;

      // Get statistics for this business hub
      final stats = await getBusinessHubStats(response['id']);
      
      // Create model with calculated statistics
      final modelData = Map<String, dynamic>.from(response);
      modelData['activeLoadingStations'] = stats['loadingStations'];
      modelData['activeMerchants'] = stats['merchants'];
      modelData['totalOrders'] = stats['totalOrders'];
      // Calculate total riders from loading stations
      modelData['totalRiders'] = await _getTotalRidersCount(response['id']);

      return BusinessHubModel.fromJson(modelData);
    } catch (e) {
      throw Exception('Failed to get current business hub: $e');
    }
  }

  // Update business hub location data
  Future<void> updateLocationData(String businessHubId, LocationData locationData) async {
    try {
      await _supabase
          .from('business_hubs')
          .update({
            'location': locationData.toJson(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', businessHubId);
    } catch (e) {
      throw Exception('Failed to update location data: $e');
    }
  }

  // Validate Plus Code format
  bool validatePlusCode(String plusCode) {
    // Plus Code format: 8 characters + '+' + 3 characters (e.g., "Q9F3+78R")
    final plusCodeRegex = RegExp(r'^[23456789CFGHJMPQRVWX]{8}\+[23456789CFGHJMPQRVWX]{2,3}$');
    return plusCodeRegex.hasMatch(plusCode.toUpperCase().replaceAll(' ', ''));
  }

  // Generate Plus Code from coordinates (simplified)
  String generatePlusCode(double lat, double lng, String locality) {
    // This is a simplified version - in production, use the official Plus Codes library
    // For now, return a placeholder format that matches Philippine addresses
    final latStr = lat.toStringAsFixed(4).replaceAll('.', '').substring(0, 4);
    final lngStr = lng.toStringAsFixed(4).replaceAll('.', '').substring(0, 4);
    return '${latStr.substring(0, 4)}+${lngStr.substring(0, 3)} $locality';
  }

  // Consolidate location data from various sources
  LocationData consolidateLocationData({
    required double lat,
    required double lng,
    required String formattedAddress,
    String? plusCode,
    double? accuracyMeters,
    required Map<String, String> administrative,
    double? territoryRadiusKm,
    String source = 'gps',
    String validationStatus = 'pending',
  }) {
    // Generate Plus Code if not provided
    final generatedPlusCode = plusCode ?? generatePlusCode(lat, lng, administrative['municipality'] ?? '');

    return LocationData(
      display: formattedAddress,
      plusCode: generatedPlusCode,
      coordinates: {'lat': lat, 'lng': lng},
      accuracyMeters: accuracyMeters ?? 10.0,
      source: source,
      validationStatus: validationStatus,
      administrative: administrative,
      territory: {
        'radius_km': territoryRadiusKm ?? 15.0,
        'is_within_bounds': true,
        'distance_from_center': 0.0,
        'boundaries': {},
        'selected_at': DateTime.now().toIso8601String(),
      },
    );
  }

  // Calculate distance between two coordinates (Haversine formula)
  double calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);

    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  // Validate if coordinates are within territory bounds
  bool isWithinTerritoryBounds(double lat, double lng, LocationData businessHubLocation) {
    if (businessHubLocation.territoryRadiusKm <= 0) return false;

    final double distance = calculateDistance(
      lat,
      lng,
      businessHubLocation.lat,
      businessHubLocation.lng,
    );

    return distance <= businessHubLocation.territoryRadiusKm;
  }

  // Helper method to get total riders count
  Future<int> _getTotalRidersCount(String businessHubId) async {
    try {
      // Get all loading stations for this business hub
      final loadingStations = await _supabase
          .from('loading_stations')
          .select('id')
          .eq('business_hub_id', businessHubId);
      
      if (loadingStations.isEmpty) return 0;
      
      final loadingStationIds = loadingStations.map((ls) => ls['id']).toList();
      
      // Count riders in all loading stations
      final ridersResponse = await _supabase
          .from('riders')
          .select('id')
          .inFilter('loading_station_id', loadingStationIds)
          .count();
          
      return ridersResponse.count;
    } catch (e) {
      return 0;
    }
  }

  // Get business hub statistics
  Future<Map<String, dynamic>> getBusinessHubStats(String businessHubId) async {
    try {
      // Get loading stations count
      final loadingStationsResponse = await _supabase
          .from('loading_stations')
          .select('id')
          .eq('business_hub_id', businessHubId)
          .count();

      // Get merchants count (merchants within the territory)
      final merchantsResponse = await _supabase
          .from('merchants')
          .select('id')
          .count();

      // Get total orders and revenue
      final ordersResponse = await _supabase
          .from('orders')
          .select('total_amount, delivery_fee, status')
          .eq('business_hub_id', businessHubId);

      // Calculate stats
      final totalOrders = ordersResponse.length;
      final completedOrders = ordersResponse.where((order) => order['status'] == 'delivered').length;
      final totalRevenue = ordersResponse
          .where((order) => order['status'] == 'delivered')
          .fold(0.0, (sum, order) => sum + (order['delivery_fee'] ?? 0.0) * 0.5); // 50% commission

      // Get commission data for the last 7 days
      final weekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
      final commissionsResponse = await _supabase
          .from('commissions')
          .select('business_hub_amount, created_at')
          .eq('business_hub_id', businessHubId)
          .gte('created_at', weekAgo)
          .order('created_at');

      return {
        'loadingStations': loadingStationsResponse.count,
        'merchants': merchantsResponse.count,
        'totalOrders': totalOrders,
        'completedOrders': completedOrders,
        'totalRevenue': totalRevenue,
        'weeklyCommissions': commissionsResponse,
        'completionRate': totalOrders > 0 ? (completedOrders / totalOrders * 100) : 0.0,
      };
    } catch (e) {
      throw Exception('Failed to get business hub statistics: $e');
    }
  }

  // Get loading stations for this business hub
  Future<List<Map<String, dynamic>>> getLoadingStations(String businessHubId) async {
    try {
      final response = await _supabase
          .from('loading_stations')
          .select('''
            *,
            users!loading_stations_user_id_fkey (
              full_name,
              email,
              phone_number
            )
          ''')
          .eq('business_hub_id', businessHubId)
          .order('created_at', ascending: false);

      return response;
    } catch (e) {
      throw Exception('Failed to get loading stations: $e');
    }
  }

  // Get merchants within territory using location data
  Future<List<Map<String, dynamic>>> getMerchantsInTerritory(String businessHubId) async {
    try {
      // First get the business hub location data
      final businessHub = await getCurrentBusinessHub();
      if (businessHub?.location == null) {
        // Fallback to all merchants if no location data
        return await _getAllMerchants();
      }

      // Get all merchants and filter by territory bounds
      final response = await _supabase
          .from('merchants')
          .select('''
            *,
            users!merchants_user_id_fkey (
              full_name,
              email,
              phone_number
            )
          ''')
          .eq('business_hub_id', businessHubId)
          .order('created_at', ascending: false);

      // Filter merchants based on location validation
      final filteredMerchants = response.where((merchant) {
        final merchantLocation = merchant['location'] as Map<String, dynamic>?;
        if (merchantLocation == null) return true; // Include merchants without location data

        final coordinates = merchantLocation['coordinates'] as Map<String, dynamic>?;
        if (coordinates == null) return true;

        final lat = (coordinates['lat'] as num?)?.toDouble();
        final lng = (coordinates['lng'] as num?)?.toDouble();
        if (lat == null || lng == null) return true;

        return isWithinTerritoryBounds(lat, lng, businessHub!.location!);
      }).toList();

      return filteredMerchants;
    } catch (e) {
      throw Exception('Failed to get merchants in territory: $e');
    }
  }

  // Fallback method to get all merchants
  Future<List<Map<String, dynamic>>> _getAllMerchants() async {
    final response = await _supabase
        .from('merchants')
        .select('''
          *,
          users!merchants_user_id_fkey (
            full_name,
            email,
            phone_number
          )
        ''')
        .order('created_at', ascending: false)
        .limit(20);

    return response;
  }

  // Get recent orders for this business hub
  Future<List<Map<String, dynamic>>> getRecentOrders(String businessHubId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select('''
            *,
            merchants!orders_merchant_id_fkey (
              business_name,
              users!merchants_user_id_fkey (
                full_name
              )
            ),
            riders!orders_rider_id_fkey (
              users!riders_user_id_fkey (
                full_name
              )
            )
          ''')
          .eq('business_hub_id', businessHubId)
          .order('created_at', ascending: false)
          .limit(10);

      return response;
    } catch (e) {
      throw Exception('Failed to get recent orders: $e');
    }
  }

  // Update business hub balance (for top-up functionality)
  Future<void> updateBalance(String businessHubId, double newBalance) async {
    try {
      await _supabase
          .from('business_hubs')
          .update({
            'current_balance': newBalance,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', businessHubId);
    } catch (e) {
      throw Exception('Failed to update balance: $e');
    }
  }

  // Create loading station (simplified)
  Future<String> createLoadingStation({
    required String businessHubId,
    required String name,
    required String area,
    required String address,
    required String managerEmail,
    required String managerPassword,
    required String managerName,
    String? managerPhone,
  }) async {
    try {
      // Create auth user for loading station manager
      final authResponse = await _supabase.auth.signUp(
        email: managerEmail,
        password: managerPassword,
      );

      if (authResponse.user == null) {
        throw Exception('Failed to create loading station manager account');
      }

      // Create user profile
      await _supabase.from('users').insert({
        'id': authResponse.user!.id,
        'email': managerEmail,
        'full_name': managerName,
        'phone_number': managerPhone,
        'role': 'loading_station',
        'created_at': DateTime.now().toIso8601String(),
      });

      // Generate LSCODE
      final lsCode = await _generateLSCode();

      // Create loading station
      final loadingStationResponse = await _supabase.from('loading_stations').insert({
        'user_id': authResponse.user!.id,
        'business_hub_id': businessHubId,
        'lscode': lsCode,
        'name': name,
        'area': area,
        'address': address,
        'status': 'pending',
        'commission_rate': 20.00,
        'created_at': DateTime.now().toIso8601String(),
      }).select().single();

      return loadingStationResponse['id'];
    } catch (e) {
      throw Exception('Failed to create loading station: $e');
    }
  }

  // Generate unique LSCODE
  Future<String> _generateLSCode() async {
    try {
      final response = await _supabase
          .from('loading_stations')
          .select('id')
          .count();

      final sequence = (response.count + 1).toString().padLeft(6, '0');
      return 'LSCODE$sequence';
    } catch (e) {
      throw Exception('Failed to generate LSCODE: $e');
    }
  }

  // Listen to real-time updates for business hub data
  Stream<Map<String, dynamic>?> watchBusinessHub(String businessHubId) {
    return _supabase
        .from('business_hubs')
        .stream(primaryKey: ['id'])
        .eq('id', businessHubId)
        .map((data) => data.isNotEmpty ? data.first : null);
  }
}