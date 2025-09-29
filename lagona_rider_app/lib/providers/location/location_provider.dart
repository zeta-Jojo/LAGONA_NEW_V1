import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../services/location/location_service.dart';
import '../../core/constants/location_constants.dart';

// Location Provider - manages current location state
final locationProvider = StreamProvider.autoDispose<LocationResult>((ref) {
  final locationService = LocationService.instance;
  
  // Initialize location service when provider is first used
  locationService.initialize();
  
  // Clean up when provider is disposed
  ref.onDispose(() {
    // Don't dispose the service completely as it might be used elsewhere
    // locationService.dispose();
  });
  
  return locationService.locationStream;
});

// Current Position Provider - provides the current position or null
final currentPositionProvider = Provider.autoDispose<Position?>((ref) {
  final locationAsync = ref.watch(locationProvider);
  
  return locationAsync.when(
    data: (locationResult) => locationResult.position,
    loading: () => null,
    error: (error, stack) => null,
  );
});

// Current LatLng Provider - provides current location as LatLng for Google Maps
final currentLatLngProvider = Provider.autoDispose<LatLng?>((ref) {
  final position = ref.watch(currentPositionProvider);
  
  if (position != null) {
    return LatLng(position.latitude, position.longitude);
  }
  
  return null;
});

// Location Status Provider - provides the current location service status
final locationStatusProvider = Provider.autoDispose<LocationServiceStatus>((ref) {
  final locationAsync = ref.watch(locationProvider);
  
  return locationAsync.when(
    data: (locationResult) => locationResult.status,
    loading: () => LocationServiceStatus.loading,
    error: (error, stack) => LocationServiceStatus.error,
  );
});

// Location Error Provider - provides error message if any
final locationErrorProvider = Provider.autoDispose<String?>((ref) {
  final locationAsync = ref.watch(locationProvider);
  
  return locationAsync.when(
    data: (locationResult) => locationResult.error,
    loading: () => null,
    error: (error, stack) => error.toString(),
  );
});

// Has Location Permission Provider - checks if location is available
final hasLocationProvider = Provider.autoDispose<bool>((ref) {
  final status = ref.watch(locationStatusProvider);
  return status == LocationServiceStatus.granted;
});

// Location with fallback Provider - provides current location or default fallback
final locationWithFallbackProvider = Provider.autoDispose<LatLng>((ref) {
  final currentLocation = ref.watch(currentLatLngProvider);
  
  if (currentLocation != null) {
    return currentLocation;
  }
  
  // Return default location (Cebu City) if no current location
  return const LatLng(
    LocationConstants.defaultLatitude,
    LocationConstants.defaultLongitude,
  );
});

// Location Service Provider - provides access to location service methods
final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService.instance;
});

// Distance Calculator Provider - provides distance calculation functionality
final distanceCalculatorProvider = Provider.autoDispose.family<double?, ({double lat, double lon})>((ref, target) {
  final currentPosition = ref.watch(currentPositionProvider);
  
  if (currentPosition == null) return null;
  
  return LocationService.instance.calculateDistance(
    currentPosition.latitude,
    currentPosition.longitude,
    target.lat,
    target.lon,
  );
});

// Proximity Provider - checks if rider is near a specific location
final proximityProvider = Provider.autoDispose.family<bool, ({double lat, double lon, double radius})>((ref, params) {
  final currentPosition = ref.watch(currentPositionProvider);
  
  if (currentPosition == null) return false;
  
  return LocationService.instance.isNearLocation(
    targetLat: params.lat,
    targetLon: params.lon,
    radiusInMeters: params.radius,
  );
});

// Location Actions Provider - provides methods to control location service
final locationActionsProvider = Provider.autoDispose<LocationActions>((ref) {
  return LocationActions(ref);
});

class LocationActions {
  final Ref ref;
  
  LocationActions(this.ref);
  
  // Request current location once
  Future<LocationResult> getCurrentLocation() async {
    return await LocationService.instance.getCurrentPosition();
  }
  
  // Restart location service
  Future<void> restartLocationService() async {
    await LocationService.instance.restart();
  }
  
  // Open location settings
  Future<void> openLocationSettings() async {
    await LocationService.instance.openLocationSettings();
  }
  
  // Open app settings
  Future<void> openAppSettings() async {
    await LocationService.instance.openAppSettings();
  }
  
  // Check if location is near delivery address
  bool isNearDelivery({
    required double lat,
    required double lon,
  }) {
    return ref.read(proximityProvider((
      lat: lat,
      lon: lon,
      radius: LocationConstants.deliveryProximityRadius,
    )));
  }
  
  // Check if location is near pickup address
  bool isNearPickup({
    required double lat,
    required double lon,
  }) {
    return ref.read(proximityProvider((
      lat: lat,
      lon: lon,
      radius: LocationConstants.pickupProximityRadius,
    )));
  }
  
  // Get distance to target location
  double? getDistanceTo({
    required double lat,
    required double lon,
  }) {
    return ref.read(distanceCalculatorProvider((lat: lat, lon: lon)));
  }
}

// UI Helper provider for location-dependent widgets
final locationUiStateProvider = Provider.autoDispose<LocationUiState>((ref) {
  final status = ref.watch(locationStatusProvider);
  final hasLocation = ref.watch(hasLocationProvider);
  final error = ref.watch(locationErrorProvider);
  final currentLocation = ref.watch(currentLatLngProvider);
  
  return LocationUiState(
    status: status,
    hasLocation: hasLocation,
    error: error,
    currentLocation: currentLocation,
    showLocationButton: hasLocation,
    showPermissionRequest: status == LocationServiceStatus.denied,
    showLocationSettings: status == LocationServiceStatus.disabled,
    showError: status == LocationServiceStatus.error && error != null,
  );
});

class LocationUiState {
  final LocationServiceStatus status;
  final bool hasLocation;
  final String? error;
  final LatLng? currentLocation;
  final bool showLocationButton;
  final bool showPermissionRequest;
  final bool showLocationSettings;
  final bool showError;
  
  const LocationUiState({
    required this.status,
    required this.hasLocation,
    this.error,
    this.currentLocation,
    required this.showLocationButton,
    required this.showPermissionRequest,
    required this.showLocationSettings,
    required this.showError,
  });
  
  bool get isLoading => status == LocationServiceStatus.loading;
  bool get isGranted => status == LocationServiceStatus.granted;
  bool get isDenied => status == LocationServiceStatus.denied;
  bool get isDisabled => status == LocationServiceStatus.disabled;
  bool get hasError => status == LocationServiceStatus.error;
}