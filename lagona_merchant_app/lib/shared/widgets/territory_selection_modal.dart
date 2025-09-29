import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/territory/territory_provider.dart';
import '../../models/business/business_hub_model.dart';
import '../../services/business_hub_validation_service.dart';
import '../../services/territory/territory_service.dart';
import '../models/territory_selection_data.dart';

/// Streamlined territory selection modal that replaces the complex multi-screen flow
/// Simple, direct approach: Search + Map + Single Confirm button
class TerritorySelectionModal extends ConsumerStatefulWidget {
  final Function(TerritorySelectionData)? onTerritorySelected;
  final String? initialMunicipality;
  final String? initialProvince;
  final TerritorySelectionData? initialSelection;

  const TerritorySelectionModal({
    super.key,
    this.onTerritorySelected,
    this.initialMunicipality,
    this.initialProvince,
    this.initialSelection,
  });

  @override
  ConsumerState<TerritorySelectionModal> createState() => _TerritorySelectionModalState();
}

class _TerritorySelectionModalState extends ConsumerState<TerritorySelectionModal>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};

  bool _isSearchExpanded = false;
  bool _isLoadingLocation = false;
  bool _isLoadingHubs = true;
  double _selectedRadius = 3.0; // Default 3km radius - optimal for restaurant delivery

  TerritorySelectionData? _selectedTerritory;
  List<BusinessHubModel> _allHubs = [];
  BusinessHubModel? _selectedHub;

  // Tab controller for List/Map tabs
  late TabController _tabController;

  // Business hub validation service
  late final BusinessHubValidationService _businessHubService;

  @override
  void initState() {
    super.initState();
    _businessHubService = BusinessHubValidationService();
    _tabController = TabController(length: 2, vsync: this);

    // Listen for tab changes to handle map centering
    _tabController.addListener(_handleTabChange);

    _initializeFromWidget();
    _loadAllActiveHubs();
  }

  // Auto-selection logic
  Timer? _searchTimer;
  bool _hasAutoSelected = false;

  // Philippines center coordinates
  static const LatLng _philippinesCenter = LatLng(12.8797, 121.7740);

  // Preset radius options in kilometers
  static const List<double> _radiusOptions = [2, 5, 10, 15];


  void _initializeFromWidget() {
    if (widget.initialMunicipality != null && widget.initialProvince != null) {
      _searchController.text = '${widget.initialMunicipality}, ${widget.initialProvince}';
    }
    if (widget.initialSelection != null) {
      _selectedTerritory = widget.initialSelection;
      _selectedRadius = widget.initialSelection!.bounds.radiusKm;

      // Schedule map initialization after widget is built
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeMapWithExistingData();
      });
    }
  }

  /// Initialize map with existing territory data
  void _initializeMapWithExistingData() {
    if (_selectedTerritory == null) return;

    // Move map to existing location
    _animateCameraToLocation(_selectedTerritory!.coordinates);

    // Update map display with existing territory
    _updateMapDisplay(_selectedTerritory!.coordinates);
  }

  /// Load all active business hubs from the database
  Future<void> _loadAllActiveHubs() async {
    try {
      setState(() {
        _isLoadingHubs = true;
      });

      debugPrint('🔄 [TERRITORY_MODAL] Loading all active business hubs...');
      final hubs = await _businessHubService.getAllActiveBusinessHubs();
      debugPrint('📊 [TERRITORY_MODAL] Loaded ${hubs.length} active business hubs');

      setState(() {
        _allHubs = hubs;
        _isLoadingHubs = false;
      });

      // Initialize map with all hub markers if map is ready
      if (_mapController != null) {
        _initializeMapWithAllHubs();
      }
    } catch (e) {
      debugPrint('❌ [TERRITORY_MODAL] Error loading business hubs: $e');
      setState(() {
        _isLoadingHubs = false;
      });
      _showMessage('Error loading business hubs: $e');
    }
  }

  /// Initialize map with all business hub markers
  void _initializeMapWithAllHubs() {
    if (_allHubs.isEmpty || _mapController == null) return;

    _markers.clear();
    _circles.clear();

    // Add markers for all hubs
    for (final hub in _allHubs) {
      final coordinates = hub.coordinates;
      if (coordinates != null && coordinates['lat'] != null && coordinates['lng'] != null) {
        final latLng = LatLng(coordinates['lat'].toDouble(), coordinates['lng'].toDouble());

        _markers.add(
          Marker(
            markerId: MarkerId(hub.id),
            position: latLng,
            infoWindow: InfoWindow(
              title: hub.businessName,
              snippet: '${hub.municipality}, ${hub.province} • ${hub.managerName ?? "No manager"}',
            ),
            onTap: () => _selectHubFromMap(hub),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              _selectedHub?.id == hub.id
                  ? BitmapDescriptor.hueOrange
                  : BitmapDescriptor.hueRed
            ),
          ),
        );

        // Add territory circle for selected hub
        if (_selectedHub?.id == hub.id) {
          final radiusKm = hub.territoryBounds?.radiusKm ?? _selectedRadius;
          _circles.add(
            Circle(
              circleId: CircleId(hub.id),
              center: latLng,
              radius: radiusKm * 1000, // Convert km to meters
              fillColor: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.15),
              strokeColor: AppTheme.lagonaPrimaryOrange,
              strokeWidth: 2,
            ),
          );
        }
      }
    }

    setState(() {});

    // Fit all markers in view if multiple hubs exist
    if (_allHubs.length > 1) {
      _fitMarkersInView();
    }
  }

  /// Fit all markers in the map view
  void _fitMarkersInView() {
    if (_mapController == null || _allHubs.isEmpty) return;

    double minLat = 90.0;
    double maxLat = -90.0;
    double minLng = 180.0;
    double maxLng = -180.0;

    for (final hub in _allHubs) {
      final coords = hub.coordinates;
      if (coords != null) {
        final lat = coords['lat']?.toDouble() ?? 0.0;
        final lng = coords['lng']?.toDouble() ?? 0.0;

        minLat = minLat < lat ? minLat : lat;
        maxLat = maxLat > lat ? maxLat : lat;
        minLng = minLng < lng ? minLng : lng;
        maxLng = maxLng > lng ? maxLng : lng;
      }
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 50.0),
    );
  }

  /// Handle tab changes to center map when Territory Map becomes active
  void _handleTabChange() {
    if (_tabController.index == 1 && _selectedHub != null && !_tabController.indexIsChanging) {
      // Territory Map tab is now active and we have a selected hub
      // Delay slightly to ensure map widget is fully rendered
      Future.delayed(const Duration(milliseconds: 100), () {
        _centerMapOnSelectedHub();
      });
    }
  }

  /// Center the map on the selected business hub with appropriate zoom
  void _centerMapOnSelectedHub() {
    if (_selectedHub == null) return;

    final coords = _selectedHub!.coordinates;
    if (coords != null) {
      final lat = coords['lat']?.toDouble() ?? 0.0;
      final lng = coords['lng']?.toDouble() ?? 0.0;
      final hubLocation = LatLng(lat, lng);

      // Calculate optimal zoom based on territory radius
      final zoom = _calculateOptimalZoom(_selectedHub!.territoryBounds.radiusKm);

      // Animate camera with retry logic
      _animateCameraWithRetry(hubLocation, zoom);
    }
  }

  /// Calculate optimal zoom level based on territory radius
  double _calculateOptimalZoom(double radiusKm) {
    if (radiusKm <= 2) return 15.0;  // Very close zoom for small territories
    if (radiusKm <= 3) return 14.0;  // Close zoom
    if (radiusKm <= 5) return 13.0;  // Medium zoom
    if (radiusKm <= 10) return 12.0; // Standard zoom
    if (radiusKm <= 15) return 11.0; // Wide zoom
    return 10.0;                      // Very wide zoom for large territories
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchTimer?.cancel();
    _tabController.removeListener(_handleTabChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(16.w),
      child: Container(
        width: double.infinity,
        height: 500.h,
        decoration: BoxDecoration(
          color: AppTheme.lagonaPureWhite,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            _buildHeader(),

            // Tab Bar
            Container(
              color: AppTheme.neutral50,
              child: TabBar(
                controller: _tabController,
                indicatorColor: AppTheme.lagonaPrimaryOrange,
                labelColor: AppTheme.lagonaPrimaryOrange,
                unselectedLabelColor: AppTheme.neutral600,
                tabs: [
                  Tab(
                    icon: Icon(Icons.list, size: 20.w),
                    text: 'Business Hubs',
                  ),
                  Tab(
                    icon: Icon(Icons.map, size: 20.w),
                    text: 'Territory Map',
                  ),
                ],
              ),
            ),

            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  // Tab 1: Business Hub List
                  _buildBusinessHubList(),

                  // Tab 2: Map Search
                  Stack(
                    children: [
                      // Google Map
                      _buildGoogleMap(),

                      // Info overlay (top)
                      _buildMapInfoOverlay(),

                      // Radius selector (when location selected and not a business hub)
                      if (_selectedTerritory != null && _selectedHub == null) _buildRadiusSelector(),
                    ],
                  ),
                ],
              ),
            ),

            // Footer with action buttons
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.05),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
        border: Border(bottom: BorderSide(color: AppTheme.neutral200)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.location_on,
            size: 24.w,
            color: AppTheme.lagonaPrimaryOrange,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Territory',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                ),
                Text(
                  'Choose your municipality and define your service area',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppTheme.neutral600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(
              Icons.close,
              color: AppTheme.neutral600,
              size: 24.w,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoogleMap() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: GoogleMap(
        initialCameraPosition: const CameraPosition(
          target: _philippinesCenter,
          zoom: 6.0,
        ),
        markers: _markers,
        circles: _circles,
        onMapCreated: (GoogleMapController controller) {
          _mapController = controller;
        },
        mapType: MapType.normal,
        zoomControlsEnabled: true,
        mapToolbarEnabled: false,
        myLocationButtonEnabled: false,
        compassEnabled: true,
        padding: EdgeInsets.only(
          top: 80.h, // Space for search overlay
          bottom: 20.h,
        ),
      ),
    );
  }

  Widget _buildMapInfoOverlay() {
    return Positioned(
      top: 16.h,
      left: 16.w,
      right: 16.w,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              size: 20.w,
              color: AppTheme.neutral700,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                'Select a business hub from the list to see its territory on the map',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppTheme.lagonaDeepBlack,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildRadiusSelector() {
    return Positioned(
      right: 16.w,
      top: 100.h,
      child: Container(
        constraints: BoxConstraints(maxWidth: 120.w),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppTheme.lagonaPureWhite,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Delivery Radius',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lagonaDeepBlack,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Choose your coverage area',
              style: TextStyle(
                fontSize: 10.sp,
                color: AppTheme.neutral600,
              ),
            ),
            SizedBox(height: 8.h),
            Column(
              children: _radiusOptions.map((radius) =>
                Padding(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: _buildRadiusButton(radius),
                )
              ).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadiusButton(double radius) {
    final isSelected = _selectedRadius == radius;

    return InkWell(
      onTap: () => _selectRadius(radius),
      borderRadius: BorderRadius.circular(6.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lagonaPrimaryOrange
              : AppTheme.neutral100,
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected
                ? AppTheme.lagonaPrimaryOrange
                : AppTheme.neutral300,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${radius.toInt()}km',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? AppTheme.lagonaPureWhite
                    : AppTheme.neutral700,
              ),
            ),
            if (_getRadiusRecommendation(radius) != null)
              Text(
                _getRadiusRecommendation(radius)!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 9.sp,
                  color: isSelected
                      ? AppTheme.lagonaPureWhite.withValues(alpha: 0.8)
                      : AppTheme.neutral500,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    final hasSelection = _selectedTerritory != null;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.neutral50,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16.r)),
        border: Border(top: BorderSide(color: AppTheme.neutral200)),
      ),
      child: Row(
        children: [
          // Territory info (if selected)
          if (hasSelection)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _selectedHub != null
                        ? 'Business Hub: ${_selectedHub!.businessName}'
                        : 'Selected: ${_selectedTerritory!.municipality}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lagonaDeepBlack,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _selectedHub != null
                              ? 'BHCODE: ${_selectedTerritory!.bhcode} • ${_selectedTerritory!.bounds.radiusKm.toInt()}km territory'
                              : 'BHCODE: ${_selectedTerritory!.bhcode} • ${_selectedRadius.toInt()}km radius',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.neutral600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      if (_selectedHub != null) ...[
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4.r),
                            border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            'Active Hub',
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            )
          else
            Expanded(
              child: Text(
                'Search and select your municipality above',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.neutral600,
                ),
              ),
            ),

          SizedBox(width: 16.w),

          // Action buttons
          Row(
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppTheme.neutral600,
                    fontSize: 14.sp,
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              ElevatedButton(
                onPressed: hasSelection ? _confirmSelection : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lagonaPrimaryOrange,
                  foregroundColor: AppTheme.lagonaPureWhite,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                ),
                child: Text(
                  'Confirm Territory',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build the business hub list tab
  Widget _buildBusinessHubList() {
    if (_isLoadingHubs) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lagonaPrimaryOrange),
            ),
            SizedBox(height: 16.h),
            Text(
              'Loading Business Hubs...',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.neutral600,
              ),
            ),
          ],
        ),
      );
    }

    if (_allHubs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.business_center_outlined,
              size: 48.w,
              color: AppTheme.neutral300,
            ),
            SizedBox(height: 16.h),
            Text(
              'No Active Business Hubs Found',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.neutral600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'No business hubs are currently available for merchant registration.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppTheme.neutral500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Search and filter section
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.neutral50,
            border: Border(bottom: BorderSide(color: AppTheme.neutral200)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search business hubs...',
                    prefixIcon: Icon(Icons.search, size: 20.w),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(color: AppTheme.neutral300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                      borderSide: BorderSide(color: AppTheme.lagonaPrimaryOrange),
                    ),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  ),
                  style: TextStyle(fontSize: 14.sp),
                  onChanged: (value) {
                    // TODO: Implement hub search filtering
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                '${_allHubs.length} hubs',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppTheme.neutral600,
                ),
              ),
            ],
          ),
        ),

        // Business hub list
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            itemCount: _allHubs.length,
            itemBuilder: (context, index) {
              final hub = _allHubs[index];
              final isSelected = _selectedHub?.id == hub.id;

              return _buildBusinessHubCard(hub, isSelected);
            },
          ),
        ),
      ],
    );
  }

  /// Build individual business hub card
  Widget _buildBusinessHubCard(BusinessHubModel hub, bool isSelected) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectBusinessHub(hub),
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1)
                  : AppTheme.lagonaPureWhite,
              border: Border.all(
                color: isSelected
                    ? AppTheme.lagonaPrimaryOrange
                    : AppTheme.neutral200,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row with name and selection indicator
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hub.businessName,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? AppTheme.lagonaPrimaryOrange
                              : AppTheme.lagonaDeepBlack,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isSelected)
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppTheme.lagonaPrimaryOrange,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Icon(
                          Icons.check,
                          size: 16.w,
                          color: AppTheme.lagonaPureWhite,
                        ),
                      ),
                  ],
                ),

                SizedBox(height: 8.h),

                // Location info
                Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 16.w,
                      color: AppTheme.neutral500,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        '${hub.municipality}, ${hub.province}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppTheme.neutral600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                if (hub.managerName?.isNotEmpty == true) ...[
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      Icon(
                        Icons.person,
                        size: 16.w,
                        color: AppTheme.neutral500,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          hub.managerName!,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppTheme.neutral600,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ],

                SizedBox(height: 8.h),

                // Bottom row with BHCODE and commission rate
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // BHCODE
                    Flexible(
                      flex: 1,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: AppTheme.neutral100,
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Text(
                          hub.bhcode,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.neutral700,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ),

                    SizedBox(width: 8.w),

                    // Commission rate
                    Flexible(
                      flex: 1,
                      child: Text(
                        '${hub.commissionRate.toStringAsFixed(0)}% commission',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaPrimaryOrange,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handle business hub selection from list
  void _selectBusinessHub(BusinessHubModel hub) {
    // Check if the same hub is already selected
    if (_selectedHub?.id == hub.id) {
      // Just switch to map tab without re-animating
      _tabController.animateTo(1);
      return;
    }

    setState(() {
      _selectedHub = hub;
    });

    // Get hub coordinates
    final coords = hub.coordinates;
    if (coords != null) {
      final lat = coords['lat']?.toDouble() ?? 0.0;
      final lng = coords['lng']?.toDouble() ?? 0.0;
      final hubLocation = LatLng(lat, lng);

      // Switch to map tab and show selected hub
      _tabController.animateTo(1);

      // Update search field with hub location
      _searchController.text = '${hub.municipality}, ${hub.province}';

      // Create territory selection data from selected hub
      _selectedTerritory = TerritorySelectionData(
        municipality: hub.municipality,
        province: hub.province,
        coordinates: hubLocation,
        bounds: hub.territoryBounds,
        bhcode: hub.bhcode,
        hubName: hub.businessName,
        region: hub.region ?? '',
        barangay: hub.barangay ?? '',
        zone: hub.zone ?? '',
        district: hub.district ?? '',
        hierarchicalAddress: hub.hierarchicalAddress ?? '${hub.municipality}, ${hub.province}',
      );

      // Calculate optimal zoom for this hub's territory
      final zoom = _calculateOptimalZoom(hub.territoryBounds.radiusKm);

      // Delay camera animation to ensure map is ready after tab switch
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _animateCameraWithRetry(hubLocation, zoom);
      });

      // Update map display with hub marker and territory
      _updateMapDisplay(hubLocation);

      // Show confirmation message
      _showMessage('Selected: ${hub.businessName}');
    }
  }

  /// Handle business hub selection from map marker
  void _selectHubFromMap(BusinessHubModel hub) {
    // Check if the same hub is already selected
    if (_selectedHub?.id == hub.id) {
      // Hub already selected, no need to re-process
      return;
    }

    setState(() {
      _selectedHub = hub;
    });

    // Get hub coordinates
    final coords = hub.coordinates;
    if (coords != null) {
      final lat = coords['lat']?.toDouble() ?? 0.0;
      final lng = coords['lng']?.toDouble() ?? 0.0;
      final hubLocation = LatLng(lat, lng);

      // Update search field with hub location
      _searchController.text = '${hub.municipality}, ${hub.province}';

      // Create territory selection data from selected hub
      _selectedTerritory = TerritorySelectionData(
        municipality: hub.municipality,
        province: hub.province,
        coordinates: hubLocation,
        bounds: hub.territoryBounds,
        bhcode: hub.bhcode,
        hubName: hub.businessName,
        region: hub.region ?? '',
        barangay: hub.barangay ?? '',
        zone: hub.zone ?? '',
        district: hub.district ?? '',
        hierarchicalAddress: hub.hierarchicalAddress ?? '${hub.municipality}, ${hub.province}',
      );

      // Update map display with hub marker and territory boundary
      _updateMapDisplay(hubLocation);

      // Show confirmation message
      _showMessage('Selected: ${hub.businessName}');
    }
  }

  /// Safely animate camera to location with error handling
  void _animateCameraToLocation(LatLng location, [double zoom = 12.0]) {
    try {
      // Check if map controller is available and ready
      if (_mapController == null) {
        debugPrint('⚠️ [TERRITORY_MODAL] Map controller not ready for camera animation');
        return;
      }

      // Perform camera animation with error handling
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: location,
            zoom: zoom,
          ),
        ),
      ).catchError((error) {
        debugPrint('❌ [TERRITORY_MODAL] Camera animation failed: $error');
        // Animation failed, but don't crash the app - map markers will still be updated
      });
    } catch (e) {
      debugPrint('❌ [TERRITORY_MODAL] Error during camera animation: $e');
    }
  }

  /// Animate camera with retry logic for better reliability
  void _animateCameraWithRetry(LatLng location, double zoom, [int attempt = 0]) {
    const maxAttempts = 3;
    final delays = [100, 300, 500]; // Milliseconds

    if (_mapController == null) {
      if (attempt < maxAttempts) {
        debugPrint('⏳ [TERRITORY_MODAL] Map controller not ready, retry ${attempt + 1}/$maxAttempts');
        Future.delayed(Duration(milliseconds: delays[attempt]), () {
          _animateCameraWithRetry(location, zoom, attempt + 1);
        });
      } else {
        debugPrint('❌ [TERRITORY_MODAL] Failed to animate camera after $maxAttempts attempts');
      }
      return;
    }

    // Try to animate the camera
    _mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: location,
          zoom: zoom,
        ),
      ),
    ).then((_) {
      debugPrint('✅ [TERRITORY_MODAL] Camera centered on hub at zoom $zoom');
    }).catchError((error) {
      if (attempt < maxAttempts) {
        debugPrint('⏳ [TERRITORY_MODAL] Camera animation failed, retry ${attempt + 1}/$maxAttempts');
        Future.delayed(Duration(milliseconds: delays[attempt]), () {
          _animateCameraWithRetry(location, zoom, attempt + 1);
        });
      } else {
        debugPrint('❌ [TERRITORY_MODAL] Camera animation failed after $maxAttempts attempts: $error');
      }
    });
  }

  // Event handlers
  void _onSearchChanged(String query) {
    setState(() {
      _isSearchExpanded = query.isNotEmpty;
      _hasAutoSelected = false; // Reset auto-selection flag
    });

    // Cancel existing timer
    _searchTimer?.cancel();

    // Set up auto-selection timer (2 seconds after user stops typing)
    if (query.length >= 3) {
      _searchTimer = Timer(const Duration(seconds: 2), () {
        _performAutoSelection(query);
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _searchTimer?.cancel();
    setState(() {
      _isSearchExpanded = false;
      _selectedTerritory = null;
      _markers.clear();
      _circles.clear();
      _hasAutoSelected = false;
    });
  }

  /// Perform auto-selection when user stops typing
  Future<void> _performAutoSelection(String query) async {
    if (_hasAutoSelected || !mounted) return;

    // Get search results
    try {
      final searchResults = await ref.read(searchCitiesProvider(query).future);

      // Filter to municipality/city results
      final filteredPlaces = searchResults.where((place) {
        if (place is! PlaceAutocomplete) return false;
        final description = place.description?.toLowerCase() ?? '';
        return description.contains('city') ||
               description.contains('municipality') ||
               description.contains('philippines');
      }).toList();

      if (filteredPlaces.isNotEmpty) {
        PlaceAutocomplete? bestMatch;

        // Smart matching logic
        bestMatch = _findBestMatch(query, filteredPlaces);

        if (bestMatch != null) {
          _hasAutoSelected = true;
          await _onPlaceSelected(bestMatch);
          _showMessage('Auto-selected: ${bestMatch.structuredFormatting ?? bestMatch.description}');
        }
      }
    } catch (e) {
      // Auto-selection failed, but don't show error to user
    }
  }

  /// Find the best matching place from search results
  PlaceAutocomplete? _findBestMatch(String query, List<PlaceAutocomplete> places) {
    if (places.isEmpty) return null;

    // If only one result, auto-select it
    if (places.length == 1) {
      return places.first;
    }

    final queryLower = query.toLowerCase().trim();

    // Look for exact matches first
    for (final place in places) {
      final description = place.description?.toLowerCase() ?? '';
      final structuredName = place.structuredFormatting?.toLowerCase() ?? '';

      // Exact match with city/municipality name
      if (description.startsWith(queryLower) || structuredName.startsWith(queryLower)) {
        return place;
      }
    }

    // Look for partial matches
    for (final place in places) {
      final description = place.description?.toLowerCase() ?? '';
      if (description.contains(queryLower)) {
        return place;
      }
    }

    // If no perfect match, return first result from high-quality results
    return places.first;
  }

  Future<void> _onPlaceSelected(PlaceAutocomplete place) async {
    final territoryService = ref.read(territoryServiceProvider);

    // Get place details
    final details = await territoryService.getPlaceDetails(place.placeId);
    if (details == null) return;

    // Update search field
    _searchController.text = '${details.municipality ?? details.name}, ${details.province ?? ''}';

    // Generate BHCODE
    final bhcode = await territoryService.generateBHCode(
      details.municipality ?? details.name,
    );

    // Validate Business Hub and get details
    final businessHub = await _businessHubService.getActiveBusinessHub(
      details.municipality ?? details.name,
      details.province ?? '',
    );

    if (businessHub == null) {
      _showMessage('No active Business Hub found for this territory. Please select a different location.');
      return;
    }

    // Create territory bounds
    final bounds = territoryService.createRadiusTerritory(
      details.location.latitude,
      details.location.longitude,
      _selectedRadius,
    );

    // Create territory selection data
    _selectedTerritory = TerritorySelectionData(
      municipality: details.municipality ?? details.name,
      province: details.province ?? '',
      coordinates: details.location,
      bounds: bounds,
      bhcode: bhcode,
      hubName: businessHub.businessName, // Use actual business hub name
      region: details.region ?? '',
      barangay: details.barangay ?? '',
      zone: details.zone ?? '',
      district: details.district ?? '',
      hierarchicalAddress: details.hierarchicalAddress,
    );

    // Move map to location
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: details.location,
          zoom: 12.0,
        ),
      ),
    );

    // Update map display
    _updateMapDisplay(details.location);

    setState(() {
      _isSearchExpanded = false;
    });
  }

  void _selectRadius(double radius) {
    setState(() {
      _selectedRadius = radius;
    });

    // Synchronize territory data with new radius
    if (_selectedTerritory != null) {
      final territoryService = ref.read(territoryServiceProvider);
      final bounds = territoryService.createRadiusTerritory(
        _selectedTerritory!.coordinates.latitude,
        _selectedTerritory!.coordinates.longitude,
        radius,
      );

      // Update territory data with new bounds and radius
      _selectedTerritory = _selectedTerritory!.copyWith(bounds: bounds);

      // Update territory provider state to sync with modal changes
      ref.read(territorySelectionProvider.notifier).setTerritoryBounds(bounds);

      // Update visual display
      _updateRadiusDisplay();
    }
  }

  Future<void> _getCurrentLocation() async {
    final territoryService = ref.read(territoryServiceProvider);

    try {
      setState(() {
        _isLoadingLocation = true;
      });

      // Get current GPS position
      final position = await territoryService.getCurrentLocation();

      if (position != null) {
        final latLng = LatLng(position.latitude, position.longitude);

        // Move map to current location
        _mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(target: latLng, zoom: 12.0),
          ),
        );

        // Reverse geocode to get address
        final placeDetails = await territoryService.getDetailedAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );

        // Create territory selection even if municipality is not perfectly detected
        String municipalityName = '';
        String provinceName = '';
        String hierarchicalAddress = '';
        BusinessHubModel? businessHub;

        if (placeDetails != null && placeDetails.municipality != null) {
          // Best case: Complete municipal data available
          municipalityName = placeDetails.municipality!;
          provinceName = placeDetails.province ?? '';
          hierarchicalAddress = placeDetails.hierarchicalAddress;
          _showMessage('Location detected: $municipalityName');

          // Try to get business hub for GPS location
          businessHub = await _businessHubService.getActiveBusinessHub(
            municipalityName,
            provinceName,
          );
        } else {
          // Fallback: Create provisional territory from GPS coordinates
          municipalityName = 'GPS Location ${latLng.latitude.toStringAsFixed(3)}, ${latLng.longitude.toStringAsFixed(3)}';
          provinceName = 'Philippines'; // Default to Philippines
          hierarchicalAddress = 'GPS coordinates: ${latLng.latitude.toStringAsFixed(6)}, ${latLng.longitude.toStringAsFixed(6)}';
          _showMessage('GPS location detected. You can refine this by searching for your municipality.');
        }

        // Always create territory selection (either from detected location or GPS fallback)
        _searchController.text = '$municipalityName, $provinceName';

        // Generate BHCODE
        final bhcode = await territoryService.generateBHCode(municipalityName);

        // Create territory bounds
        final bounds = territoryService.createRadiusTerritory(
          latLng.latitude,
          latLng.longitude,
          _selectedRadius,
        );

        // Create territory selection data
        _selectedTerritory = TerritorySelectionData(
          municipality: municipalityName,
          province: provinceName,
          coordinates: latLng,
          bounds: bounds,
          bhcode: bhcode,
          hubName: businessHub?.businessName ?? '', // Use actual business hub name if available
          region: placeDetails?.region ?? '',
          barangay: placeDetails?.barangay ?? '',
          zone: placeDetails?.zone ?? '',
          district: placeDetails?.district ?? '',
          hierarchicalAddress: hierarchicalAddress,
        );

        // Update map display
        _updateMapDisplay(latLng);

        // Update state to show territory is selected
        setState(() {});
      } else {
        _showMessage('Location access denied. Please search manually.');
      }
    } catch (e) {
      _showMessage('Error getting location. Please search manually.');
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  void _updateMapDisplay(LatLng position) {
    setState(() {
      _markers.clear();
      _circles.clear();

      // If we have a selected business hub, show all hub markers with selected one highlighted
      if (_selectedHub != null) {
        // Add markers for all business hubs
        for (final hub in _allHubs) {
          final coordinates = hub.coordinates;
          if (coordinates != null && coordinates['lat'] != null && coordinates['lng'] != null) {
            final latLng = LatLng(coordinates['lat'].toDouble(), coordinates['lng'].toDouble());
            final isSelected = hub.id == _selectedHub!.id;

            _markers.add(
              Marker(
                markerId: MarkerId(hub.id),
                position: latLng,
                icon: isSelected
                    ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange)
                    : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
                infoWindow: InfoWindow(
                  title: hub.businessName + (isSelected ? ' (Selected)' : ''),
                  snippet: '${hub.municipality}, ${hub.province} • ${hub.managerName ?? "No manager"}',
                ),
                onTap: () => _selectHubFromMap(hub),
              ),
            );
          }
        }

        // Show selected hub's territory boundary
        if (_selectedTerritory != null) {
          _circles.add(
            Circle(
              circleId: const CircleId('hub_territory'),
              center: position,
              radius: _selectedTerritory!.bounds.radiusKm * 1000, // Convert km to meters
              fillColor: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.15),
              strokeColor: AppTheme.lagonaPrimaryOrange,
              strokeWidth: 2,
            ),
          );
        }
      } else {
        // Manual territory selection - show single marker
        _markers.add(
          Marker(
            markerId: const MarkerId('selected_location'),
            position: position,
            infoWindow: InfoWindow(
              title: _selectedTerritory?.municipality ?? 'Selected Location',
              snippet: _selectedTerritory?.province ?? '',
            ),
          ),
        );
        _updateRadiusDisplay();
      }
    });
  }

  void _updateRadiusDisplay() {
    if (_selectedTerritory == null) return;

    setState(() {
      _circles.clear();
      _circles.add(
        Circle(
          circleId: const CircleId('territory_radius'),
          center: _selectedTerritory!.coordinates,
          radius: _selectedRadius * 1000, // Convert km to meters
          fillColor: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.15),
          strokeColor: AppTheme.lagonaPrimaryOrange,
          strokeWidth: 2,
        ),
      );
    });
  }

  void _confirmSelection() {
    if (_selectedTerritory != null) {
      // Sync territory data with provider before confirming
      final territoryProvider = ref.read(territorySelectionProvider.notifier);

      // Create PlaceDetails from current territory for provider compatibility
      final placeDetails = PlaceDetails(
        name: _selectedTerritory!.municipality,
        formattedAddress: _selectedTerritory!.hierarchicalAddress,
        location: _selectedTerritory!.coordinates,
        municipality: _selectedTerritory!.municipality,
        province: _selectedTerritory!.province,
        region: _selectedTerritory!.region,
        barangay: _selectedTerritory!.barangay,
        zone: _selectedTerritory!.zone,
        district: _selectedTerritory!.district,
      );

      // Update provider state with complete territory data
      territoryProvider.setSelectedPlace(placeDetails);
      territoryProvider.setTerritoryBounds(_selectedTerritory!.bounds);
      territoryProvider.setBHCode(_selectedTerritory!.bhcode);

      // Call widget callback if provided
      if (widget.onTerritorySelected != null) {
        widget.onTerritorySelected!(_selectedTerritory!);
      }

      // Return territory data and close modal
      Navigator.of(context).pop(_selectedTerritory);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Get radius recommendation text for merchants
  String? _getRadiusRecommendation(double radius) {
    switch (radius.toInt()) {
      case 2:
        return 'Dense Urban';
      case 3:
        return 'Recommended';
      case 5:
        return 'Suburban';
      case 10:
        return 'Wide Area';
      case 15:
        return 'Extended';
      default:
        return null;
    }
  }

}