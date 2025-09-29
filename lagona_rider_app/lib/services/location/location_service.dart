import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../../core/constants/location_constants.dart';

enum LocationServiceStatus {
  disabled,
  denied,
  granted,
  loading,
  error
}

class LocationResult {
  final Position? position;
  final LocationServiceStatus status;
  final String? error;

  const LocationResult({
    this.position,
    required this.status,
    this.error,
  });

  bool get hasLocation => position != null;
  
  LocationResult copyWith({
    Position? position,
    LocationServiceStatus? status,
    String? error,
  }) {
    return LocationResult(
      position: position ?? this.position,
      status: status ?? this.status,
      error: error ?? this.error,
    );
  }
}

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();
  
  LocationService._();

  StreamController<LocationResult>? _locationStreamController;
  StreamSubscription<Position>? _positionStreamSubscription;
  LocationResult _currentLocationResult = const LocationResult(status: LocationServiceStatus.loading);
  
  // Get current location result
  LocationResult get currentLocationResult => _currentLocationResult;
  
  // Stream of location updates
  Stream<LocationResult> get locationStream {
    _locationStreamController ??= StreamController<LocationResult>.broadcast();
    return _locationStreamController!.stream;
  }
  
  // Initialize location service and start listening
  Future<void> initialize() async {
    await _requestLocationPermission();
    await _startLocationStream();
  }
  
  // Request location permissions
  Future<bool> _requestLocationPermission() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _updateLocationResult(const LocationResult(
          status: LocationServiceStatus.disabled,
          error: LocationConstants.locationServiceDisabledMessage,
        ));
        return false;
      }

      // Check current permission status
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        // Request permission
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _updateLocationResult(const LocationResult(
            status: LocationServiceStatus.denied,
            error: LocationConstants.locationPermissionDeniedMessage,
          ));
          return false;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _updateLocationResult(const LocationResult(
          status: LocationServiceStatus.denied,
          error: 'Location permission is permanently denied. Please enable it in app settings.',
        ));
        return false;
      }
      
      return true;
    } catch (e) {
      _updateLocationResult(LocationResult(
        status: LocationServiceStatus.error,
        error: 'Permission error: ${e.toString()}',
      ));
      return false;
    }
  }
  
  // Start listening to location updates
  Future<void> _startLocationStream() async {
    try {
      if (!await _requestLocationPermission()) {
        return;
      }

      _updateLocationResult(const LocationResult(status: LocationServiceStatus.loading));
      
      final LocationSettings locationSettings = LocationSettings(
        accuracy: LocationConstants.riderLocationAccuracy,
        distanceFilter: LocationConstants.distanceFilterMeters,
      );
      
      _positionStreamSubscription?.cancel();
      _positionStreamSubscription = Geolocator.getPositionStream(
        locationSettings: locationSettings,
      ).listen(
        _onLocationUpdate,
        onError: _onLocationError,
      );
      
    } catch (e) {
      _updateLocationResult(LocationResult(
        status: LocationServiceStatus.error,
        error: 'Failed to start location stream: ${e.toString()}',
      ));
    }
  }
  
  // Handle location updates
  void _onLocationUpdate(Position position) {
    _updateLocationResult(LocationResult(
      position: position,
      status: LocationServiceStatus.granted,
    ));
  }
  
  // Handle location errors
  void _onLocationError(dynamic error) {
    _updateLocationResult(LocationResult(
      status: LocationServiceStatus.error,
      error: 'Location error: ${error.toString()}',
    ));
  }
  
  // Update location result and notify listeners
  void _updateLocationResult(LocationResult result) {
    _currentLocationResult = result;
    _locationStreamController?.add(result);
  }
  
  // Get current position once (for initial load)
  Future<LocationResult> getCurrentPosition() async {
    try {
      if (!await _requestLocationPermission()) {
        return _currentLocationResult;
      }
      
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationConstants.riderLocationAccuracy,
      ).timeout(
        const Duration(seconds: LocationConstants.locationTimeoutSeconds),
      );
      
      final result = LocationResult(
        position: position,
        status: LocationServiceStatus.granted,
      );
      
      _updateLocationResult(result);
      return result;
      
    } on TimeoutException {
      final result = LocationResult(
        status: LocationServiceStatus.error,
        error: LocationConstants.locationTimeoutMessage,
      );
      _updateLocationResult(result);
      return result;
    } catch (e) {
      final result = LocationResult(
        status: LocationServiceStatus.error,
        error: 'Failed to get location: ${e.toString()}',
      );
      _updateLocationResult(result);
      return result;
    }
  }
  
  // Calculate distance between two points
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }
  
  // Check if rider is near a specific location
  bool isNearLocation({
    required double targetLat,
    required double targetLon,
    required double radiusInMeters,
  }) {
    final position = _currentLocationResult.position;
    if (position == null) return false;
    
    final distance = calculateDistance(
      position.latitude,
      position.longitude,
      targetLat,
      targetLon,
    );
    
    return distance <= radiusInMeters;
  }
  
  // Open device location settings
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
  
  // Open app settings for permissions
  Future<void> openAppSettings() async {
    await openAppSettings();
  }
  
  // Restart location service
  Future<void> restart() async {
    await stop();
    await initialize();
  }
  
  // Stop location service
  Future<void> stop() async {
    await _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    _updateLocationResult(const LocationResult(status: LocationServiceStatus.disabled));
  }
  
  // Dispose resources
  void dispose() {
    _positionStreamSubscription?.cancel();
    _locationStreamController?.close();
    _locationStreamController = null;
  }
  
  // Get default location (fallback)
  Position get defaultPosition => Position(
    latitude: LocationConstants.defaultLatitude,
    longitude: LocationConstants.defaultLongitude,
    timestamp: DateTime.now(),
    accuracy: 0.0,
    altitude: 0.0,
    altitudeAccuracy: 0.0,
    heading: 0.0,
    headingAccuracy: 0.0,
    speed: 0.0,
    speedAccuracy: 0.0,
  );
}