import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/territory/territory_service.dart';
import '../../models/business/business_hub_model.dart';

part 'territory_provider.g.dart';

/// Provider for the territory service
@riverpod
TerritoryService territoryService(TerritoryServiceRef ref) {
  return TerritoryService();
}

/// Provider for place autocomplete search
@riverpod
Future<List<PlaceAutocomplete>> searchPlaces(SearchPlacesRef ref, String query) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.searchPlaces(query);
}

/// Provider for comprehensive place search (all types)
@riverpod
Future<List<PlaceAutocomplete>> searchAllPlaces(SearchAllPlacesRef ref, String query) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.searchAllPlaces(query);
}

/// Provider for region search
@riverpod
Future<List<PlaceAutocomplete>> searchRegions(SearchRegionsRef ref, String query) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.searchRegions(query);
}

/// Provider for province search
@riverpod
Future<List<PlaceAutocomplete>> searchProvinces(SearchProvincesRef ref, String query) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.searchProvinces(query);
}

/// Provider for city search
@riverpod
Future<List<PlaceAutocomplete>> searchCities(SearchCitiesRef ref, String query) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.searchCities(query);
}

/// Provider for barangay search
@riverpod
Future<List<PlaceAutocomplete>> searchBarangays(SearchBarangaysRef ref, String query) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.searchBarangays(query);
}

/// Provider for zone and district search
@riverpod
Future<List<PlaceAutocomplete>> searchZonesAndDistricts(SearchZonesAndDistrictsRef ref, String query) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.searchZonesAndDistricts(query);
}

/// Provider for place details
@riverpod
Future<PlaceDetails?> placeDetails(PlaceDetailsRef ref, String placeId) async {
  final territoryService = ref.watch(territoryServiceProvider);
  return await territoryService.getPlaceDetails(placeId);
}

/// State provider for territory selection
@riverpod
class TerritorySelection extends _$TerritorySelection {
  @override
  TerritorySelectionState build() {
    return const TerritorySelectionState();
  }

  /// Set selected place from autocomplete or GPS
  void setSelectedPlace(PlaceDetails placeDetails, {bool fromCurrentLocation = false}) {
    state = state.copyWith(
      selectedPlace: placeDetails,
      municipality: placeDetails.municipality ?? placeDetails.name,
      province: placeDetails.province ?? '',
      coordinates: placeDetails.location,
    );

    if (fromCurrentLocation) {
      print('🎯 [TERRITORY_PROVIDER] Territory set from current GPS location');
      print('   - Most Specific: ${placeDetails.mostSpecificLocation}');
      print('   - Hierarchy: ${placeDetails.hierarchicalAddress}');
    }
  }

  /// Set location specifically from GPS coordinates with enhanced validation
  Future<void> setLocationFromGPS(PlaceDetails placeDetails) async {
    // Validate that the GPS location has sufficient detail for business hub registration
    if (placeDetails.municipality == null || placeDetails.municipality!.isEmpty) {
      state = state.copyWith(
        error: 'GPS location does not provide sufficient municipality information. Please use search to manually select your territory.',
        isLoading: false,
      );
      return;
    }

    if (placeDetails.province == null || placeDetails.province!.isEmpty) {
      state = state.copyWith(
        error: 'GPS location does not provide sufficient province information. Please use search to manually select your territory.',
        isLoading: false,
      );
      return;
    }

    // Set the place with GPS flag
    setSelectedPlace(placeDetails, fromCurrentLocation: true);

    print('📍 [GPS_TERRITORY] Successfully set territory from GPS:');
    print('   - Municipality: ${placeDetails.municipality}');
    print('   - Province: ${placeDetails.province}');
    print('   - Barangay: ${placeDetails.barangay ?? 'Not specified'}');
    print('   - Coordinates: ${placeDetails.location.latitude}, ${placeDetails.location.longitude}');
  }

  /// Set territory bounds (radius or polygon)
  void setTerritoryBounds(TerritoryBounds bounds) {
    state = state.copyWith(territoryBounds: bounds);
  }

  /// Set generated BHCODE
  void setBHCode(String bhcode) {
    state = state.copyWith(bhcode: bhcode);
  }

  /// Clear selection
  void clear() {
    state = const TerritorySelectionState();
  }

  /// Check if selection is complete
  bool get isComplete {
    return state.municipality != null &&
        state.province != null &&
        state.coordinates != null &&
        state.territoryBounds != null &&
        state.bhcode != null;
  }

  /// Get the complete territory selection data
  TerritorySelectionData? get completeSelection {
    if (!isComplete) return null;

    return TerritorySelectionData(
      municipality: state.municipality!,
      province: state.province!,
      coordinates: state.coordinates!,
      bounds: state.territoryBounds!,
      bhcode: state.bhcode!,
      region: state.selectedPlace?.region,
      barangay: state.selectedPlace?.barangay,
      zone: state.selectedPlace?.zone,
      district: state.selectedPlace?.district,
      hierarchicalAddress: state.selectedPlace?.hierarchicalAddress ??
          '${state.municipality}, ${state.province}, Philippines',
    );
  }
}

/// State class for territory selection
class TerritorySelectionState {
  final PlaceDetails? selectedPlace;
  final String? municipality;
  final String? province;
  final LatLng? coordinates;
  final TerritoryBounds? territoryBounds;
  final String? bhcode;
  final bool isLoading;
  final String? error;

  const TerritorySelectionState({
    this.selectedPlace,
    this.municipality,
    this.province,
    this.coordinates,
    this.territoryBounds,
    this.bhcode,
    this.isLoading = false,
    this.error,
  });

  TerritorySelectionState copyWith({
    PlaceDetails? selectedPlace,
    String? municipality,
    String? province,
    LatLng? coordinates,
    TerritoryBounds? territoryBounds,
    String? bhcode,
    bool? isLoading,
    String? error,
  }) {
    return TerritorySelectionState(
      selectedPlace: selectedPlace ?? this.selectedPlace,
      municipality: municipality ?? this.municipality,
      province: province ?? this.province,
      coordinates: coordinates ?? this.coordinates,
      territoryBounds: territoryBounds ?? this.territoryBounds,
      bhcode: bhcode ?? this.bhcode,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Model for complete territory selection data with hierarchical location info
class TerritorySelectionData {
  final String municipality;
  final String province;
  final LatLng coordinates;
  final TerritoryBounds bounds;
  final String bhcode;

  // Additional hierarchical location data
  final String? region;
  final String? barangay;
  final String? zone;
  final String? district;
  final String hierarchicalAddress;

  TerritorySelectionData({
    required this.municipality,
    required this.province,
    required this.coordinates,
    required this.bounds,
    required this.bhcode,
    this.region,
    this.barangay,
    this.zone,
    this.district,
    required this.hierarchicalAddress,
  });

  TerritorySelectionData copyWith({
    String? municipality,
    String? province,
    LatLng? coordinates,
    TerritoryBounds? bounds,
    String? bhcode,
    String? region,
    String? barangay,
    String? zone,
    String? district,
    String? hierarchicalAddress,
  }) {
    return TerritorySelectionData(
      municipality: municipality ?? this.municipality,
      province: province ?? this.province,
      coordinates: coordinates ?? this.coordinates,
      bounds: bounds ?? this.bounds,
      bhcode: bhcode ?? this.bhcode,
      region: region ?? this.region,
      barangay: barangay ?? this.barangay,
      zone: zone ?? this.zone,
      district: district ?? this.district,
      hierarchicalAddress: hierarchicalAddress ?? this.hierarchicalAddress,
    );
  }

  Map<String, dynamic> toJson() => {
        'municipality': municipality,
        'province': province,
        'region': region,
        'barangay': barangay,
        'zone': zone,
        'district': district,
        'hierarchical_address': hierarchicalAddress,
        'coordinates': {
          'lat': coordinates.latitude,
          'lng': coordinates.longitude,
        },
        'territory_boundaries': bounds.toJson(),
        'bhcode': bhcode,
      };
}