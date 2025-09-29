import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/order/order_model.dart';

class OrderRouteMapWidget extends ConsumerStatefulWidget {
  final OrderModel order;

  const OrderRouteMapWidget({
    super.key,
    required this.order,
  });

  @override
  ConsumerState<OrderRouteMapWidget> createState() => _OrderRouteMapWidgetState();
}

class _OrderRouteMapWidgetState extends ConsumerState<OrderRouteMapWidget> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  
  // Mock current location - will be near the order locations
  late LatLng _currentLocation;

  @override
  void initState() {
    super.initState();
    _currentLocation = _generateMockCurrentLocation();
    _createMarkersAndRoute();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  LatLng _generateMockCurrentLocation() {
    // Generate a realistic current location near the pickup location
    // This simulates the rider being in the general area
    final pickupLat = widget.order.pickupLat;
    final pickupLng = widget.order.pickupLng;
    
    // Add some random offset to make it look realistic (within 1km radius)
    final random = DateTime.now().millisecondsSinceEpoch % 1000 / 1000.0;
    final offsetLat = (random - 0.5) * 0.01; // ~1km offset
    final offsetLng = (random - 0.5) * 0.01;
    
    return LatLng(
      pickupLat + offsetLat,
      pickupLng + offsetLng,
    );
  }

  void _createMarkersAndRoute() {
    final Set<Marker> markers = {};
    final Set<Polyline> polylines = {};

    // Current location marker (rider)
    markers.add(
      Marker(
        markerId: const MarkerId('current_location'),
        position: _currentLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(
          title: 'Your Location',
          snippet: 'Current rider position',
        ),
      ),
    );

    // Pickup location marker
    markers.add(
      Marker(
        markerId: const MarkerId('pickup_location'),
        position: LatLng(widget.order.pickupLat, widget.order.pickupLng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(
          title: 'Pickup Location',
          snippet: widget.order.pickupAddress,
        ),
      ),
    );

    // Delivery location marker
    markers.add(
      Marker(
        markerId: const MarkerId('delivery_location'),
        position: LatLng(widget.order.deliveryLat, widget.order.deliveryLng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Delivery Location',
          snippet: widget.order.deliveryAddress,
        ),
      ),
    );

    // Create route lines
    // Route from current location to pickup
    polylines.add(
      Polyline(
        polylineId: const PolylineId('current_to_pickup'),
        points: [
          _currentLocation,
          LatLng(widget.order.pickupLat, widget.order.pickupLng),
        ],
        color: AppColors.info,
        width: 4,
        patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      ),
    );

    // Route from pickup to delivery
    polylines.add(
      Polyline(
        polylineId: const PolylineId('pickup_to_delivery'),
        points: [
          LatLng(widget.order.pickupLat, widget.order.pickupLng),
          LatLng(widget.order.deliveryLat, widget.order.deliveryLng),
        ],
        color: AppColors.success,
        width: 5,
      ),
    );

    setState(() {
      _markers = markers;
      _polylines = polylines;
    });
  }

  void _fitMarkersInView() {
    if (_mapController == null) return;

    // Calculate bounds to include all markers
    double minLat = _currentLocation.latitude;
    double maxLat = _currentLocation.latitude;
    double minLng = _currentLocation.longitude;
    double maxLng = _currentLocation.longitude;

    // Include pickup location
    minLat = minLat < widget.order.pickupLat ? minLat : widget.order.pickupLat;
    maxLat = maxLat > widget.order.pickupLat ? maxLat : widget.order.pickupLat;
    minLng = minLng < widget.order.pickupLng ? minLng : widget.order.pickupLng;
    maxLng = maxLng > widget.order.pickupLng ? maxLng : widget.order.pickupLng;

    // Include delivery location
    minLat = minLat < widget.order.deliveryLat ? minLat : widget.order.deliveryLat;
    maxLat = maxLat > widget.order.deliveryLat ? maxLat : widget.order.deliveryLat;
    minLng = minLng < widget.order.deliveryLng ? minLng : widget.order.deliveryLng;
    maxLng = maxLng > widget.order.deliveryLng ? maxLng : widget.order.deliveryLng;

    // Add padding
    const padding = 0.005; // Roughly 500m
    final bounds = LatLngBounds(
      southwest: LatLng(minLat - padding, minLng - padding),
      northeast: LatLng(maxLat + padding, maxLng + padding),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 80.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(0), // No border radius for full screen
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Google Map
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              // Fit all markers in view after a short delay
              Future.delayed(const Duration(milliseconds: 500), () {
                _fitMarkersInView();
              });
            },
            initialCameraPosition: CameraPosition(
              target: LatLng(widget.order.pickupLat, widget.order.pickupLng),
              zoom: 14.0,
            ),
            markers: _markers,
            polylines: _polylines,
            mapType: MapType.normal,
            zoomControlsEnabled: false,
            myLocationButtonEnabled: false,
            compassEnabled: false,
            mapToolbarEnabled: false,
          ),


          // Legend - Top Right
          Positioned(
            top: 16.h,
            right: 16.w,
            child: _buildCompactLegend(),
          ),

          // Recenter Button - Bottom Right
          Positioned(
            bottom: 16.h,
            right: 16.w,
            child: _buildRecenterButton(),
          ),
        ],
      ),
    );
  }


  Widget _buildCompactLegend() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(6.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 4.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCompactLegendItem('You', Colors.blue),
          SizedBox(width: 8.w),
          _buildCompactLegendItem('Pickup', Colors.orange),
          SizedBox(width: 8.w),
          _buildCompactLegendItem('Drop', Colors.green),
        ],
      ),
    );
  }

  Widget _buildCompactLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.w,
          height: 8.h,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 9.sp,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildRecenterButton() {
    return GestureDetector(
      onTap: _fitMarkersInView,
      child: Container(
        width: 40.w,
        height: 40.h,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 6.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Icon(
          Icons.center_focus_strong,
          color: AppColors.riderPrimary,
          size: 20.sp,
        ),
      ),
    );
  }

  double _calculateDistance(double lat1, double lng1, double lat2, double lng2) {
    // Simple distance calculation using Haversine formula (approximate)
    const double earthRadius = 6371; // Earth's radius in km
    
    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLng = _degreesToRadians(lng2 - lng1);
    
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degreesToRadians(lat1)) * cos(_degreesToRadians(lat2)) *
        sin(dLng / 2) * sin(dLng / 2);
    
    final double c = 2 * asin(sqrt(a));
    
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (pi / 180);
  }
}