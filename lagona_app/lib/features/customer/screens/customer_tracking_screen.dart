import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import 'dart:math' as math;

class CustomerTrackingScreen extends ConsumerStatefulWidget {
  const CustomerTrackingScreen({super.key});

  @override
  ConsumerState<CustomerTrackingScreen> createState() => _CustomerTrackingScreenState();
}

class _CustomerTrackingScreenState extends ConsumerState<CustomerTrackingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final bool _isActiveOrder = true; // Simulating an active order for the mockup
  
  // Google Maps controller
  GoogleMapController? _mapController;
  bool _isMapReady = false;
  bool _hasMapError = false;
  
  // Mock location data (simulating a delivery route)
  final LatLng _restaurantLocation = const LatLng(14.5567, 121.0244); // Example location in Manila
  final LatLng _destinationLocation = const LatLng(14.5653, 121.0332); // Example location in Manila
  final LatLng _riderLocation = const LatLng(14.5610, 121.0288); // Between restaurant and destination
  
  // For route line
  final List<LatLng> _routePoints = [];
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  
  // Animation values
  double _riderHeading = 45.0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    
    // Initialize route and markers
    _initializeRouteAndMarkers();
  }
  
  // Handle map error and retry
  void _retryMapLoad() {
    setState(() {
      _hasMapError = false;
    });
    // Delay to avoid immediate retry
    Future.delayed(const Duration(milliseconds: 500), () {
      _initializeRouteAndMarkers();
    });
  }
  
  // Widget to show when map fails to load
  Widget _buildMapErrorWidget() {
    return Container(
      color: Colors.grey.shade100,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.map_rounded,
              size: 64,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load map',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your internet connection and try again',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                HapticFeedback.mediumImpact();
                _retryMapLoad();
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.customerAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // Build the map with error handling
  Widget _buildMapWithErrorHandling() {
    if (_hasMapError) {
      return _buildMapErrorWidget();
    }
    
    return Stack(
      children: [
        // The actual map widget wrapped in error handling
        Builder(
          builder: (context) {
            try {
              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _riderLocation,
                  zoom: 15,
                ),
                markers: _markers,
                polylines: _polylines,
                mapType: MapType.normal,
                myLocationEnabled: false,
                zoomControlsEnabled: false,
                myLocationButtonEnabled: false,
                compassEnabled: false,
                onMapCreated: (GoogleMapController controller) {
                  setState(() {
                    _mapController = controller;
                    _isMapReady = true;
                  });
                },
              );
            } catch (e) {
              print('Error creating Google Map: $e');
              // Set error state and rebuild
              Future.microtask(() {
                setState(() {
                  _hasMapError = true;
                });
              });
              // Return empty container as placeholder
              return Container(color: Colors.grey.shade100);
            }
          },
        ),
        
        // Loading indicator while map is initializing
        if (!_isMapReady)
          Container(
            color: Colors.white.withOpacity(0.7),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.customerAccent),
              ),
            ),
          ),
      ],
    );
  }
  
  // Initialize route and markers
  void _initializeRouteAndMarkers() {
    // Create a simple route (in a real app, this would come from a routing API)
    _routePoints.addAll([
      _restaurantLocation,
      const LatLng(14.5595, 121.0265), // Intermediate point
      const LatLng(14.5625, 121.0295), // Intermediate point
      _destinationLocation,
    ]);
    
    // Calculate rider heading
    final double dx = _destinationLocation.latitude - _restaurantLocation.latitude;
    final double dy = _destinationLocation.longitude - _restaurantLocation.longitude;
    _riderHeading = math.atan2(dy, dx) * 180 / math.pi;
    
    // Create markers
    _createMarkers();
    
    // Create polyline for route
    _createPolyline();
  }
  
  // Create markers for restaurant, rider, and destination
  void _createMarkers() {
    // Restaurant marker
    _markers.add(
      Marker(
        markerId: const MarkerId('restaurant'),
        position: _restaurantLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(title: 'Burger Palace'),
      ),
    );
    
    // Rider marker
    _markers.add(
      Marker(
        markerId: const MarkerId('rider'),
        position: _riderLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
        infoWindow: const InfoWindow(title: 'John Rider'),
        rotation: _riderHeading,
        flat: true,
      ),
    );
    
    // Destination marker
    _markers.add(
      Marker(
        markerId: const MarkerId('destination'),
        position: _destinationLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: const InfoWindow(title: 'Your Location'),
      ),
    );
  }
  
  // Create polyline for route
  void _createPolyline() {
    _polylines.add(
      Polyline(
        polylineId: const PolylineId('route'),
        points: _routePoints,
        color: AppColors.customerAccent,
        width: 5,
        patterns: [
          PatternItem.dot,
          PatternItem.gap(10),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _isActiveOrder ? AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
          child: const Text(
            'Order Tracking',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  Icons.refresh_rounded,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  // Refresh tracking data
                },
              ),
            ),
          ),
        ],
        centerTitle: false,
      ) : null,
      body: _isActiveOrder 
        ? _buildActiveOrderTracking(context) 
        : _buildNoActiveOrderState(context),
    );
  }

  Widget _buildActiveOrderTracking(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Google Maps View
          Container(
            height: 300.h, // Responsive height
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: Offset(0, 10.h),
                  spreadRadius: 0,
                ),
              ],
            ),
            margin: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24.r),
              child: Stack(
                children: [
                  // Google Map with error handling
                  _buildMapWithErrorHandling(),
                  
                  // Floating action buttons for the map
                  Positioned(
                    bottom: 16.h,
                    right: 16.w,
                    child: Column(
                      children: [
                        // Center on rider button
                        Container(
                          margin: EdgeInsets.only(bottom: 8.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 2.h),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.motorcycle_rounded,
                              color: AppColors.riderAccent,
                              size: 22.sp,
                            ),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              _mapController?.animateCamera(
                                CameraUpdate.newLatLngZoom(_riderLocation, 16),
                              );
                            },
                          ),
                        ),
                        
                        // Zoom out button
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 8,
                                offset: Offset(0, 2.h),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.map_rounded,
                              color: Colors.black87,
                              size: 22.sp,
                            ),
                            onPressed: () {
                              HapticFeedback.lightImpact();
                              _mapController?.animateCamera(
                                CameraUpdate.newLatLngBounds(
                                  LatLngBounds(
                                    southwest: LatLng(
                                      math.min(_restaurantLocation.latitude, _destinationLocation.latitude) - 0.005,
                                      math.min(_restaurantLocation.longitude, _destinationLocation.longitude) - 0.005,
                                    ),
                                    northeast: LatLng(
                                      math.max(_restaurantLocation.latitude, _destinationLocation.latitude) + 0.005,
                                      math.max(_restaurantLocation.longitude, _destinationLocation.longitude) + 0.005,
                                    ),
                                  ),
                                  50.r.toInt() as double,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Animated pulsing effect for rider
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 4.h,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            AppColors.customerAccent.withOpacity(0.8),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                      child: AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return LinearProgressIndicator(
                            value: _animationController.value,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.customerAccent.withOpacity(0.2),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Order details
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: _buildOrderDetailsCard(context),
          ),
          
          SizedBox(height: 24.h),
          
          // Delivery progress
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: _buildDeliveryProgress(context),
          ),
          
          SizedBox(height: 24.h),
          
          // Rider details
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: _buildRiderDetailsCard(context),
          ),
          
          SizedBox(height: 40.h),
        ],
      ),
    );
  }

  Widget _buildOrderDetailsCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      margin: EdgeInsets.only(top: 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 0,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Restaurant info with status badge
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryOrange.withOpacity(0.9),
                      AppColors.primaryYellow.withOpacity(0.7),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryOrange.withOpacity(0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.restaurant_rounded,
                  color: Colors.white,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Burger Palace',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppColors.grey100,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              'Order #ORD-001',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.access_time_rounded,
                          size: 12.sp,
                          color: AppColors.textSecondary,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          '10:30 AM',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.info,
                      AppColors.info.withBlue(255),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.info.withOpacity(0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Text(
                  'On The Way',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20.h),
          
          // Order items section with rounded background
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.grey50,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: AppColors.grey200,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 18.sp,
                          color: AppColors.customerAccent,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Order Items',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.customerAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_rounded,
                            size: 14.sp,
                            color: AppColors.customerAccent,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '3 items',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.customerAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Divider(height: 1.h),
                SizedBox(height: 12.h),
                
                // Order items
                _buildOrderItemRow(context, 'Cheese Burger', '1x', 'PHP 150.00'),
                _buildOrderItemRow(context, 'Regular Fries', '1x', 'PHP 65.00'),
                _buildOrderItemRow(context, 'Coke (Medium)', '1x', 'PHP 45.00'),
              ],
            ),
          ),
          
          SizedBox(height: 20.h),
          
          // Price summary with background
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.customerAccent.withOpacity(0.05),
                  AppColors.customerAccent.withOpacity(0.02),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Subtotal',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      'PHP 260.00',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        children: [
                          Text(
                            'Delivery Fee ',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppColors.grey200,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              '3 km',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'PHP 95.00',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Divider(color: Colors.black12, height: 1.h),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(10.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.customerAccent.withOpacity(0.2),
                            blurRadius: 8,
                            offset: Offset(0, 2.h),
                          ),
                        ],
                      ),
                      child: Text(
                        'PHP 355.00',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItemRow(
    BuildContext context,
    String item,
    String quantity,
    String price,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.customerAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              quantity,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.customerAccent,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              item,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: AppColors.grey200,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 4,
                  offset: Offset(0, 1.h),
                ),
              ],
            ),
            child: Text(
              price,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryProgress(BuildContext context) {
    final steps = [
      {
        'title': 'Order Placed', 
        'time': '10:30 AM', 
        'completed': true, 
        'icon': Icons.receipt_long_rounded
      },
      {
        'title': 'Restaurant Confirmed', 
        'time': '10:35 AM', 
        'completed': true, 
        'icon': Icons.check_circle_rounded
      },
      {
        'title': 'Food Preparation', 
        'time': '10:40 AM', 
        'completed': true, 
        'icon': Icons.restaurant_rounded
      },
      {
        'title': 'Rider Pickup', 
        'time': '10:55 AM', 
        'completed': true, 
        'icon': Icons.pedal_bike_rounded
      },
      {
        'title': 'On The Way', 
        'time': '11:00 AM', 
        'completed': true, 
        'current': true, 
        'icon': Icons.delivery_dining_rounded
      },
      {
        'title': 'Delivered', 
        'time': '11:15 AM', 
        'completed': false, 
        'icon': Icons.home_rounded
      },
    ];

    return Container(
      padding: EdgeInsets.all(20.w),
      margin: EdgeInsets.only(top: 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 0,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with ETA
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.info.withOpacity(0.9),
                          AppColors.info.withBlue(255).withOpacity(0.9),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.info.withOpacity(0.2),
                          blurRadius: 8,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.route_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Delivery Status',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.success.withOpacity(0.8),
                      AppColors.success.withGreen(180).withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.success.withOpacity(0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer_rounded,
                      color: Colors.white,
                      size: 16.sp,
                    ),
                    SizedBox(width: 4.w),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'ETA: ',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 13.sp,
                            ),
                          ),
                          TextSpan(
                            text: '15 min',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: 24.h),
          
          // Animated progress bar
          Container(
            height: 6.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.grey200,
              borderRadius: BorderRadius.circular(3.r),
            ),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                // Calculate progress - 5 out of 6 steps completed (83.3%)
                const double progress = 5 / 6;
                
                return Stack(
                  children: [
                    // Base progress
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                    ),
                    // Animated highlight effect
                    Positioned(
                      left: progress * 100,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: 20.w,
                        height: 6.h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.customerAccent.withOpacity(0.3),
                              AppColors.customerAccent.withOpacity(0.8),
                              AppColors.customerAccent.withOpacity(0.3),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          
          SizedBox(height: 20.h),
          
          // Delivery steps
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: steps.length,
            itemBuilder: (context, index) {
              final step = steps[index];
              final isLastStep = index == steps.length - 1;
              final isCurrentStep = step['current'] == true;
              final isCompleted = step['completed'] == true;
              
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column with icon and connecting line
                  Column(
                    children: [
                      // Step icon with animated effect for current step
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 38.w,
                        height: 38.h,
                        decoration: BoxDecoration(
                          gradient: isCompleted
                              ? isCurrentStep
                                  ? AppColors.primaryGradient
                                  : LinearGradient(
                                      colors: [
                                        AppColors.success,
                                        AppColors.success.withGreen(180),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                              : null,
                          color: !isCompleted ? AppColors.grey200 : null,
                          shape: BoxShape.circle,
                          boxShadow: isCompleted
                              ? [
                                  BoxShadow(
                                    color: (isCurrentStep
                                            ? AppColors.customerAccent
                                            : AppColors.success)
                                        .withOpacity(0.3),
                                    blurRadius: isCurrentStep ? 12 : 8,
                                    spreadRadius: isCurrentStep ? 1 : 0,
                                    offset: Offset(0, 2.h),
                                  ),
                                ]
                              : null,
                        ),
                        child: isCurrentStep
                            ? AnimatedBuilder(
                                animation: _animationController,
                                builder: (context, child) {
                                  // Pulse effect for current step
                                  return Center(
                                    child: Icon(
                                      step['icon'] as IconData,
                                      size: (20 + (_animationController.value > 0.5 ? (1 - _animationController.value) * 4 : _animationController.value * 4)).sp,
                                      color: Colors.white,
                                    ),
                                  );
                                },
                              )
                            : Icon(
                                isCompleted ? step['icon'] as IconData : Icons.circle_outlined,
                                size: 20.sp,
                                color: isCompleted ? Colors.white : AppColors.grey400,
                              ),
                      ),
                      
                      // Connecting line
                      if (!isLastStep)
                        Container(
                          width: 2.w,
                          height: 40.h,
                          margin: EdgeInsets.symmetric(vertical: 4.h),
                          decoration: BoxDecoration(
                            gradient: isCompleted
                                ? LinearGradient(
                                    colors: [
                                      isCurrentStep
                                          ? AppColors.primaryOrange
                                          : AppColors.success,
                                      isCurrentStep && index < steps.length - 2
                                          ? AppColors.grey300
                                          : (isCurrentStep
                                              ? AppColors.primaryYellow
                                              : AppColors.success),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  )
                                : null,
                            color: !isCompleted ? AppColors.grey200 : null,
                          ),
                        ),
                    ],
                  ),
                  
                  SizedBox(width: 16.w),
                  
                  // Right column with step info
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.only(bottom: isLastStep ? 0 : 20.h),
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: isCurrentStep
                            ? AppColors.customerAccent.withOpacity(0.05)
                            : isCompleted
                                ? AppColors.grey50
                                : Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: isCurrentStep
                              ? AppColors.customerAccent.withOpacity(0.2)
                              : AppColors.grey200,
                          width: isCurrentStep ? 1.5 : 1,
                        ),
                        boxShadow: isCurrentStep
                            ? [
                                BoxShadow(
                                  color: AppColors.customerAccent.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: Offset(0, 2.h),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  step['title'] as String,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: isCurrentStep ? FontWeight.bold : FontWeight.w600,
                                    color: isCurrentStep
                                        ? AppColors.customerAccent
                                        : isCompleted
                                            ? Colors.black87
                                            : AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: isCurrentStep
                                      ? AppColors.customerAccent
                                      : isCompleted
                                          ? AppColors.success
                                          : AppColors.grey200,
                                  borderRadius: BorderRadius.circular(10.r),
                                ),
                                child: Text(
                                  step['time'] as String,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: isCompleted ? Colors.white : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          
                          if (isCurrentStep) ...[
                            SizedBox(height: 8.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 14.sp,
                                  color: AppColors.customerAccent,
                                ),
                                SizedBox(width: 4.w),
                                Expanded(
                                  child: Text(
                                    'Rider is on the way to your location',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 2,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRiderDetailsCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      margin: EdgeInsets.only(top: 24.h, bottom: 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 0,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.riderAccent.withOpacity(0.9),
                      AppColors.riderAccent.withBlue(200).withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.riderAccent.withOpacity(0.2),
                      blurRadius: 8,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.delivery_dining_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'Your Rider',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Spacer(),
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, _) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(
                        color: Colors.green.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8.w,
                          height: 8.h,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(_animationController.value * 0.5),
                                blurRadius: 4 + (_animationController.value * 4),
                                spreadRadius: _animationController.value * 2,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          'Active',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          SizedBox(height: 24.h),
          
          // Rider profile card with gradient border
          Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white,
                  AppColors.grey50,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2.h),
                ),
              ],
              border: Border.all(
                color: AppColors.riderAccent.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Rider avatar with gradient border
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.riderAccent,
                        AppColors.riderAccent.withBlue(200),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 36.r,
                    backgroundColor: AppColors.riderAccent.withOpacity(0.1),
                    child: Icon(
                      Icons.person_rounded,
                      color: AppColors.riderAccent,
                      size: 36.sp,
                    ),
                  ),
                ),
                SizedBox(width: 20.w),
                
                // Rider details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name with verified badge
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'John Rider',
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.verified_user_rounded,
                              color: Colors.blue,
                              size: 14.sp,
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 8.h),
                      
                      // Rating
                      Row(
                        children: [
                          ...List.generate(5, (index) => Padding(
                            padding: EdgeInsets.only(right: 2.w),
                            child: Icon(
                              index < 4 ? Icons.star_rounded : Icons.star_half_rounded,
                              color: Colors.amber,
                              size: 18.sp,
                            ),
                          )),
                          SizedBox(width: 6.w),
                          Text(
                            '4.8',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              '(120+ deliveries)',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.textLight,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 8.h),
                      
                      // Vehicle info
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(6.w),
                            decoration: BoxDecoration(
                              color: AppColors.riderAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Icon(
                              Icons.motorcycle_rounded,
                              color: AppColors.riderAccent,
                              size: 16.sp,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Flexible(
                            child: Text(
                              'Honda Click 150i',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                            decoration: BoxDecoration(
                              color: AppColors.grey200,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Text(
                              'TP-1234',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: 20.h),
          
          // Action buttons
          Row(
            children: [
              // Message button with gradient
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.customerAccent.withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.message_rounded,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Message',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              
              // Call button
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.mediumImpact();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColors.customerAccent,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.customerAccent.withOpacity(0.1),
                          blurRadius: 8,
                          offset: Offset(0, 2.h),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.phone_rounded,
                          color: AppColors.customerAccent,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Call',
                          style: TextStyle(
                            color: AppColors.customerAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoActiveOrderState(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppDimensions.paddingXL.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated delivery icon
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Container(
                  width: 140.w,
                  height: 140.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.customerAccent.withOpacity(0.05 + (_animationController.value * 0.05)),
                        AppColors.customerAccent.withOpacity(0.15 - (_animationController.value * 0.05)),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.customerAccent.withOpacity(0.1),
                        blurRadius: 20,
                        spreadRadius: 0,
                        offset: Offset(0, 10.h),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryOrange,
                            AppColors.primaryYellow,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.customerAccent.withOpacity(0.3),
                            blurRadius: 12,
                            spreadRadius: 0,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          4 * math.sin(_animationController.value * math.pi * 2),
                        ),
                        child: Icon(
                          Icons.delivery_dining_rounded,
                          size: 60.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            
            SizedBox(height: 40.h),
            
            // Title with gradient
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
              child: Text(
                'No Active Deliveries',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            SizedBox(height: 16.h),
            
            // Description text
            Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    spreadRadius: 0,
                    offset: Offset(0, 8.h),
                  ),
                ],
              ),
              child: Text(
                'You don\'t have any active deliveries to track at the moment. Place an order to see real-time tracking here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 3,
              ),
            ),
            
            SizedBox(height: 40.h),
            
            // Browse restaurants button
            GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.customerAccent.withOpacity(0.3),
                      blurRadius: 12,
                      spreadRadius: 0,
                      offset: Offset(0, 4.h),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.restaurant_menu_rounded,
                      color: Colors.white,
                      size: 22.sp,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      'Browse Restaurants',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 20.h),
            
            // View past orders button
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.grey300,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_rounded,
                      color: AppColors.textSecondary,
                      size: 18.sp,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'View Past Orders',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}