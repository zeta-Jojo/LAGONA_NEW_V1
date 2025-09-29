import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/location_constants.dart';
import '../models/order/order_model.dart';
import '../providers/location/location_provider.dart';
import '../services/location/location_service.dart';

class EnhancedOrdersMapView extends ConsumerStatefulWidget {
  final List<OrderModel> orders;
  final Function(String orderId) onOrderTap;
  final Function(String orderId) onAcceptOrder;
  final Function(String orderId) onDeclineOrder;

  const EnhancedOrdersMapView({
    super.key,
    required this.orders,
    required this.onOrderTap,
    required this.onAcceptOrder,
    required this.onDeclineOrder,
  });

  @override
  ConsumerState<EnhancedOrdersMapView> createState() => _EnhancedOrdersMapViewState();
}

class _EnhancedOrdersMapViewState extends ConsumerState<EnhancedOrdersMapView>
    with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};
  OrderModel? _selectedOrder;
  late AnimationController _markerAnimationController;
  
  @override
  void initState() {
    super.initState();
    _markerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _createMarkers();
  }

  @override
  void dispose() {
    _markerAnimationController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(EnhancedOrdersMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.orders != widget.orders) {
      _createMarkers();
    }
  }

  void _createMarkers() {
    final Set<Marker> markers = {};
    final Set<Circle> circles = {};
    
    // Get current location from provider
    final currentLocation = ref.read(currentLatLngProvider);
    final currentPosition = ref.read(currentPositionProvider);
    
    // Add rider location marker with enhanced styling
    if (currentLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('rider_location'),
          position: currentLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(
            title: '🚴 Your Location',
            snippet: 'Tap to recenter map',
          ),
          onTap: () => _animateToLocation(currentLocation, zoom: LocationConstants.trackingMapZoom),
        ),
      );
      
      // Add accuracy circle with enhanced styling
      if (currentPosition != null) {
        circles.add(
          Circle(
            circleId: const CircleId('accuracy_circle'),
            center: currentLocation,
            radius: currentPosition.accuracy.clamp(10.0, 100.0),
            fillColor: AppColors.riderPrimary.withValues(alpha: 0.15),
            strokeColor: AppColors.riderPrimary.withValues(alpha: 0.4),
            strokeWidth: 2,
          ),
        );
      }
    }
    
    // Add order markers with enhanced clustering and styling
    for (final order in widget.orders) {
      final pickupPosition = LatLng(order.pickupLat, order.pickupLng);
      final deliveryPosition = LatLng(order.deliveryLat, order.deliveryLng);
      
      // Enhanced marker styling based on order properties
      double hue;
      String emoji;
      if (order.isPriority) {
        hue = BitmapDescriptor.hueOrange;
        emoji = '⭐';
      } else if (order.riderCommission >= 25) {
        hue = BitmapDescriptor.hueGreen;
        emoji = '💰';
      } else if (order.distance <= 1.0) {
        hue = BitmapDescriptor.hueViolet;
        emoji = '📍';
      } else {
        hue = BitmapDescriptor.hueRed;
        emoji = '📦';
      }
      
      // Pickup marker
      markers.add(
        Marker(
          markerId: MarkerId('pickup_${order.id}'),
          position: pickupPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(hue),
          infoWindow: InfoWindow(
            title: '$emoji PHP ${order.riderCommission.toStringAsFixed(0)} • ${order.customerName}',
            snippet: '📍 Pickup • ${order.distance.toStringAsFixed(1)} km • Tap for details',
          ),
          onTap: () => _onMarkerTap(order),
        ),
      );
      
      // Delivery marker (smaller, different style)
      markers.add(
        Marker(
          markerId: MarkerId('delivery_${order.id}'),
          position: deliveryPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: '🏠 Delivery Location',
            snippet: order.deliveryAddress,
          ),
          alpha: 0.7, // Semi-transparent to distinguish from pickup
        ),
      );
      
      // Connect pickup and delivery with a polyline (visual enhancement)
      // Note: For polylines, you'd need to add them to the map separately
    }
    
    if (mounted) {
      setState(() {
        _markers = markers;
        _circles = circles;
      });
      
      // Animate markers
      _markerAnimationController.forward();
    }
  }

  void _onMarkerTap(OrderModel order) {
    setState(() {
      _selectedOrder = order;
    });
    
    // Animate to the order location
    _animateToLocation(
      LatLng(order.pickupLat, order.pickupLng),
      zoom: LocationConstants.trackingMapZoom,
    );
    
    // Show order details
    widget.onOrderTap(order.id);
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
    // Smart initial positioning
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitMapToShowContent();
    });
  }

  void _fitMapToShowContent() {
    if (_mapController == null) return;
    
    final currentLocation = ref.read(currentLatLngProvider);
    
    if (widget.orders.isEmpty) {
      // Just center on user location
      if (currentLocation != null) {
        _animateToLocation(currentLocation);
      }
      return;
    }
    
    // Calculate bounds to include user location and all orders
    double minLat = currentLocation?.latitude ?? widget.orders.first.pickupLat;
    double maxLat = currentLocation?.latitude ?? widget.orders.first.pickupLat;
    double minLng = currentLocation?.longitude ?? widget.orders.first.pickupLng;
    double maxLng = currentLocation?.longitude ?? widget.orders.first.pickupLng;
    
    // Include all order locations
    for (final order in widget.orders) {
      minLat = [minLat, order.pickupLat, order.deliveryLat].reduce((a, b) => a < b ? a : b);
      maxLat = [maxLat, order.pickupLat, order.deliveryLat].reduce((a, b) => a > b ? a : b);
      minLng = [minLng, order.pickupLng, order.deliveryLng].reduce((a, b) => a < b ? a : b);
      maxLng = [maxLng, order.pickupLng, order.deliveryLng].reduce((a, b) => a > b ? a : b);
    }
    
    // Add padding to bounds
    const padding = 0.01; // Roughly 1km
    minLat -= padding;
    maxLat += padding;
    minLng -= padding;
    maxLng += padding;
    
    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
    
    _mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100.0),
    );
  }

  void _animateToLocation(LatLng location, {double? zoom}) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: location,
          zoom: zoom ?? LocationConstants.defaultMapZoom,
        ),
      ),
    );
  }

  void recenterMap() {
    final currentLocation = ref.read(currentLatLngProvider);
    if (currentLocation != null) {
      _animateToLocation(currentLocation, zoom: LocationConstants.trackingMapZoom);
    }
  }

  void showAllOrders() {
    _fitMapToShowContent();
  }

  @override
  Widget build(BuildContext context) {
    // Watch for location updates and refresh markers
    ref.listen<AsyncValue<LocationResult>>(locationProvider, (previous, next) {
      next.whenData((locationResult) {
        if (locationResult.hasLocation) {
          _createMarkers();
        }
      });
    });
    
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          // Enhanced Google Map
          GoogleMap(
            onMapCreated: _onMapCreated,
            initialCameraPosition: CameraPosition(
              target: ref.read(locationWithFallbackProvider),
              zoom: LocationConstants.defaultMapZoom,
            ),
            markers: _markers,
            circles: _circles,
            myLocationEnabled: false, // We use custom marker
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: MapType.normal,
            style: _enhancedMapStyle,
            // Perfect gesture handling - no conflicts!
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            tiltGesturesEnabled: true,
            rotateGesturesEnabled: true,
            onCameraMove: (CameraPosition position) {
              // Optional: Handle camera moves for advanced features
            },
          ),
          
          // Enhanced Legend
          Positioned(
            bottom: 20.h,
            left: 16.w,
            child: _buildEnhancedLegend(),
          ),
          
          // Order Count Indicator
          if (widget.orders.isNotEmpty)
            Positioned(
              top: 16.h,
              left: 16.w,
              child: _buildOrderCountIndicator(),
            ),
          
          // Selected Order Info
          if (_selectedOrder != null)
            Positioned(
              top: 16.h,
              right: 16.w,
              child: _buildSelectedOrderInfo(),
            ),
        ],
      ),
    );
  }

  Widget _buildEnhancedLegend() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Order Types',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          _buildLegendItem(
            color: Colors.orange,
            label: '⭐ Priority',
            description: 'Urgent deliveries',
          ),
          _buildLegendItem(
            color: Colors.green,
            label: '💰 High Value',
            description: 'PHP 25+ commission',
          ),
          _buildLegendItem(
            color: Colors.purple,
            label: '📍 Nearby',
            description: '≤1km distance',
          ),
          _buildLegendItem(
            color: Colors.red,
            label: '📦 Regular',
            description: 'Standard orders',
          ),
          _buildLegendItem(
            color: Colors.blue,
            label: '🚴 You',
            description: 'Your location',
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required String description,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14.w,
            height: 14.h,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCountIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.riderPrimary,
        borderRadius: BorderRadius.circular(25.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.riderPrimary.withOpacity(0.3),
            blurRadius: 8.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.location_on,
            color: Colors.white,
            size: 20.sp,
          ),
          SizedBox(width: 8.w),
          Text(
            '${widget.orders.length} orders nearby',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedOrderInfo() {
    if (_selectedOrder == null) return const SizedBox.shrink();
    
    return Container(
      width: 200.w,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _selectedOrder!.customerName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedOrder = null),
                child: Icon(
                  Icons.close,
                  size: 18.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'PHP ${_selectedOrder!.riderCommission.toStringAsFixed(0)} • ${_selectedOrder!.distance.toStringAsFixed(1)}km',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.riderPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => widget.onAcceptOrder(_selectedOrder!.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    minimumSize: Size(0, 32.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                  child: Text(
                    'Accept',
                    style: TextStyle(fontSize: 12.sp),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => widget.onDeclineOrder(_selectedOrder!.id),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    minimumSize: Size(0, 32.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                  child: Text(
                    'Decline',
                    style: TextStyle(fontSize: 12.sp),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Enhanced map style for better visibility
  static const String _enhancedMapStyle = '''[
    {
      "featureType": "poi.business",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "poi.park",
      "elementType": "labels.text",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "transit",
      "stylers": [{"visibility": "simplified"}]
    },
    {
      "featureType": "road.local",
      "elementType": "labels.text",
      "stylers": [{"visibility": "simplified"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry.fill",
      "stylers": [{"color": "#4285f4"}]
    }
  ]''';
}