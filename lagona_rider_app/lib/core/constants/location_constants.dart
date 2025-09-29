import 'package:geolocator/geolocator.dart';

class LocationConstants {
  // Location update intervals
  static const int locationUpdateIntervalMs = 3000; // 3 seconds for active delivery
  static const int locationUpdateIntervalIdleMs = 10000; // 10 seconds when idle
  
  // Location accuracy settings
  static const LocationAccuracy riderLocationAccuracy = LocationAccuracy.high;
  static const int distanceFilterMeters = 5; // Only update if moved 5+ meters
  
  // Permission and service timeouts
  static const int permissionTimeoutSeconds = 10;
  static const int locationTimeoutSeconds = 15;
  
  // Default fallback location (Cebu City Center)
  static const double defaultLatitude = 10.3157;
  static const double defaultLongitude = 123.8854;
  
  // Location tracking settings for delivery
  static const double deliveryTrackingRadius = 50.0; // Track within 50 meters
  static const double pickupProximityRadius = 100.0; // Alert when near pickup
  static const double deliveryProximityRadius = 50.0; // Alert when near delivery
  
  // Map settings
  static const double defaultMapZoom = 15.0;
  static const double trackingMapZoom = 18.0;
  static const double overviewMapZoom = 12.0;
  
  // Location service settings
  static LocationSettings get androidLocationSettings => const LocationSettings(
    accuracy: riderLocationAccuracy,
    distanceFilter: distanceFilterMeters,
  );
  
  static LocationSettings get iosLocationSettings => const LocationSettings(
    accuracy: riderLocationAccuracy,
    distanceFilter: distanceFilterMeters,
  );
  
  // Error messages
  static const String locationPermissionDeniedMessage = 
      'Location permission is required to show your position and find nearby orders.';
  static const String locationServiceDisabledMessage = 
      'Please enable location services to continue using the delivery app.';
  static const String locationTimeoutMessage = 
      'Unable to get your location. Please check your GPS connection.';
}