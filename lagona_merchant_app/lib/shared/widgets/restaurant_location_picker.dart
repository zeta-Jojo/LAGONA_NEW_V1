import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../models/restaurant_location.dart';
import '../models/territory_selection_data.dart';
import '../models/location_data.dart';
import '../services/location_validation_service.dart';
import '../../services/territory/territory_service.dart';

/// Map-based restaurant location picker widget
/// Allows precise location selection within Business Hub territory boundaries
class RestaurantLocationPicker extends StatefulWidget {
  final TerritorySelectionData territory;
  final RestaurantLocation? initialLocation;
  final Function(RestaurantLocation?) onLocationSelected;
  final String googleApiKey;

  const RestaurantLocationPicker({
    super.key,
    required this.territory,
    required this.onLocationSelected,
    required this.googleApiKey,
    this.initialLocation,
  });

  @override
  State<RestaurantLocationPicker> createState() => _RestaurantLocationPickerState();
}

class _RestaurantLocationPickerState extends State<RestaurantLocationPicker> {
  GoogleMapController? _mapController;
  late LocationValidationService _locationService;
  late TerritoryService _territoryService;

  // Map state
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};
  final Set<Polygon> _polygons = {};

  // Location state
  LatLng? _selectedLocation;
  RestaurantLocation? _validatedLocation;
  bool _isValidating = false;
  String? _validationError;
  bool _isDraggingMarker = false;
  bool _isGettingCurrentLocation = false;

  @override
  void initState() {
    super.initState();
    _locationService = LocationValidationService(googleApiKey: widget.googleApiKey);
    _territoryService = TerritoryService();
    _initializeMap();

    // Set initial location if provided
    if (widget.initialLocation != null) {
      _selectedLocation = widget.initialLocation!.coordinates;
      _validatedLocation = widget.initialLocation;
    }
  }

  void _initializeMap() {
    // Add territory boundary circle
    _circles.add(widget.territory.boundaryCircle);

    // Add territory boundary polygon if available
    final polygon = widget.territory.boundaryPolygon;
    if (polygon != null) {
      _polygons.add(polygon);
    }

    // Add Business Hub center marker
    _markers.add(
      Marker(
        markerId: const MarkerId('business_hub_center'),
        position: widget.territory.center,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        infoWindow: InfoWindow(
          title: widget.territory.hubName.isNotEmpty
              ? widget.territory.hubName
              : 'Business Hub Center',
          snippet: '${widget.territory.municipality}, ${widget.territory.province}',
        ),
      ),
    );
  }

  Future<void> _onMapTap(LatLng position) async {
    if (_isDraggingMarker) return;

    setState(() {
      _selectedLocation = position;
      _validationError = null;
      _validatedLocation = null;
    });

    _updateRestaurantMarker(position);
    await _validateLocation(position);
  }

  void _updateRestaurantMarker(LatLng position) {
    // Remove existing restaurant marker
    _markers.removeWhere((marker) => marker.markerId.value == 'restaurant_location');

    // Add new restaurant marker
    _markers.add(
      Marker(
        markerId: const MarkerId('restaurant_location'),
        position: position,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(
          title: 'Restaurant Location',
          snippet: 'Drag to adjust position',
        ),
        draggable: true,
        onDragStart: (LatLng position) {
          setState(() {
            _isDraggingMarker = true;
          });
        },
        onDragEnd: (LatLng position) async {
          setState(() {
            _selectedLocation = position;
            _isDraggingMarker = false;
            _validationError = null;
            _validatedLocation = null;
          });
          await _validateLocation(position);
        },
      ),
    );

    setState(() {});
  }

  Future<void> _validateLocation(LatLng position) async {
    setState(() {
      _isValidating = true;
      _validationError = null;
    });

    try {
      final validatedLocation = await _locationService.validateRestaurantLocation(
        coordinates: position,
        territory: widget.territory,
      );

      setState(() {
        _validatedLocation = validatedLocation;
        _isValidating = false;
      });

      if (validatedLocation != null) {
        widget.onLocationSelected(validatedLocation);
      } else {
        setState(() {
          _validationError = 'Could not validate location. Please try another location.';
        });
        widget.onLocationSelected(null);
      }
    } catch (e) {
      setState(() {
        _validationError = 'Error validating location: ${e.toString()}';
        _isValidating = false;
      });
      widget.onLocationSelected(null);
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;

    // Focus on territory with some padding
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(widget.territory.cameraPosition),
    );
  }

  /// Get current device location and center map on it
  Future<void> _getCurrentLocation() async {
    if (_isGettingCurrentLocation) return;

    setState(() {
      _isGettingCurrentLocation = true;
    });

    try {
      debugPrint('🔍 [RESTAURANT_LOCATION] Getting current location...');

      final position = await _territoryService.getCurrentLocation();

      if (position != null && mounted) {
        final currentLocation = LatLng(position.latitude, position.longitude);

        debugPrint('📍 [RESTAURANT_LOCATION] Current location: $currentLocation');

        // Move map to current location
        await _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: currentLocation,
              zoom: 16.0, // Closer zoom for location selection
            ),
          ),
        );

        // Set this as the selected location and validate it
        setState(() {
          _selectedLocation = currentLocation;
          _validationError = null;
          _validatedLocation = null;
        });

        _updateRestaurantMarker(currentLocation);
        await _validateLocation(currentLocation);

        debugPrint('✅ [RESTAURANT_LOCATION] Current location set and validated');
      } else {
        debugPrint('❌ [RESTAURANT_LOCATION] Could not get current location');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Could not get your current location. Please ensure location services are enabled.',
                style: TextStyle(fontSize: 14.sp),
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('💥 [RESTAURANT_LOCATION] Error getting current location: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error getting location: ${e.toString()}',
              style: TextStyle(fontSize: 14.sp),
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGettingCurrentLocation = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 500.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppTheme.neutral300),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppTheme.neutral100,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12.r),
                topRight: Radius.circular(12.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 20.w,
                      color: AppTheme.lagonaPrimaryOrange,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Select Restaurant Location',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  'Tap on the map to select your restaurant\'s precise location within ${widget.territory.municipality}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.neutral600,
                  ),
                ),
              ],
            ),
          ),

          // Map
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(12.r),
                bottomRight: Radius.circular(12.r),
              ),
              child: Stack(
                children: [
                  // Google Map
                  GoogleMap(
                    onMapCreated: _onMapCreated,
                    onTap: _onMapTap,
                    initialCameraPosition: widget.territory.cameraPosition,
                    markers: _markers,
                    circles: _circles,
                    polygons: _polygons,
                    mapType: MapType.normal,
                    myLocationEnabled: true,
                    myLocationButtonEnabled: false, // Disable built-in button, use custom one
                    zoomControlsEnabled: true,
                    compassEnabled: true,
                    buildingsEnabled: true,
                  ),

                  // Custom Current Location Button
                  Positioned(
                    top: 16.h,
                    right: 16.w,
                    child: Container(
                      width: 44.w,
                      height: 44.w,
                      decoration: BoxDecoration(
                        color: AppTheme.lagonaPureWhite,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8.r),
                          onTap: _isGettingCurrentLocation ? null : _getCurrentLocation,
                          child: Container(
                            padding: EdgeInsets.all(10.w),
                            child: _isGettingCurrentLocation
                                ? SizedBox(
                                    width: 20.w,
                                    height: 20.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(
                                        AppTheme.lagonaPrimaryOrange,
                                      ),
                                    ),
                                  )
                                : Icon(
                                    Icons.my_location,
                                    size: 20.w,
                                    color: AppTheme.lagonaPrimaryOrange,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Status/Validation Panel
          if (_selectedLocation != null) ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: _getStatusColor().withValues(alpha: 0.1),
                border: Border(
                  top: BorderSide(color: AppTheme.neutral300),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _getStatusIcon(),
                        size: 16.w,
                        color: _getStatusColor(),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        _getStatusText(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(),
                        ),
                      ),
                      if (_isValidating) ...[
                        SizedBox(width: 8.w),
                        SizedBox(
                          width: 14.w,
                          height: 14.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(_getStatusColor()),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (_validatedLocation != null) ...[
                    SizedBox(height: 8.h),
                    // Plus Code Information
                    if (_validatedLocation!.plusCode != null && _validatedLocation!.plusCode!.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.add_location_alt,
                            size: 14.w,
                            color: AppTheme.lagonaPrimaryOrange,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Plus Code:',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.neutral600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        _validatedLocation!.plusCode!,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppTheme.neutral700,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ] else ...[
                      // Fallback to formatted address if no Plus Code
                      Text(
                        _validatedLocation!.formattedAddress,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppTheme.neutral700,
                        ),
                      ),
                    ],
                    SizedBox(height: 4.h),
                    Text(
                      _validatedLocation!.distanceText,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppTheme.neutral600,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Coordinates: ${_validatedLocation!.coordinates.latitude.toStringAsFixed(6)}, ${_validatedLocation!.coordinates.longitude.toStringAsFixed(6)}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppTheme.neutral600,
                        fontFamily: 'monospace',
                      ),
                    ),
                    // Location Accuracy Information
                    if (_validatedLocation!.accuracyMeters != null) ...[
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            _getAccuracyIcon(),
                            size: 12.w,
                            color: _getAccuracyColor(),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            _getAccuracyText(),
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: _getAccuracyColor(),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                  if (_validationError != null) ...[
                    SizedBox(height: 8.h),
                    Text(
                      _validationError!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.red.shade600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor() {
    if (_validationError != null) return Colors.red;
    if (_isValidating) return AppTheme.lagonaPrimaryOrange;
    if (_validatedLocation != null) {
      return _validatedLocation!.isWithinTerritoryBounds
        ? Colors.green
        : Colors.orange;
    }
    return AppTheme.neutral600;
  }

  IconData _getStatusIcon() {
    if (_validationError != null) return Icons.error;
    if (_isValidating) return Icons.hourglass_empty;
    if (_validatedLocation != null) {
      return _validatedLocation!.isWithinTerritoryBounds
        ? Icons.check_circle
        : Icons.warning;
    }
    return Icons.location_on;
  }

  String _getStatusText() {
    if (_validationError != null) return 'Validation Error';
    if (_isValidating) return 'Validating Location...';
    if (_validatedLocation != null) {
      if (_validatedLocation!.isWithinTerritoryBounds) {
        return 'Valid Location';
      } else {
        return 'Outside Territory Boundary';
      }
    }
    return 'Location Selected';
  }

  // Accuracy helper methods
  Color _getAccuracyColor() {
    if (_validatedLocation?.accuracyMeters == null) return AppTheme.neutral500;
    final accuracy = _validatedLocation!.accuracyMeters!;
    if (accuracy <= 10.0) return Colors.green.shade600;
    if (accuracy <= 50.0) return Colors.orange.shade600;
    return Colors.red.shade600;
  }

  IconData _getAccuracyIcon() {
    if (_validatedLocation?.accuracyMeters == null) return Icons.location_disabled;
    final accuracy = _validatedLocation!.accuracyMeters!;
    if (accuracy <= 10.0) return Icons.gps_fixed;
    if (accuracy <= 50.0) return Icons.location_searching;
    return Icons.gps_not_fixed;
  }

  String _getAccuracyText() {
    if (_validatedLocation?.accuracyMeters == null) return 'Accuracy unknown';
    final accuracy = _validatedLocation!.accuracyMeters!;
    if (accuracy <= 10.0) {
      return 'High accuracy (±${accuracy.toInt()}m)';
    } else if (accuracy <= 50.0) {
      return 'Medium accuracy (±${accuracy.toInt()}m)';
    } else {
      return 'Low accuracy (±${accuracy.toInt()}m)';
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}