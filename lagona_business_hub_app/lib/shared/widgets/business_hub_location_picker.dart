import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/theme/app_theme.dart';
import '../models/business_hub_location.dart';
import '../models/territory_selection_data.dart';
import '../services/location_validation_service.dart';

/// Map-based business hub location picker widget
/// Allows precise location selection within Business Hub territory boundaries
class BusinessHubLocationPicker extends StatefulWidget {
  final TerritorySelectionData territory;
  final BusinessHubLocation? initialLocation;
  final Function(BusinessHubLocation?) onLocationSelected;
  final String googleApiKey;

  const BusinessHubLocationPicker({
    super.key,
    required this.territory,
    required this.onLocationSelected,
    required this.googleApiKey,
    this.initialLocation,
  });

  @override
  State<BusinessHubLocationPicker> createState() => _BusinessHubLocationPickerState();
}

class _BusinessHubLocationPickerState extends State<BusinessHubLocationPicker> {
  GoogleMapController? _mapController;
  late LocationValidationService _locationService;

  // Map state
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};
  final Set<Polygon> _polygons = {};

  // Location state
  LatLng? _selectedLocation;
  BusinessHubLocation? _validatedLocation;
  bool _isValidating = false;
  String? _validationError;
  bool _isDraggingMarker = false;

  @override
  void initState() {
    super.initState();
    _locationService = LocationValidationService(googleApiKey: widget.googleApiKey);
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
          title: 'Territory Center',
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

    _updateLocationMarker(position);
    await _validateLocation(position);
  }

  void _updateLocationMarker(LatLng position) {
    // Remove existing business hub location marker
    _markers.removeWhere((marker) => marker.markerId.value == 'business_hub_location');

    // Add new business hub location marker
    _markers.add(
      Marker(
        markerId: const MarkerId('business_hub_location'),
        position: position,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: const InfoWindow(
          title: 'Business Hub Location',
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
      final validatedLocation = await _locationService.validateBusinessHubLocation(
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
                      Icons.business,
                      size: 20.w,
                      color: AppTheme.lagonaPrimaryOrange,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Select Business Hub Location',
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
                  'Tap on the map to select your business hub\'s precise location within ${widget.territory.municipality}',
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
              child: GoogleMap(
                onMapCreated: _onMapCreated,
                onTap: _onMapTap,
                initialCameraPosition: widget.territory.cameraPosition,
                markers: _markers,
                circles: _circles,
                polygons: _polygons,
                mapType: MapType.normal,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: true,
                compassEnabled: true,
                buildingsEnabled: true,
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
                    Text(
                      _validatedLocation!.addressSummary,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppTheme.neutral700,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _validatedLocation!.distanceText,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppTheme.neutral600,
                      ),
                    ),
                    if (_validatedLocation!.plusCode != null) ...[
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            Icons.code,
                            size: 12.w,
                            color: AppTheme.lagonaPrimaryOrange,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'Plus Code: ${_validatedLocation!.plusCodeShort}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppTheme.lagonaPrimaryOrange,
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
    return Icons.business;
  }

  String _getStatusText() {
    if (_validationError != null) return 'Validation Error';
    if (_isValidating) return 'Validating Location...';
    if (_validatedLocation != null) {
      if (_validatedLocation!.isWithinTerritoryBounds) {
        return 'Valid Business Hub Location';
      } else {
        return 'Outside Territory Boundary';
      }
    }
    return 'Location Selected';
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}