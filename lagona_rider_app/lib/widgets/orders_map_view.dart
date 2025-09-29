import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/location_constants.dart';
import '../models/order/order_model.dart';
import '../providers/location/location_provider.dart';
import '../services/location/location_service.dart';

class OrdersMapView extends ConsumerStatefulWidget {
  final List<OrderModel> orders;
  final Function(String orderId) onOrderTap;
  final Function(String orderId) onAcceptOrder;
  final Function(String orderId) onDeclineOrder;

  const OrdersMapView({
    super.key,
    required this.orders,
    required this.onOrderTap,
    required this.onAcceptOrder,
    required this.onDeclineOrder,
  });

  @override
  ConsumerState<OrdersMapView> createState() => _OrdersMapViewState();
}

class _OrdersMapViewState extends ConsumerState<OrdersMapView> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};
  bool _isMapInteracting = false;

  @override
  void initState() {
    super.initState();
    _createMarkers();
  }

  @override
  void didUpdateWidget(OrdersMapView oldWidget) {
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
    
    // Add rider location marker with accuracy circle
    if (currentLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('rider_location'),
          position: currentLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(
            title: 'Your Location',
            snippet: 'You are here',
          ),
        ),
      );
      
      // Add accuracy circle if we have position data
      if (currentPosition != null) {
        circles.add(
          Circle(
            circleId: const CircleId('accuracy_circle'),
            center: currentLocation,
            radius: currentPosition.accuracy.clamp(5.0, 100.0), // Clamp between 5-100 meters
            fillColor: AppColors.riderPrimary.withOpacity(0.1),
            strokeColor: AppColors.riderPrimary.withOpacity(0.3),
            strokeWidth: 1,
          ),
        );
      }
    }
    
    // Add order markers
    for (final order in widget.orders) {
      final pickupPosition = LatLng(order.pickupLat, order.pickupLng);
      
      // Determine marker color based on order properties
      double hue;
      if (order.isPriority) {
        hue = BitmapDescriptor.hueOrange; // Priority orders
      } else if (order.riderCommission >= 20) {
        hue = BitmapDescriptor.hueGreen; // High-value orders
      } else {
        hue = BitmapDescriptor.hueRed; // Normal orders
      }
      
      markers.add(
        Marker(
          markerId: MarkerId('pickup_${order.id}'),
          position: pickupPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(hue),
          infoWindow: InfoWindow(
            title: 'PHP ${order.riderCommission.toStringAsFixed(0)} • ${order.customerName}',
            snippet: '${order.distance.toStringAsFixed(1)} km • Tap for details',
          ),
          onTap: () => _onMarkerTap(order),
        ),
      );
    }
    
    setState(() {
      _markers = markers;
      _circles = circles;
    });
  }

  void _onMarkerTap(OrderModel order) {
    // Show order preview bottom sheet
    _showOrderPreview(order);
  }

  void _showOrderPreview(OrderModel order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildOrderPreviewSheet(order),
    );
  }

  Widget _buildOrderPreviewSheet(OrderModel order) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.4,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10.r,
            offset: Offset(0, -2.h),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              color: AppColors.grey300,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      if (order.isPriority) ...[
                        Icon(
                          Icons.star,
                          color: AppColors.warning,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                      ],
                      Expanded(
                        child: Text(
                          order.orderNumber,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: AppColors.riderPrimary,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          'PHP ${order.riderCommission.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 16.h),
                  
                  // Customer info
                  Row(
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.h,
                        decoration: BoxDecoration(
                          color: AppColors.riderPrimary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person,
                          color: AppColors.riderPrimary,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.customerName,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${order.distance.toStringAsFixed(1)} km away',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildPaymentMethodChip(order.paymentMethod),
                    ],
                  ),
                  
                  SizedBox(height: 16.h),
                  
                  // Pickup location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.store_outlined,
                        color: AppColors.info,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          order.pickupAddress,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 8.h),
                  
                  // Delivery location
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        color: AppColors.success,
                        size: 16.sp,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          order.deliveryAddress,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const Spacer(),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onDeclineOrder(order.id);
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.error),
                            foregroundColor: AppColors.error,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Text(
                            'Decline',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onAcceptOrder(order.id);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.riderPrimary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check, size: 18.sp),
                              SizedBox(width: 6.w),
                              Text(
                                'Accept Order',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodChip(PaymentMethod paymentMethod) {
    Color chipColor;
    IconData chipIcon;
    
    switch (paymentMethod) {
      case PaymentMethod.cash:
        chipColor = AppColors.success;
        chipIcon = Icons.money;
        break;
      case PaymentMethod.gcash:
        chipColor = AppColors.info;
        chipIcon = Icons.account_balance_wallet;
        break;
      case PaymentMethod.card:
        chipColor = AppColors.warning;
        chipIcon = Icons.credit_card;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            chipIcon,
            size: 12.sp,
            color: chipColor,
          ),
          SizedBox(width: 4.w),
          Text(
            paymentMethod.displayName,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: chipColor,
            ),
          ),
        ],
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
    // Get current location from provider
    final currentLocation = ref.read(currentLatLngProvider);
    
    // If we have a current location, animate to it
    if (currentLocation != null) {
      _animateToLocation(currentLocation);
    } else if (widget.orders.isNotEmpty) {
      // Otherwise, center on the first order
      final firstOrder = widget.orders.first;
      _animateToLocation(LatLng(firstOrder.pickupLat, firstOrder.pickupLng));
    } else {
      // Default to Cebu City
      _animateToLocation(const LatLng(
        LocationConstants.defaultLatitude,
        LocationConstants.defaultLongitude,
      ));
    }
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
  
  // Handle map gesture start - prevent parent scroll conflicts
  void _onMapTapDown(TapDownDetails details) {
    setState(() {
      _isMapInteracting = true;
    });
  }
  
  // Handle map gesture end - allow parent scroll
  void _onMapTapUp(TapUpDetails details) {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isMapInteracting = false;
        });
      }
    });
  }
  
  // Handle pan start - critical for map interaction
  void _onPanStart(DragStartDetails details) {
    setState(() {
      _isMapInteracting = true;
    });
  }
  
  // Handle pan update - maintain interaction state
  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isMapInteracting) {
      setState(() {
        _isMapInteracting = true;
      });
    }
  }
  
  // Handle pan end - delay reset
  void _onPanEnd(DragEndDetails details) {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isMapInteracting = false;
        });
      }
    });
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
    
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (scrollNotification) {
            // Prevent scroll notifications from bubbling up when map is being used
            return _isMapInteracting;
          },
          child: GestureDetector(
            onTapDown: _onMapTapDown,
            onTapUp: _onMapTapUp,
            onPanStart: _onPanStart,
            onPanUpdate: _onPanUpdate,
            onPanEnd: _onPanEnd,
            child: Container(
              // Add a container with proper constraints
              width: double.infinity,
              height: double.infinity,
              child: ClipRect(
                child: GoogleMap(
                  onMapCreated: _onMapCreated,
                  initialCameraPosition: CameraPosition(
                    target: ref.read(locationWithFallbackProvider),
                    zoom: LocationConstants.defaultMapZoom,
                  ),
                  markers: _markers,
                  circles: _circles,
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapType: MapType.normal,
                  style: _mapStyle,
                  // Enable all map gestures
                  zoomGesturesEnabled: true,
                  scrollGesturesEnabled: true,
                  tiltGesturesEnabled: true,
                  rotateGesturesEnabled: true,
                  // Handle camera movements
                  onCameraMove: (CameraPosition position) {
                    if (!_isMapInteracting) {
                      setState(() {
                        _isMapInteracting = true;
                      });
                    }
                  },
                  onCameraMoveStarted: () {
                    setState(() {
                      _isMapInteracting = true;
                    });
                  },
                  onCameraIdle: () {
                    Future.delayed(const Duration(milliseconds: 500), () {
                      if (mounted) {
                        setState(() {
                          _isMapInteracting = false;
                        });
                      }
                    });
                  },
                ),
              ),
            ),
          ),
        ),
        
        // Map controls
        Positioned(
          top: 16.h,
          right: 16.w,
          child: Column(
            children: [
              // Recenter button
              Consumer(
                builder: (context, ref, child) {
                  final currentLocation = ref.watch(currentLatLngProvider);
                  final hasLocation = ref.watch(hasLocationProvider);
                  
                  return FloatingActionButton(
                    heroTag: "recenter",
                    mini: true,
                    backgroundColor: hasLocation ? Colors.white : Colors.grey[300],
                    foregroundColor: hasLocation ? AppColors.riderPrimary : Colors.grey,
                    onPressed: hasLocation ? () {
                      if (currentLocation != null) {
                        _animateToLocation(currentLocation, zoom: LocationConstants.trackingMapZoom);
                      }
                    } : null,
                    child: Icon(
                      hasLocation ? Icons.my_location : Icons.location_disabled,
                      size: 20.sp,
                    ),
                  );
                },
              ),
              
              SizedBox(height: 8.h),
              
              // Refresh orders button
              FloatingActionButton(
                heroTag: "refresh",
                mini: true,
                backgroundColor: AppColors.riderPrimary,
                foregroundColor: Colors.white,
                onPressed: () {
                  _createMarkers();
                  // Also refresh location if needed
                  ref.read(locationActionsProvider).getCurrentLocation();
                },
                child: Icon(Icons.refresh, size: 20.sp),
              ),
              
              SizedBox(height: 8.h),
              
              // Location status indicator
              Consumer(
                builder: (context, ref, child) {
                  final locationStatus = ref.watch(locationStatusProvider);
                  
                  Color statusColor;
                  IconData statusIcon;
                  
                  switch (locationStatus) {
                    case LocationServiceStatus.granted:
                      statusColor = AppColors.success;
                      statusIcon = Icons.gps_fixed;
                      break;
                    case LocationServiceStatus.loading:
                      statusColor = AppColors.warning;
                      statusIcon = Icons.gps_not_fixed;
                      break;
                    case LocationServiceStatus.denied:
                      statusColor = AppColors.error;
                      statusIcon = Icons.gps_off;
                      break;
                    case LocationServiceStatus.disabled:
                      statusColor = AppColors.grey400;
                      statusIcon = Icons.location_disabled;
                      break;
                    case LocationServiceStatus.error:
                      statusColor = AppColors.error;
                      statusIcon = Icons.error;
                      break;
                  }
                  
                  return FloatingActionButton(
                    heroTag: "location_status",
                    mini: true,
                    backgroundColor: statusColor.withOpacity(0.9),
                    foregroundColor: Colors.white,
                    onPressed: () {
                      if (locationStatus == LocationServiceStatus.denied) {
                        ref.read(locationActionsProvider).openAppSettings();
                      } else if (locationStatus == LocationServiceStatus.disabled) {
                        ref.read(locationActionsProvider).openLocationSettings();
                      } else if (locationStatus == LocationServiceStatus.error) {
                        ref.read(locationActionsProvider).restartLocationService();
                      }
                    },
                    child: Icon(statusIcon, size: 18.sp),
                  );
                },
              ),
            ],
          ),
        ),
        
        // Legend
        Positioned(
          bottom: 16.h,
          left: 16.w,
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8.r,
                  offset: Offset(0, 2.h),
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
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 6.h),
                _buildLegendItem(
                  color: Colors.orange,
                  label: 'Priority Orders',
                ),
                _buildLegendItem(
                  color: Colors.green,
                  label: 'High Value (PHP 20+)',
                ),
                _buildLegendItem(
                  color: Colors.red,
                  label: 'Regular Orders',
                ),
                Consumer(
                  builder: (context, ref, child) {
                    final hasLocation = ref.watch(hasLocationProvider);
                    final currentPosition = ref.read(currentPositionProvider);
                    
                    return Column(
                      children: [
                        _buildLegendItem(
                          color: Colors.blue,
                          label: hasLocation ? 'Your Location' : 'Location Unavailable',
                        ),
                        if (hasLocation && currentPosition != null)
                          _buildLegendItem(
                            color: Colors.blue.withOpacity(0.3),
                            label: 'Accuracy: ${currentPosition.accuracy.toInt()}m',
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12.w,
            height: 12.h,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // Custom map style (optional - for better visibility)
  static const String _mapStyle = '''[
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
    }
  ]''';
  
  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}