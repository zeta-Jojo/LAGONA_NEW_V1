import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../shared/models/location_data.dart';

part 'territory_radius_service.g.dart';

/// Service for fetching territory radius options from database
class TerritoryRadiusService {
  final SupabaseClient _supabase;

  TerritoryRadiusService(this._supabase);

  /// Fetch all active radius options ordered by sort_order
  Future<List<TerritoryRadiusOption>> getActiveRadiusOptions() async {
    try {
      print('🔄 [RADIUS_SERVICE] Fetching active radius options from database...');

      // Add timeout to prevent hanging
      final response = await _supabase
          .from('territory_radius_options')
          .select()
          .eq('is_active', true)
          .order('sort_order')
          .timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              print('⏱️ [RADIUS_SERVICE] Database timeout - using fallback options');
              throw Exception('Database timeout');
            },
          );

      print('✅ [RADIUS_SERVICE] Database response: ${response.length} rows');

      // Validate response is not empty
      if (response.isEmpty) {
        print('⚠️ [RADIUS_SERVICE] No radius options in database - using fallback');
        return _getDefaultRadiusOptions();
      }

      final options = response
          .map<TerritoryRadiusOption>((json) => TerritoryRadiusOption.fromJson(json))
          .toList();

      print('✅ [RADIUS_SERVICE] Successfully loaded ${options.length} radius options from database:');
      for (final option in options) {
        print('   - ${option.displayName} (${option.radiusKm}km) ${option.isDefault ? "[DEFAULT]" : ""}');
      }

      // Ensure we have at least one option
      if (options.isEmpty) {
        print('⚠️ [RADIUS_SERVICE] Parsed options list is empty - using fallback');
        return _getDefaultRadiusOptions();
      }

      return options;
    } catch (e, stackTrace) {
      print('❌ [RADIUS_SERVICE] Error fetching radius options: $e');
      print('❌ [RADIUS_SERVICE] Error type: ${e.runtimeType}');

      // Log first few lines of stack trace for debugging
      final stackLines = stackTrace.toString().split('\n').take(5).join('\n');
      print('❌ [RADIUS_SERVICE] Stack trace (top 5 lines):\n$stackLines');

      // Always return fallback options on any error
      final fallbackOptions = _getDefaultRadiusOptions();
      print('✅ [RADIUS_SERVICE] Returning ${fallbackOptions.length} fallback options to ensure functionality');
      return fallbackOptions;
    }
  }

  /// Get the default radius option
  Future<TerritoryRadiusOption?> getDefaultRadiusOption() async {
    try {
      print('🔄 [RADIUS_SERVICE] Fetching default radius option...');
      final response = await _supabase
          .from('territory_radius_options')
          .select()
          .eq('is_default', true)
          .eq('is_active', true)
          .maybeSingle();

      if (response != null) {
        final defaultOption = TerritoryRadiusOption.fromJson(response);
        print('✅ [RADIUS_SERVICE] Found default option: ${defaultOption.displayName}');
        return defaultOption;
      } else {
        print('⚠️ [RADIUS_SERVICE] No default option found in database');
      }
    } catch (e, stackTrace) {
      print('❌ [RADIUS_SERVICE] Error fetching default option: $e');
      print('❌ [RADIUS_SERVICE] Stack trace: $stackTrace');
    }

    // Fallback to 5km default
    final fallbackOption = _getDefaultRadiusOptions().firstWhere(
      (option) => option.radiusKm == 5.0,
      orElse: () => _getDefaultRadiusOptions().first,
    );
    print('🔄 [RADIUS_SERVICE] Using fallback default: ${fallbackOption.displayName}');
    return fallbackOption;
  }

  /// Fallback radius options if database is unavailable (matches database schema)
  List<TerritoryRadiusOption> _getDefaultRadiusOptions() {
    print('📦 [RADIUS_SERVICE] Creating fallback radius options...');
    return [
      const TerritoryRadiusOption(
        id: 'fallback-2km',
        radiusKm: 2.0,
        displayName: '2km',
        description: 'Small coverage area for dense urban zones',
        isDefault: false,
        isActive: true,
        sortOrder: 1,
      ),
      const TerritoryRadiusOption(
        id: 'fallback-5km',
        radiusKm: 5.0,
        displayName: '5km',
        description: 'Standard coverage area for most municipalities',
        isDefault: true,
        isActive: true,
        sortOrder: 2,
      ),
      const TerritoryRadiusOption(
        id: 'fallback-10km',
        radiusKm: 10.0,
        displayName: '10km',
        description: 'Extended coverage area for larger cities',
        isDefault: false,
        isActive: true,
        sortOrder: 3,
      ),
      const TerritoryRadiusOption(
        id: 'fallback-15km',
        radiusKm: 15.0,
        displayName: '15km',
        description: 'Wide coverage area for rural or provincial hubs',
        isDefault: false,
        isActive: true,
        sortOrder: 4,
      ),
      const TerritoryRadiusOption(
        id: 'fallback-20km',
        radiusKm: 20.0,
        displayName: '20km',
        description: 'Maximum coverage area for special cases',
        isDefault: false,
        isActive: true,
        sortOrder: 5,
      ),
    ];
  }
}

/// Provider for TerritoryRadiusService
@riverpod
TerritoryRadiusService territoryRadiusService(Ref ref) {
  return TerritoryRadiusService(Supabase.instance.client);
}

/// Provider for active radius options
@riverpod
Future<List<TerritoryRadiusOption>> activeRadiusOptions(Ref ref) async {
  final service = ref.watch(territoryRadiusServiceProvider);
  return await service.getActiveRadiusOptions();
}

/// Provider for default radius option
@riverpod
Future<TerritoryRadiusOption?> defaultRadiusOption(Ref ref) async {
  final service = ref.watch(territoryRadiusServiceProvider);
  return await service.getDefaultRadiusOption();
}