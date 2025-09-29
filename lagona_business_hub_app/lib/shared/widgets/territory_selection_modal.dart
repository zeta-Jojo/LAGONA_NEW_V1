import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/territory/territory_provider.dart' hide TerritorySelectionData;
import '../../services/territory/territory_service.dart';
import '../../models/business/business_hub_model.dart';
import '../models/territory_selection_data.dart';
import '../models/business_hub_location.dart';
import '../models/territory_selection_result.dart';
import '../models/location_data.dart';
import '../services/location_validation_service.dart';
import '../../services/territory/territory_radius_service.dart';

/// Streamlined territory selection modal that replaces the complex multi-screen flow
/// Simple, direct approach: Search + Map + Single Confirm button
class TerritorySelectionModal extends ConsumerStatefulWidget {
  final Function(TerritorySelectionResult)? onTerritorySelected;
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

class _TerritorySelectionModalState extends ConsumerState<TerritorySelectionModal> {
  final _searchController = TextEditingController();
  GoogleMapController? _mapController;
  LocationValidationService? _locationService;
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};

  bool _isSearchExpanded = false;
  bool _isLoadingLocation = false;
  bool _isLoadingBusinessHubs = true; // Loading state for Business Hubs
  TerritoryRadiusOption? _selectedRadiusOption; // Database-driven radius option
  List<TerritoryRadiusOption> _radiusOptions = []; // Available radius options

  TerritorySelectionData? _selectedTerritory;
  BusinessHubLocation? _validatedLocation; // Enhanced location with Plus Code
  List<Map<String, dynamic>> _existingBusinessHubs = []; // Store existing Business Hubs
  bool _isValidatingLocation = false; // Location validation state

  // Auto-selection logic
  Timer? _searchTimer;
  bool _hasAutoSelected = false;

  // Philippines center coordinates
  static const LatLng _philippinesCenter = LatLng(12.8797, 121.7740);

  @override
  void initState() {
    super.initState();
    _locationService = LocationValidationService(googleApiKey: 'AIzaSyCxDy_j6d_ihjneRAXhWvASUGcnt7tfSDw'); // Use your API key
    _initializeFromWidget();
    _loadExistingBusinessHubs();
    _loadRadiusOptions();
  }

  void _initializeFromWidget() {
    if (widget.initialMunicipality != null && widget.initialProvince != null) {
      _searchController.text = '${widget.initialMunicipality}, ${widget.initialProvince}';
    }
    if (widget.initialSelection != null) {
      _selectedTerritory = widget.initialSelection;
      // Note: _selectedRadiusOption will be set when radius options are loaded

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
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _selectedTerritory!.coordinates,
          zoom: 12.0,
        ),
      ),
    );

    // Update map display with existing territory
    _updateMapDisplay(_selectedTerritory!.coordinates);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchTimer?.cancel();
    super.dispose();
  }

  /// Load radius options from database
  Future<void> _loadRadiusOptions() async {
    debugPrint('🔄 [TERRITORY_MODAL] Loading radius options from database...');
    try {
      final radiusService = ref.read(territoryRadiusServiceProvider);
      debugPrint('🔄 [TERRITORY_MODAL] Got radius service, calling getActiveRadiusOptions...');
      final options = await radiusService.getActiveRadiusOptions();
      debugPrint('🔄 [TERRITORY_MODAL] Got options, calling getDefaultRadiusOption...');
      final defaultOption = await radiusService.getDefaultRadiusOption();

      debugPrint('✅ [TERRITORY_MODAL] Loaded ${options.length} radius options:');
      for (final option in options) {
        debugPrint('   - ${option.displayName} (${option.radiusKm}km) ${option.isDefault ? "[DEFAULT]" : ""}');
      }

      debugPrint('🔄 [TERRITORY_MODAL] Setting state with loaded options...');
      setState(() {
        _radiusOptions = options;
        if (defaultOption != null) {
          _selectedRadiusOption = defaultOption;
          debugPrint('🎯 [TERRITORY_MODAL] Selected default option: ${defaultOption.displayName}');
        } else if (options.isNotEmpty) {
          // Try to find a default option, or use the first one
          final defaultOpt = options.where((option) => option.isDefault);
          _selectedRadiusOption = defaultOpt.isNotEmpty ? defaultOpt.first : options.first;
          debugPrint('🎯 [TERRITORY_MODAL] Selected fallback option: ${_selectedRadiusOption!.displayName}');
        }
      });
      debugPrint('✅ [TERRITORY_MODAL] State updated with ${_radiusOptions.length} options');

      // If we have an initial selection, try to match its radius
      if (widget.initialSelection != null && _radiusOptions.isNotEmpty) {
        final existingRadius = widget.initialSelection!.bounds.radiusKm;
        final matchingOption = _radiusOptions.firstWhere(
          (option) => option.radiusKm == existingRadius,
          orElse: () => _selectedRadiusOption!,
        );
        setState(() {
          _selectedRadiusOption = matchingOption;
        });
        debugPrint('🎯 [TERRITORY_MODAL] Matched initial radius to: ${matchingOption.displayName}');
      }
    } catch (e, stackTrace) {
      debugPrint('⚠️ [TERRITORY_MODAL] Error loading radius options: $e');
      debugPrint('⚠️ [TERRITORY_MODAL] Stack trace: $stackTrace');
      // Use fallback options if database load fails
      _setFallbackRadiusOptions();
    }
  }

  /// Set fallback radius options if database is unavailable (matches database schema)
  void _setFallbackRadiusOptions() {
    debugPrint('🔄 [TERRITORY_MODAL] Setting fallback radius options...');
    setState(() {
      _radiusOptions = [
        const TerritoryRadiusOption(
          id: 'fallback-2km',
          radiusKm: 2.0,
          displayName: '2km',
          description: 'Small coverage area',
          isDefault: false,
          isActive: true,
          sortOrder: 1,
        ),
        const TerritoryRadiusOption(
          id: 'fallback-5km',
          radiusKm: 5.0,
          displayName: '5km',
          description: 'Standard coverage area',
          isDefault: true,
          isActive: true,
          sortOrder: 2,
        ),
        const TerritoryRadiusOption(
          id: 'fallback-10km',
          radiusKm: 10.0,
          displayName: '10km',
          description: 'Extended coverage area',
          isDefault: false,
          isActive: true,
          sortOrder: 3,
        ),
        const TerritoryRadiusOption(
          id: 'fallback-15km',
          radiusKm: 15.0,
          displayName: '15km',
          description: 'Wide coverage area',
          isDefault: false,
          isActive: true,
          sortOrder: 4,
        ),
        const TerritoryRadiusOption(
          id: 'fallback-20km',
          radiusKm: 20.0,
          displayName: '20km',
          description: 'Maximum coverage area',
          isDefault: false,
          isActive: true,
          sortOrder: 5,
        ),
      ];
      _selectedRadiusOption = _radiusOptions.firstWhere((option) => option.isDefault);
    });
    debugPrint('✅ [TERRITORY_MODAL] Set ${_radiusOptions.length} fallback options, selected: ${_selectedRadiusOption!.displayName}');
  }

  @override
  Widget build(BuildContext context) {
    // Calculate responsive modal height based on screen size
    final screenHeight = MediaQuery.of(context).size.height;
    final modalHeight = (screenHeight * 0.85).clamp(600.h, 750.h); // 85% of screen height, min 600h, max 750h

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(12.w), // Slightly reduced padding for more space
      child: Container(
        width: double.infinity,
        height: modalHeight, // Increased from 500.h to responsive height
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

            // Main content: Search + Map
            Expanded(
              child: Stack(
                children: [
                  // Google Map
                  _buildGoogleMap(),

                  // Search overlay (top)
                  _buildSearchOverlay(),

                  // Custom Zoom Controls (bottom left)
                  _buildCustomZoomControls(),

                  // Radius selector (when location selected)
                  if (_selectedTerritory != null)
                    Builder(
                      builder: (context) {
                        debugPrint('🎯 [TERRITORY_MODAL] Building radius selector - territory selected: ${_selectedTerritory?.municipality}');
                        return _buildRadiusSelector();
                      },
                    )
                  else
                    Builder(
                      builder: (context) {
                        debugPrint('🚫 [TERRITORY_MODAL] Radius selector hidden - no territory selected');
                        return const SizedBox.shrink();
                      },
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
          // Load Business Hubs after map is ready if not already loaded
          if (_existingBusinessHubs.isEmpty && !_isLoadingBusinessHubs) {
            _loadExistingBusinessHubs();
          }
        },
        onTap: _onMapTapped, // Handle map taps for new territory creation
        mapType: MapType.normal,
        zoomControlsEnabled: false, // Disable default zoom controls
        mapToolbarEnabled: false,
        myLocationButtonEnabled: false,
        compassEnabled: true,
        padding: EdgeInsets.only(
          top: 80.h, // Space for search overlay
          bottom: 80.h, // Space for footer
          left: 90.w, // Increased space for custom zoom controls on the left
          right: 160.w, // Space to avoid radius selector overlap
        ),
      ),
    );
  }

  Widget _buildSearchOverlay() {
    return Positioned(
      top: 16.h,
      left: 16.w,
      right: 16.w,
      child: Column(
        children: [
          // Search field
          Container(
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
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: _isLoadingLocation
                    ? 'Getting your location...'
                    : 'Search municipality or city...',
                hintStyle: TextStyle(
                  color: AppTheme.neutral500,
                  fontSize: 14.sp,
                ),
                prefixIcon: _isLoadingLocation
                    ? Padding(
                        padding: EdgeInsets.all(12.w),
                        child: SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: const CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : Icon(Icons.search, color: AppTheme.neutral400),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_searchController.text.isNotEmpty && !_isLoadingLocation)
                      IconButton(
                        icon: Icon(Icons.clear, size: 20, color: AppTheme.neutral400),
                        onPressed: _clearSearch,
                      ),
                    IconButton(
                      icon: Icon(
                        Icons.my_location,
                        color: AppTheme.lagonaPrimaryOrange,
                        size: 20.w,
                      ),
                      onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                    ),
                  ],
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              ),
              onChanged: _onSearchChanged,
              enabled: !_isLoadingLocation,
            ),
          ),

          // Search results
          if (_isSearchExpanded) _buildSearchResults(),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Consumer(
      builder: (context, ref, child) {
        final searchQuery = _searchController.text;
        if (searchQuery.isEmpty) return const SizedBox.shrink();

        final searchResults = ref.watch(searchCitiesProvider(searchQuery));

        return searchResults.when(
          data: (places) => _buildPlacesList(places),
          loading: () => _buildLoadingResults(),
          error: (error, stack) => _buildErrorResults(),
        );
      },
    );
  }

  Widget _buildPlacesList(List<PlaceAutocomplete> places) {
    final filteredPlaces = places.where((place) {
      final description = place.description.toLowerCase();
      return description.contains('city') ||
             description.contains('municipality') ||
             description.contains('philippines');
    }).toList();

    if (filteredPlaces.isEmpty) {
      return Container(
        margin: EdgeInsets.only(top: 8.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppTheme.lagonaPureWhite,
          borderRadius: BorderRadius.circular(8.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          'No municipalities found. Try a different search.',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppTheme.neutral600,
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.only(top: 8.h),
      constraints: BoxConstraints(maxHeight: 150.h),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: filteredPlaces.length.clamp(0, 4), // Show max 4 results
        separatorBuilder: (context, index) => Divider(
          height: 1.h,
          color: AppTheme.neutral200,
        ),
        itemBuilder: (context, index) {
          final place = filteredPlaces[index];
          return ListTile(
            leading: Icon(
              Icons.location_city,
              color: AppTheme.lagonaPrimaryOrange,
              size: 20.w,
            ),
            title: Text(
              place.structuredFormatting ?? place.description,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            onTap: () => _onPlaceSelected(place),
            dense: true,
          );
        },
      ),
    );
  }

  Widget _buildLoadingResults() {
    return Container(
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 16.w,
            height: 16.w,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12.w),
          Text(
            'Searching...',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppTheme.neutral600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorResults() {
    return Container(
      margin: EdgeInsets.only(top: 8.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            size: 16.w,
            color: Colors.red,
          ),
          SizedBox(width: 12.w),
          Text(
            'Error loading results. Please try again.',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  /// Build custom zoom controls positioned at bottom left
  Widget _buildCustomZoomControls() {
    return Positioned(
      left: 16.w,
      bottom: 16.h,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Zoom In Button
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: AppTheme.lagonaPureWhite,
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(color: AppTheme.neutral300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(4.r),
                onTap: () async {
                  if (_mapController != null) {
                    _mapController!.animateCamera(CameraUpdate.zoomIn());
                  }
                },
                child: Icon(
                  Icons.add,
                  size: 24.w,
                  color: AppTheme.neutral700,
                ),
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Zoom Out Button
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: AppTheme.lagonaPureWhite,
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(color: AppTheme.neutral300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(4.r),
                onTap: () async {
                  if (_mapController != null) {
                    _mapController!.animateCamera(CameraUpdate.zoomOut());
                  }
                },
                child: Icon(
                  Icons.remove,
                  size: 24.w,
                  color: AppTheme.neutral700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadiusSelector() {
    debugPrint('🎯 [TERRITORY_MODAL] Building radius selector with ${_radiusOptions.length} options');
    return Positioned(
      right: 16.w,
      top: 90.h,   // Adjusted from 100.h to give more space
      bottom: 140.h, // Added bottom constraint to prevent overflow
      child: Container(
        width: 150.w,  // Fixed width instead of maxWidth constraint for better consistency
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppTheme.lagonaPureWhite,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(  // Add border for better definition
            color: AppTheme.neutral200,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),  // Slightly stronger shadow
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.adjust,
                  size: 14.w,
                  color: AppTheme.lagonaPrimaryOrange,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'Service Radius',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.lagonaDeepBlack,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            if (_radiusOptions.isEmpty) ...[
              // Improved loading state
              Center(
                child: Column(
                  children: [
                    SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(AppTheme.lagonaPrimaryOrange),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Loading options...',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppTheme.neutral600,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Display radius options with scroll capability
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Column(
                        children: _radiusOptions.map((option) =>
                          Padding(
                            padding: EdgeInsets.only(bottom: 6.h),  // Slightly more spacing
                            child: _buildRadiusButton(option),
                          )
                        ).toList(),
                      ),
                      // Add helper text
                      SizedBox(height: 8.h),
                      Text(
                        'Select coverage area',
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppTheme.neutral500,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRadiusButton(TerritoryRadiusOption option) {
    debugPrint('🔴 [TERRITORY_MODAL] Building radius button for: ${option.displayName} (${option.radiusKm}km)');
    final isSelected = _selectedRadiusOption?.id == option.id;
    debugPrint('🔴 [TERRITORY_MODAL] Button isSelected: $isSelected, current selected: ${_selectedRadiusOption?.displayName}');

    return InkWell(
      onTap: () => _selectRadiusOption(option),
      borderRadius: BorderRadius.circular(6.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lagonaPrimaryOrange
              : AppTheme.lagonaPureWhite,  // Changed from neutral100 to white for better visibility
          borderRadius: BorderRadius.circular(6.r),
          border: Border.all(
            color: isSelected
                ? AppTheme.lagonaPrimaryOrange
                : AppTheme.neutral400,  // Changed from neutral300 to neutral400 for better contrast
            width: isSelected ? 2 : 1.5,  // Increased border width for visibility
          ),
          // Add subtle shadow for unselected buttons to improve depth perception
          boxShadow: isSelected ? [] : [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          option.displayName,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? AppTheme.lagonaPureWhite
                : AppTheme.lagonaDeepBlack,  // Changed from neutral700 to DeepBlack for better contrast
          ),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Territory info section (if selected)
          if (hasSelection) ...[
            _buildTerritoryInfo(),
            SizedBox(height: 16.h),
          ] else ...[
            Container(
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: Text(
                'Search and select your municipality above',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.neutral600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
          ],

          // Action buttons row
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppTheme.neutral600,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 12.w),

              Expanded(
                flex: 2,
                child: ElevatedButton(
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
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTerritoryInfo() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle,
                size: 16.w,
                color: Colors.green,
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  'Selected: ${_selectedTerritory!.municipality}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            'BHCODE: ${_selectedTerritory!.bhcode} • ${_selectedRadiusOption?.displayName ?? "5km"} radius',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppTheme.neutral600,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          // Display Plus Code if available
          if (_validatedLocation?.plusCode != null) ...[
            SizedBox(height: 4.h),
            Row(
              children: [
                Icon(
                  Icons.code,
                  size: 12.w,
                  color: AppTheme.lagonaPrimaryOrange,
                ),
                SizedBox(width: 4.w),
                Flexible(
                  child: Text(
                    'Plus Code: ${_validatedLocation!.plusCodeShort}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppTheme.lagonaPrimaryOrange,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ],
          // Show validation status
          if (_isValidatingLocation) ...[
            SizedBox(height: 4.h),
            Row(
              children: [
                SizedBox(
                  width: 12.w,
                  height: 12.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(AppTheme.lagonaPrimaryOrange),
                  ),
                ),
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    'Generating...',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppTheme.lagonaPrimaryOrange,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// Load existing active Business Hubs from database and display as markers
  Future<void> _loadExistingBusinessHubs() async {
    debugPrint('🔍 [TERRITORY_MODAL] Loading existing business hubs...');

    try {
      setState(() {
        _isLoadingBusinessHubs = true;
      });

      debugPrint('📡 [TERRITORY_MODAL] Executing database query for active business hubs...');

      // Use the optimized active_business_hubs view to avoid foreign key relationship issues
      final response = await Supabase.instance.client
          .from('active_business_hubs')
          .select('*')
          .order('created_at');

      if (!mounted) {
        debugPrint('⚠️ [TERRITORY_MODAL] Widget unmounted during query - aborting');
        return;
      }

      debugPrint('✅ [TERRITORY_MODAL] Query successful: ${response.length} active business hubs found');

      _existingBusinessHubs = List<Map<String, dynamic>>.from(response);

      // Log hub details for debugging
      for (var i = 0; i < _existingBusinessHubs.length && i < 3; i++) {
        final hub = _existingBusinessHubs[i];
        debugPrint('   Hub ${i + 1}: ${hub['name']} (${hub['bhcode']}) in ${hub['municipality']}, ${hub['province']}');
      }

      // Display Business Hub markers on the map
      debugPrint('🗺️ [TERRITORY_MODAL] Creating map markers for ${_existingBusinessHubs.length} business hubs...');
      _displayBusinessHubMarkers();

      setState(() {
        _isLoadingBusinessHubs = false;
      });

    } on PostgrestException catch (e) {
      debugPrint('💥 [TERRITORY_MODAL] PostgrestException (Database Error):');
      debugPrint('   - Code: ${e.code}');
      debugPrint('   - Message: ${e.message}');
      debugPrint('   - Details: ${e.details}');
      debugPrint('   - Hint: ${e.hint}');

      if (mounted) {
        setState(() {
          _isLoadingBusinessHubs = false;
        });

        // Try fallback query strategy
        debugPrint('🔄 [TERRITORY_MODAL] Attempting fallback query strategy...');
        await _loadExistingBusinessHubsFallback();

        // Show user-friendly error message
        final userMessage = _getBusinessHubErrorMessage(e);
        _showMessage(userMessage);
      }

    } catch (e, stackTrace) {
      debugPrint('💥 [TERRITORY_MODAL] Unexpected Exception:');
      debugPrint('   - Type: ${e.runtimeType}');
      debugPrint('   - Message: $e');
      debugPrint('   - Stack trace: $stackTrace');

      if (mounted) {
        setState(() {
          _isLoadingBusinessHubs = false;
        });

        // Try fallback query strategy
        debugPrint('🔄 [TERRITORY_MODAL] Attempting fallback query after unexpected error...');
        await _loadExistingBusinessHubsFallback();

        // Check for common error patterns
        String userMessage;
        final errorString = e.toString().toLowerCase();

        if (errorString.contains('connection') || errorString.contains('network')) {
          userMessage = 'Network connection error. Territory selection will continue to work.';
        } else if (errorString.contains('timeout')) {
          userMessage = 'Request timed out loading existing hubs. You can still select your territory.';
        } else if (errorString.contains('permission') || errorString.contains('auth')) {
          userMessage = 'Permission error loading existing hubs. Territory selection will continue to work.';
        } else {
          userMessage = 'Unable to load existing business hubs. Territory selection will continue to work.';
        }

        _showMessage(userMessage);
      }
    }
  }

  /// Fallback strategy for loading business hubs when main query fails
  Future<void> _loadExistingBusinessHubsFallback() async {
    debugPrint('🔄 [TERRITORY_MODAL] Executing fallback query strategy...');

    try {
      // Simplified query without user joins to avoid relationship issues
      final response = await Supabase.instance.client
          .from('business_hubs')
          .select('id, bhcode, name, municipality, province, coordinates, territory_boundaries, created_at')
          .order('created_at');

      if (!mounted) return;

      debugPrint('✅ [TERRITORY_MODAL] Fallback query successful: ${response.length} business hubs found');

      _existingBusinessHubs = List<Map<String, dynamic>>.from(response);
      _displayBusinessHubMarkers();

    } catch (e) {
      debugPrint('💥 [TERRITORY_MODAL] Fallback query also failed: $e');
      // Ensure empty list so territory selection can continue
      if (mounted) {
        _existingBusinessHubs = [];
      }
    }
  }

  /// Get user-friendly error message for PostgreSQL database errors
  String _getBusinessHubErrorMessage(PostgrestException e) {
    switch (e.code) {
      case 'PGRST201':
        return 'Database relationship error. The territory map will work without showing existing hubs.';
      case '42P01':
        return 'Database table not found. Please contact support.';
      case 'PGRST116':
        return 'No permission to view existing hubs. You can still select your territory.';
      case '23503':
        return 'Database constraint error. Territory selection will continue to work.';
      case '42703':
        return 'Database schema error. Territory selection will continue to work.';
      default:
        return 'Unable to load existing business hubs (${e.code}). Territory selection will continue to work.';
    }
  }

  /// Display existing Business Hub markers on the map
  void _displayBusinessHubMarkers() {
    final hubMarkers = _existingBusinessHubs.map((hub) {
      final coordinates = hub['coordinates'] as Map<String, dynamic>;
      final position = LatLng(
        coordinates['lat'] as double,
        coordinates['lng'] as double,
      );

      return Marker(
        markerId: MarkerId('business_hub_${hub['id']}'),
        position: position,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        infoWindow: InfoWindow(
          title: hub['name'] as String,
          snippet: 'BHCODE: ${hub['bhcode']} • Tap to select',
          onTap: () => _selectExistingBusinessHub(hub),
        ),
        onTap: () => _selectExistingBusinessHub(hub),
      );
    }).toSet();

    setState(() {
      // Clear existing markers and add Business Hub markers
      _markers.clear();
      _markers.addAll(hubMarkers);
    });
  }

  /// Handle selection of an existing Business Hub
  void _selectExistingBusinessHub(Map<String, dynamic> hubData) {
    final coordinates = hubData['coordinates'] as Map<String, dynamic>;
    final territoryBoundaries = hubData['territory_boundaries'] as Map<String, dynamic>?;

    final position = LatLng(
      coordinates['lat'] as double,
      coordinates['lng'] as double,
    );

    // Create territory selection from existing Business Hub data
    _selectedTerritory = TerritorySelectionData(
      municipality: hubData['municipality'] as String,
      province: hubData['province'] as String,
      coordinates: position,
      bhcode: hubData['bhcode'] as String,
      bounds: territoryBoundaries != null
          ? TerritoryBounds.fromJson(territoryBoundaries)
          : TerritoryBounds(
              centerLat: coordinates['lat'] as double,
              centerLng: coordinates['lng'] as double,
              radiusKm: 5.0, // Default radius
              polygonPoints: null,
            ),
      region: '', // Will be populated if available
      barangay: '',
      zone: '',
      district: '',
      hierarchicalAddress: '${hubData['municipality']}, ${hubData['province']}',
    );

    // Update radius from existing territory
    if (territoryBoundaries != null && territoryBoundaries['radiusKm'] != null) {
      final existingRadius = (territoryBoundaries['radiusKm'] as num).toDouble();
      final matchingOption = _radiusOptions.firstWhere(
        (option) => option.radiusKm == existingRadius,
        orElse: () => _selectedRadiusOption ?? _radiusOptions.first,
      );
      setState(() {
        _selectedRadiusOption = matchingOption;
      });
    }

    // Update search field
    _searchController.text = '${hubData['municipality']}, ${hubData['province']}';

    // Move map to selected Business Hub
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position,
          zoom: 12.0,
        ),
      ),
    );

    // Update map display with selection
    _updateMapDisplay(position);

    // Show confirmation message
    _showMessage('Selected existing Business Hub: ${hubData['name']}');

    setState(() {
      _isSearchExpanded = false;
    });
  }

  /// Handle map tap for creating new territories
  void _onMapTapped(LatLng position) {
    // Check if tapped location is near an existing Business Hub
    final nearbyHub = _findNearbyBusinessHub(position);

    if (nearbyHub != null) {
      // Suggest selecting existing Business Hub instead
      _showMessage('Business Hub "${nearbyHub['name']}" is already in this area. Tap the orange marker to select it.');

      // Highlight the nearby Business Hub by animating to it
      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              nearbyHub['coordinates']['lat'] as double,
              nearbyHub['coordinates']['lng'] as double,
            ),
            zoom: 14.0,
          ),
        ),
      );
      return;
    }

    // Allow creating new territory at tapped location
    _createNewTerritoryAtPosition(position);
  }

  /// Find nearby Business Hub within 10km of given position
  Map<String, dynamic>? _findNearbyBusinessHub(LatLng position) {
    const double proximityThresholdKm = 10.0; // 10km threshold for conflicts

    for (final hub in _existingBusinessHubs) {
      final hubCoords = hub['coordinates'] as Map<String, dynamic>;
      final hubPosition = LatLng(
        hubCoords['lat'] as double,
        hubCoords['lng'] as double,
      );

      final distance = _calculateDistance(position, hubPosition);
      if (distance <= proximityThresholdKm) {
        return hub;
      }
    }
    return null;
  }

  /// Calculate distance between two LatLng points in kilometers
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadiusKm = 6371.0;

    final lat1Rad = point1.latitude * (3.14159 / 180.0);
    final lat2Rad = point2.latitude * (3.14159 / 180.0);
    final deltaLatRad = (point2.latitude - point1.latitude) * (3.14159 / 180.0);
    final deltaLngRad = (point2.longitude - point1.longitude) * (3.14159 / 180.0);

    final a = (sin(deltaLatRad / 2) * sin(deltaLatRad / 2)) +
        (cos(lat1Rad) * cos(lat2Rad) * sin(deltaLngRad / 2) * sin(deltaLngRad / 2));
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadiusKm * c;
  }

  /// Import required math functions
  double sin(double value) => math.sin(value);
  double cos(double value) => math.cos(value);
  double sqrt(double value) => math.sqrt(value);
  double atan2(double y, double x) => math.atan2(y, x);

  /// Validate territory location with Plus Code generation
  Future<void> _validateTerritoryLocation(LatLng position, TerritorySelectionData territory) async {
    if (_locationService == null) return;

    setState(() {
      _isValidatingLocation = true;
      _validatedLocation = null;
    });

    try {
      debugPrint('🔍 [TERRITORY_VALIDATION] Starting Plus Code generation for: $position');

      final validatedLocation = await _locationService!.validateBusinessHubLocation(
        coordinates: position,
        territory: territory,
      );

      setState(() {
        _validatedLocation = validatedLocation;
        _isValidatingLocation = false;
      });

      if (validatedLocation != null) {
        debugPrint('✅ [TERRITORY_VALIDATION] Generated Plus Code: ${validatedLocation.plusCode}');
        debugPrint('   📍 Formatted Address: ${validatedLocation.formattedAddress}');
        debugPrint('   📏 Distance from center: ${validatedLocation.distanceText}');
      }
    } catch (e) {
      debugPrint('❌ [TERRITORY_VALIDATION] Error: $e');
      setState(() {
        _isValidatingLocation = false;
      });
    }
  }

  /// Create new territory at tapped position
  Future<void> _createNewTerritoryAtPosition(LatLng position) async {
    final territoryService = ref.read(territoryServiceProvider);

    // Reverse geocode to get location details
    try {
      final placeDetails = await territoryService.getDetailedAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placeDetails != null && placeDetails.municipality != null) {
        // Create territory from reverse geocoded location
        await _createTerritoryFromPlaceDetails(placeDetails);
      } else {
        // Create provisional territory from coordinates
        _createTerritoryFromCoordinates(position);
      }
    } catch (e) {
      // Fallback to coordinate-based territory
      _createTerritoryFromCoordinates(position);
    }
  }

  /// Create territory from place details
  Future<void> _createTerritoryFromPlaceDetails(PlaceDetails details) async {
    final territoryService = ref.read(territoryServiceProvider);

    // Generate BHCODE
    final bhcode = await territoryService.generateBHCode(
      details.municipality ?? details.name,
    );

    // Create territory bounds
    final bounds = territoryService.createRadiusTerritory(
      details.location.latitude,
      details.location.longitude,
      _selectedRadiusOption?.radiusKm ?? 5.0,
    );

    // Create territory selection data
    _selectedTerritory = TerritorySelectionData(
      municipality: details.municipality ?? details.name,
      province: details.province ?? '',
      coordinates: details.location,
      bounds: bounds,
      bhcode: bhcode,
      region: details.region ?? '',
      barangay: details.barangay ?? '',
      zone: details.zone ?? '',
      district: details.district ?? '',
      hierarchicalAddress: details.hierarchicalAddress,
    );

    // Validate location and generate Plus Code
    await _validateTerritoryLocation(details.location, _selectedTerritory!);

    // Update UI
    _searchController.text = '${details.municipality ?? details.name}, ${details.province ?? ''}';
    _updateMapDisplay(details.location);

    String message = 'New territory created at: ${details.municipality ?? details.name}';
    if (_validatedLocation?.plusCode != null) {
      message += '\n📍 Plus Code: ${_validatedLocation!.plusCode}';
    }
    _showMessage(message);

    setState(() {
      _isSearchExpanded = false;
    });
  }

  /// Create territory from coordinates only (fallback)
  void _createTerritoryFromCoordinates(LatLng position) {
    final municipalityName = 'Territory ${position.latitude.toStringAsFixed(3)}, ${position.longitude.toStringAsFixed(3)}';

    // Create basic territory bounds
    final bounds = TerritoryBounds(
      centerLat: position.latitude,
      centerLng: position.longitude,
      radiusKm: _selectedRadiusOption?.radiusKm ?? 5.0,
      polygonPoints: null,
    );

    // Generate basic BHCODE
    final bhcode = 'BH-TEMP-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    _selectedTerritory = TerritorySelectionData(
      municipality: municipalityName,
      province: 'Philippines',
      coordinates: position,
      bounds: bounds,
      bhcode: bhcode,
      region: '',
      barangay: '',
      zone: '',
      district: '',
      hierarchicalAddress: 'GPS coordinates: ${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}',
    );

    _searchController.text = municipalityName;
    _updateMapDisplay(position);
    _showMessage('New territory created at selected location');

    setState(() {
      _isSearchExpanded = false;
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
        final description = place.description.toLowerCase();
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
      final description = place.description.toLowerCase();
      final structuredName = place.structuredFormatting?.toLowerCase() ?? '';

      // Exact match with city/municipality name
      if (description.startsWith(queryLower) || structuredName.startsWith(queryLower)) {
        return place;
      }
    }

    // Look for partial matches
    for (final place in places) {
      final description = place.description.toLowerCase();
      if (description.contains(queryLower)) {
        return place;
      }
    }

    // If no perfect match, return first result from high-quality results
    return places.first;
  }

  Future<void> _onPlaceSelected(PlaceAutocomplete place) async {
    debugPrint('🏘️ [TERRITORY_MODAL] Place selected: ${place.description}');
    final territoryService = ref.read(territoryServiceProvider);

    // Get place details
    final details = await territoryService.getPlaceDetails(place.placeId);
    if (details == null) {
      debugPrint('❌ [TERRITORY_MODAL] Failed to get place details for: ${place.placeId}');
      return;
    }
    debugPrint('📍 [TERRITORY_MODAL] Place details: ${details.municipality}, ${details.province}');

    // Update search field
    _searchController.text = '${details.municipality ?? details.name}, ${details.province ?? ''}';

    // Generate BHCODE
    final bhcode = await territoryService.generateBHCode(
      details.municipality ?? details.name,
    );

    // Create territory bounds
    final bounds = territoryService.createRadiusTerritory(
      details.location.latitude,
      details.location.longitude,
      _selectedRadiusOption?.radiusKm ?? 5.0,
    );

    // Create territory selection data
    _selectedTerritory = TerritorySelectionData(
      municipality: details.municipality ?? details.name,
      province: details.province ?? '',
      coordinates: details.location,
      bounds: bounds,
      bhcode: bhcode,
      region: details.region ?? '',
      barangay: details.barangay ?? '',
      zone: details.zone ?? '',
      district: details.district ?? '',
      hierarchicalAddress: details.hierarchicalAddress,
    );
    debugPrint('✅ [TERRITORY_MODAL] Territory selected and set: ${_selectedTerritory!.municipality}, ${_selectedTerritory!.province}');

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

  void _selectRadiusOption(TerritoryRadiusOption option) {
    setState(() {
      _selectedRadiusOption = option;
    });

    // Synchronize territory data with new radius
    if (_selectedTerritory != null) {
      final territoryService = ref.read(territoryServiceProvider);
      final bounds = territoryService.createRadiusTerritory(
        _selectedTerritory!.coordinates.latitude,
        _selectedTerritory!.coordinates.longitude,
        option.radiusKm,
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
        // Clear previous validated location state
        _validatedLocation = null;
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

        if (placeDetails != null && placeDetails.municipality != null) {
          // Best case: Complete municipal data available
          municipalityName = placeDetails.municipality!;
          provinceName = placeDetails.province ?? '';
          hierarchicalAddress = placeDetails.hierarchicalAddress;
          _showMessage('Location detected: $municipalityName');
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
          _selectedRadiusOption?.radiusKm ?? 5.0,
        );

        // Create territory selection data
        _selectedTerritory = TerritorySelectionData(
          municipality: municipalityName,
          province: provinceName,
          coordinates: latLng,
          bounds: bounds,
          bhcode: bhcode,
          region: placeDetails?.region ?? '',
          barangay: placeDetails?.barangay ?? '',
          zone: placeDetails?.zone ?? '',
          district: placeDetails?.district ?? '',
          hierarchicalAddress: hierarchicalAddress,
        );

        // Validate territory location and generate Plus Code
        await _validateTerritoryLocation(latLng, _selectedTerritory!);

        // Update map display
        _updateMapDisplay(latLng);

        // Update state to show territory is selected
        setState(() {});
      } else {
        _showMessage('Location access denied. Please search manually.');
      }
    } catch (e) {
      debugPrint('💥 [TERRITORY_MODAL] Error in _getCurrentLocation(): $e');
      _showMessage('Error getting location. Please search manually.');

      // Clear any partial state on error
      setState(() {
        _validatedLocation = null;
      });
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  void _updateMapDisplay(LatLng position) {
    setState(() {
      // Preserve existing Business Hub markers, only remove user selection markers
      _markers.removeWhere((marker) =>
        marker.markerId.value == 'selected_location' ||
        marker.markerId.value.startsWith('user_selection_')
      );

      // Add or update the user selection marker
      _markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: position,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: _selectedTerritory?.municipality ?? 'Selected Location',
            snippet: _selectedTerritory?.province ?? '',
          ),
        ),
      );
    });
    _updateRadiusDisplay();
  }

  void _updateRadiusDisplay() {
    if (_selectedTerritory == null) return;

    setState(() {
      _circles.clear();
      _circles.add(
        Circle(
          circleId: const CircleId('territory_radius'),
          center: _selectedTerritory!.coordinates,
          radius: (_selectedRadiusOption?.radiusKm ?? 5.0) * 1000, // Convert km to meters
          fillColor: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.15),
          strokeColor: AppTheme.lagonaPrimaryOrange,
          strokeWidth: 2,
        ),
      );
    });
  }

  void _confirmSelection() {
    debugPrint('🎯 [TERRITORY_MODAL] Starting territory confirmation process...');

    if (_selectedTerritory != null) {
      debugPrint('✅ [TERRITORY_MODAL] Territory selection data found:');
      debugPrint('   - Municipality: ${_selectedTerritory!.municipality}');
      debugPrint('   - Province: ${_selectedTerritory!.province}');
      debugPrint('   - BHCODE: ${_selectedTerritory!.bhcode}');
      debugPrint('   - Coordinates: ${_selectedTerritory!.coordinates}');
      debugPrint('   - Radius: ${_selectedRadiusOption?.radiusKm ?? 5.0}km');
      debugPrint('   - Hierarchical Address: ${_selectedTerritory!.hierarchicalAddress}');

      // Sync territory data with provider before confirming
      final territoryProvider = ref.read(territorySelectionProvider.notifier);
      debugPrint('📡 [TERRITORY_MODAL] Retrieved territory provider for state updates');

      // Use validated location address if available, otherwise fall back to hierarchical address
      String formattedAddress = _selectedTerritory!.hierarchicalAddress;
      if (_validatedLocation?.formattedAddress != null) {
        formattedAddress = _validatedLocation!.formattedAddress;
        debugPrint('🌍 [TERRITORY_MODAL] Using validated formatted address: $formattedAddress');
      } else {
        debugPrint('📍 [TERRITORY_MODAL] Using hierarchical address fallback: $formattedAddress');
      }

      // Create PlaceDetails from current territory for provider compatibility
      debugPrint('🏗️ [TERRITORY_MODAL] Creating PlaceDetails object for provider...');
      final placeDetails = PlaceDetails(
        name: _selectedTerritory!.municipality,
        formattedAddress: formattedAddress,
        location: _selectedTerritory!.coordinates,
        municipality: _selectedTerritory!.municipality,
        province: _selectedTerritory!.province,
        region: _selectedTerritory!.region,
        barangay: _selectedTerritory!.barangay,
        zone: _selectedTerritory!.zone,
        district: _selectedTerritory!.district,
      );
      debugPrint('✅ [TERRITORY_MODAL] PlaceDetails created successfully');

      // Update provider state with complete territory data including enhanced location info
      debugPrint('💾 [TERRITORY_MODAL] Updating provider state with territory data...');
      try {
        territoryProvider.setSelectedPlace(placeDetails);
        debugPrint('   ✅ Selected place set in provider');

        territoryProvider.setTerritoryBounds(_selectedTerritory!.bounds);
        debugPrint('   ✅ Territory bounds set in provider');

        territoryProvider.setBHCode(_selectedTerritory!.bhcode);
        debugPrint('   ✅ BHCODE set in provider: ${_selectedTerritory!.bhcode}');
      } catch (e, stackTrace) {
        debugPrint('💥 [TERRITORY_MODAL] Error updating provider state:');
        debugPrint('   - Error: $e');
        debugPrint('   - Stack trace: $stackTrace');
      }

      // Store enhanced location data for later use in registration
      if (_validatedLocation != null) {
        debugPrint('✅ [TERRITORY_MODAL] Including enhanced location data:');
        debugPrint('   - Plus Code (Full): ${_validatedLocation!.plusCode}');
        debugPrint('   - Plus Code (Short): ${_validatedLocation!.plusCodeShort}');
        debugPrint('   - Formatted Address: ${_validatedLocation!.formattedAddress}');
        debugPrint('   - Location Accuracy: ${_validatedLocation!.accuracyMeters}m');
        debugPrint('   - Distance from Center: ${_validatedLocation!.distanceText}');
      } else {
        debugPrint('ℹ️ [TERRITORY_MODAL] No enhanced location data available (Plus Code not generated)');
      }

      // Create result with enhanced location data
      debugPrint('📦 [TERRITORY_MODAL] Creating TerritorySelectionResult...');
      final result = TerritorySelectionResult.fromLegacy(
        territory: _selectedTerritory!,
        plusCode: _validatedLocation?.plusCode,
        formattedAddress: _validatedLocation?.formattedAddress,
        accuracyMeters: _validatedLocation?.accuracyMeters,
      );
      debugPrint('✅ [TERRITORY_MODAL] TerritorySelectionResult created successfully');

      // Call widget callback if provided
      if (widget.onTerritorySelected != null) {
        debugPrint('📞 [TERRITORY_MODAL] Calling widget callback with result...');
        try {
          widget.onTerritorySelected!(result);
          debugPrint('✅ [TERRITORY_MODAL] Widget callback executed successfully');
        } catch (e, stackTrace) {
          debugPrint('💥 [TERRITORY_MODAL] Error in widget callback:');
          debugPrint('   - Error: $e');
          debugPrint('   - Stack trace: $stackTrace');
        }
      } else {
        debugPrint('ℹ️ [TERRITORY_MODAL] No widget callback provided');
      }

      // Return combined result and close modal
      debugPrint('🚪 [TERRITORY_MODAL] Closing modal and returning result...');
      Navigator.of(context).pop(result);
      debugPrint('✅ [TERRITORY_MODAL] Territory confirmation completed successfully');

    } else {
      debugPrint('❌ [TERRITORY_MODAL] No territory selected - confirmation aborted');
      _showMessage('No territory selected. Please select a location first.');
    }
  }

  void _showMessage(String message) {
    debugPrint('📢 [TERRITORY_MODAL] Showing user message: $message');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4), // Extended duration for error messages
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}