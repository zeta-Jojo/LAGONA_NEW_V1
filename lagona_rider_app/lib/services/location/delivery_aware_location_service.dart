import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../../core/constants/location_constants.dart';
import '../../models/order/order_model.dart';
import 'location_service.dart';

enum DeliveryState {
  idle,           // Waiting for orders
  onDelivery,     // Actively delivering
  nearPickup,     // Near pickup location  
  nearDelivery,   // Near delivery location
}

class DeliveryAwareLocationService {
  static DeliveryAwareLocationService? _instance;
  static DeliveryAwareLocationService get instance => 
      _instance ??= DeliveryAwareLocationService._();
  
  DeliveryAwareLocationService._();

  DeliveryState _currentDeliveryState = DeliveryState.idle;
  OrderModel? _activeOrder;
  Timer? _stateCheckTimer;
  
  DeliveryState get currentDeliveryState => _currentDeliveryState;
  OrderModel? get activeOrder => _activeOrder;
  
  // Start delivery tracking for an order
  Future<void> startDeliveryTracking(OrderModel order) async {
    _activeOrder = order;
    await _updateDeliveryState();
    _startStateMonitoring();
  }
  
  // Stop delivery tracking
  Future<void> stopDeliveryTracking() async {
    _activeOrder = null;
    _currentDeliveryState = DeliveryState.idle;
    _stateCheckTimer?.cancel();
  }
  
  // Update delivery state based on current location and active order
  Future<void> _updateDeliveryState() async {
    if (_activeOrder == null) {
      _currentDeliveryState = DeliveryState.idle;
      return;
    }
    
    final locationResult = LocationService.instance.currentLocationResult;
    final position = locationResult.position;
    if (position == null) {
      return;
    }
    
    final distanceToPickup = LocationService.instance.calculateDistance(
      position.latitude,
      position.longitude,
      _activeOrder!.pickupLat,
      _activeOrder!.pickupLng,
    );
    
    final distanceToDelivery = LocationService.instance.calculateDistance(
      position.latitude,
      position.longitude,
      _activeOrder!.deliveryLat,
      _activeOrder!.deliveryLng,
    );
    
    DeliveryState newState;
    
    if (distanceToPickup <= LocationConstants.pickupProximityRadius) {
      newState = DeliveryState.nearPickup;
    } else if (distanceToDelivery <= LocationConstants.deliveryProximityRadius) {
      newState = DeliveryState.nearDelivery;
    } else {
      newState = DeliveryState.onDelivery;
    }
    
    _currentDeliveryState = newState;
  }
  
  // Start monitoring delivery state changes
  void _startStateMonitoring() {
    _stateCheckTimer?.cancel();
    _stateCheckTimer = Timer.periodic(
      const Duration(seconds: 5), // Check every 5 seconds
      (_) => _updateDeliveryState(),
    );
  }
  
  // Get estimated time of arrival to pickup/delivery
  Duration? getEstimatedTimeOfArrival() {
    if (_activeOrder == null) return null;
    
    final locationResult = LocationService.instance.currentLocationResult;
    final position = locationResult.position;
    if (position == null) return null;
    
    double targetDistance;
    
    if (_currentDeliveryState == DeliveryState.nearPickup || 
        _currentDeliveryState == DeliveryState.onDelivery) {
      // Distance to pickup if not collected yet, otherwise to delivery
      targetDistance = LocationService.instance.calculateDistance(
        position.latitude,
        position.longitude,
        _activeOrder!.pickupLat,
        _activeOrder!.pickupLng,
      );
    } else {
      // Distance to delivery
      targetDistance = LocationService.instance.calculateDistance(
        position.latitude,
        position.longitude,
        _activeOrder!.deliveryLat,
        _activeOrder!.deliveryLng,
      );
    }
    
    // Estimate time based on average speed (assuming 25 km/h in city)
    final averageSpeedKmH = 25.0;
    final averageSpeedMs = averageSpeedKmH * 1000 / 3600; // m/s
    final estimatedSeconds = (targetDistance / averageSpeedMs).round();
    
    return Duration(seconds: estimatedSeconds);
  }
  
  // Get delivery progress (0.0 to 1.0)
  double getDeliveryProgress() {
    if (_activeOrder == null) return 0.0;
    
    final locationResult = LocationService.instance.currentLocationResult;
    final position = locationResult.position;
    if (position == null) return 0.0;
    
    final totalDistance = LocationService.instance.calculateDistance(
      _activeOrder!.pickupLat,
      _activeOrder!.pickupLng,
      _activeOrder!.deliveryLat,
      _activeOrder!.deliveryLng,
    );
    
    if (totalDistance == 0) return 1.0;
    
    final currentDistanceToDelivery = LocationService.instance.calculateDistance(
      position.latitude,
      position.longitude,
      _activeOrder!.deliveryLat,
      _activeOrder!.deliveryLng,
    );
    
    final progress = 1.0 - (currentDistanceToDelivery / totalDistance);
    return progress.clamp(0.0, 1.0);
  }
  
  // Check if rider is stationary (for battery optimization)
  bool isRiderStationary() {
    final locationResult = LocationService.instance.currentLocationResult;
    final position = locationResult.position;
    if (position == null) return true;
    
    // Consider stationary if speed is very low (< 1 m/s)
    return (position.speed < 1.0);
  }
  
  // Get location update frequency recommendation
  Duration getOptimalUpdateInterval() {
    switch (_currentDeliveryState) {
      case DeliveryState.idle:
        return const Duration(seconds: 30); // Every 30 seconds when idle
      case DeliveryState.onDelivery:
        return const Duration(seconds: 5); // Every 5 seconds during delivery
      case DeliveryState.nearPickup:
      case DeliveryState.nearDelivery:
        return const Duration(seconds: 2); // Every 2 seconds when near critical points
    }
  }
  
  void dispose() {
    _stateCheckTimer?.cancel();
  }
  
  // Get battery optimization info
  Map<String, dynamic> getBatteryOptimizationInfo() {
    return {
      'deliveryState': _currentDeliveryState.toString(),
      'updateInterval': getOptimalUpdateInterval().inSeconds,
      'hasActiveOrder': _activeOrder != null,
      'isStationary': isRiderStationary(),
    };
  }
}