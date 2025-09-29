import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../shared/widgets/modern_registration_button.dart';
import '../../../shared/models/territory_selection_data.dart';
import '../../../shared/models/restaurant_location.dart';
import '../../../shared/models/location_data.dart';
import '../../../shared/widgets/restaurant_location_picker.dart';
import '../../../shared/controllers/validation_controller.dart';
import 'login_screen.dart';
import '../../../providers/merchant/merchant_provider.dart';
import '../../../models/merchant/merchant_model.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with SingleTickerProviderStateMixin {
  // Form controllers
  final _businessNameController = TextEditingController();
  final _businessTypeController = TextEditingController();
  final _businessDescriptionController = TextEditingController();
  final _managerNameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _gcashNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Focus nodes
  final _businessNameFocusNode = FocusNode();
  final _businessTypeFocusNode = FocusNode();
  final _businessDescriptionFocusNode = FocusNode();
  final _managerNameFocusNode = FocusNode();
  final _contactNumberFocusNode = FocusNode();
  final _gcashNumberFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late RegistrationValidationController _validationController;
  TerritorySelectionData? _selectedTerritory;
  RestaurantLocation? _selectedLocation;

  // Document upload state
  final ImagePicker _imagePicker = ImagePicker();
  File? _dtiDocument;
  File? _businessLogo;
  File? _gcashQrCode;
  File? _businessPermitDocument;
  File? _birDocument;
  File? _dohSanitaryDocument;

  // Operating hours state
  Map<String, Map<String, dynamic>> _operatingHours = {
    'monday': {'open': '09:00', 'close': '21:00', 'is_closed': false},
    'tuesday': {'open': '09:00', 'close': '21:00', 'is_closed': false},
    'wednesday': {'open': '09:00', 'close': '21:00', 'is_closed': false},
    'thursday': {'open': '09:00', 'close': '21:00', 'is_closed': false},
    'friday': {'open': '09:00', 'close': '21:00', 'is_closed': false},
    'saturday': {'open': '09:00', 'close': '21:00', 'is_closed': false},
    'sunday': {'open': '09:00', 'close': '21:00', 'is_closed': false},
  };

  // Days of the week
  static const days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];
  static const dayLabels = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();

    // Initialize validation controller
    _validationController = RegistrationValidationController();

    // Initialize operating hours validation (default hours are valid)
    _validateOperatingHours();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _businessNameController.dispose();
    _businessTypeController.dispose();
    _businessDescriptionController.dispose();
    _managerNameController.dispose();
    _contactNumberController.dispose();
    _gcashNumberController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    _businessNameFocusNode.dispose();
    _businessTypeFocusNode.dispose();
    _businessDescriptionFocusNode.dispose();
    _managerNameFocusNode.dispose();
    _contactNumberFocusNode.dispose();
    _gcashNumberFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _validationController.dispose();
    super.dispose();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.2, 1.0, curve: Curves.elasticOut),
    ));
  }

  void _startAnimations() {
    _animationController.forward();
  }

  Future<void> _onTerritorySelected(TerritorySelectionData territory) async {
    setState(() {
      _selectedTerritory = territory;
      _selectedLocation = null; // Reset location when territory changes
    });

    // Update validation controller
    _validationController.updateTerritorySelection(FieldValidationState.valid);
    _validationController.updateTerritoryBoundaries(FieldValidationState.valid);
    // Fix: Update municipality and province validation states when territory is selected
    _validationController.updateMunicipality(FieldValidationState.valid);
    _validationController.updateProvince(FieldValidationState.valid);

    debugPrint('✅ Territory selected: ${territory.municipality}, ${territory.province}');
    debugPrint('   - BHCODE: ${territory.bhcode}');
    debugPrint('🔧 [VALIDATION] Territory validation states updated:');
    debugPrint('   - Territory Selection: VALID');
    debugPrint('   - Territory Boundaries: VALID');
    debugPrint('   - Municipality: VALID');
    debugPrint('   - Province: VALID');
    debugPrint('📊 [VALIDATION] Registration completion: ${(_validationController.merchantCompletionPercentage * 100).toStringAsFixed(1)}%');
    debugPrint('🔲 [VALIDATION] Can submit registration: ${_validationController.canSubmitMerchantRegistration}');
  }

  /// Handle restaurant location selection from map
  void _onLocationSelected(RestaurantLocation? location) {
    setState(() {
      _selectedLocation = location;
    });

    if (location != null) {
      // Update validation controller for address
      _validationController.updateAddress(FieldValidationState.valid);
      debugPrint('✅ Restaurant location selected: ${location.formattedAddress}');
      debugPrint('   - Coordinates: ${location.coordinates}');
      debugPrint('   - Within bounds: ${location.isWithinTerritoryBounds}');
    } else {
      _validationController.updateAddress(FieldValidationState.invalid, 'Please select a valid restaurant location');
    }
  }

  /// Handle operating hours updates
  void _updateOperatingHours(String day, String field, dynamic value) {
    setState(() {
      _operatingHours[day]![field] = value;
    });

    // Update validation controller
    _validateOperatingHours();
    debugPrint('🕐 [OPERATING_HOURS] Updated $day $field: $value');
  }

  /// Validate operating hours
  void _validateOperatingHours() {
    // Check if at least one day is open
    bool hasOpenDay = _operatingHours.values.any((dayHours) => !dayHours['is_closed']);

    if (hasOpenDay) {
      _validationController.updateOperatingHours(FieldValidationState.valid);
    } else {
      _validationController.updateOperatingHours(FieldValidationState.invalid, 'Restaurant must be open at least one day');
    }
  }

  /// Copy operating hours to all days
  void _copyHoursToAllDays(String sourceDay) {
    final sourceHours = _operatingHours[sourceDay]!;
    setState(() {
      for (String day in days) {
        if (day != sourceDay) {
          _operatingHours[day] = Map.from(sourceHours);
        }
      }
    });
    _validateOperatingHours();
    debugPrint('🕐 [OPERATING_HOURS] Copied $sourceDay hours to all days');
  }

  /// Set all days to 24/7
  void _setAll24Hours() {
    setState(() {
      for (String day in days) {
        _operatingHours[day] = {'open': '00:00', 'close': '23:59', 'is_closed': false};
      }
    });
    _validateOperatingHours();
    debugPrint('🕐 [OPERATING_HOURS] Set all days to 24/7');
  }

  bool _validateForm() {
    // Basic field validation
    if (_businessNameController.text.trim().isEmpty) {
      context.showError('Please enter your business name');
      return false;
    }
    if (_businessTypeController.text.trim().isEmpty) {
      context.showError('Please enter your business type');
      return false;
    }
    if (_businessDescriptionController.text.trim().isEmpty) {
      context.showError('Please enter your business description');
      return false;
    }
    if (_selectedTerritory == null) {
      context.showError('Please select your territory');
      return false;
    }
    if (_selectedLocation == null) {
      context.showError('Please select your restaurant location on the map');
      return false;
    }
    if (!_selectedLocation!.isWithinTerritoryBounds) {
      context.showError('Restaurant location must be within the selected territory');
      return false;
    }
    if (_dtiDocument == null) {
      context.showError('Please upload your DTI/Mayor\'s Permit document');
      return false;
    }
    if (_birDocument == null) {
      context.showError('Please upload your BIR Registration certificate');
      return false;
    }
    if (_dohSanitaryDocument == null) {
      context.showError('Please upload your DOH Sanitary Permit');
      return false;
    }
    if (_managerNameController.text.trim().isEmpty) {
      context.showError('Please enter the manager name');
      return false;
    }
    if (_contactNumberController.text.trim().isEmpty) {
      context.showError('Please enter your contact number');
      return false;
    }
    if (_gcashNumberController.text.trim().isEmpty) {
      context.showError('Please enter your GCash number');
      return false;
    }
    if (_emailController.text.trim().isEmpty) {
      context.showError('Please enter your email address');
      return false;
    }
    if (Validators.validateEmail(_emailController.text.trim()) != null) {
      context.showError('Please enter a valid email address');
      return false;
    }
    if (_passwordController.text.trim().isEmpty) {
      context.showError('Please enter a password');
      return false;
    }
    if (Validators.validatePassword(_passwordController.text.trim()) != null) {
      context.showError('Password must be at least 6 characters long');
      return false;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      context.showError('Passwords do not match');
      return false;
    }

    return true;
  }

  Future<void> _submitRegistration() async {
    debugPrint('🚀 [SUBMIT] _submitRegistration() called');
    debugPrint('🔍 [SUBMIT] Validation states before form validation:');
    _logValidationStates();

    // Validate form first
    if (!_validateForm()) {
      debugPrint('❌ [SUBMIT] _validateForm() failed - form validation errors');
      return;
    }

    debugPrint('✅ [SUBMIT] _validateForm() passed - proceeding with registration');

    _validationController.setRegistrationSubmitting(true);

    try {
      // Create unified location data from restaurant location
      LocationData? unifiedLocation;
      if (_selectedLocation != null) {
        // Validate location data before creating LocationData
        final coordinates = _selectedLocation!.coordinates;
        final plusCode = _selectedLocation!.plusCode;

        debugPrint('🔍 [LOCATION_SUBMISSION] Creating LocationData:');
        debugPrint('   📍 Coordinates: ${coordinates.latitude}, ${coordinates.longitude}');
        debugPrint('   🔗 Plus Code: $plusCode');
        debugPrint('   📧 Formatted Address: ${_selectedLocation!.formattedAddress}');
        debugPrint('   ✓ Within bounds: ${_selectedLocation!.isWithinTerritoryBounds}');

        // Validate coordinates are not default (0,0)
        if (coordinates.latitude == 0.0 && coordinates.longitude == 0.0) {
          debugPrint('❌ [LOCATION_SUBMISSION] ERROR: Invalid coordinates (0,0) detected!');
          context.showError('Invalid location coordinates. Please select your location on the map again.');
          return;
        }

        // Validate coordinates are within reasonable bounds for Philippines
        if (coordinates.latitude < 4.0 || coordinates.latitude > 21.0 ||
            coordinates.longitude < 115.0 || coordinates.longitude > 128.0) {
          debugPrint('❌ [LOCATION_SUBMISSION] ERROR: Coordinates outside Philippines bounds!');
          debugPrint('   📍 Lat: ${coordinates.latitude}, Lng: ${coordinates.longitude}');
          context.showError('Location appears to be outside the Philippines. Please select a valid location.');
          return;
        }

        // Validate Plus Code exists - STRICT validation
        if (plusCode == null || plusCode.isEmpty) {
          debugPrint('❌ [LOCATION_SUBMISSION] ERROR: No Plus Code available for location');
          debugPrint('   📍 This indicates location validation failed or coordinates are invalid');
          context.showError('Location validation failed. Please select your location on the map again and ensure you have internet connectivity.');
          return;
        }

        // Validate Plus Code format (should contain + symbol)
        if (!plusCode.contains('+')) {
          debugPrint('❌ [LOCATION_SUBMISSION] ERROR: Invalid Plus Code format: $plusCode');
          context.showError('Invalid location format. Please select your location on the map again.');
          return;
        }

        // Validate location is within selected territory bounds
        if (!_selectedLocation!.isWithinTerritoryBounds) {
          debugPrint('❌ [LOCATION_SUBMISSION] ERROR: Location is outside territory bounds');
          debugPrint('   📍 Distance from center: ${_selectedLocation!.distanceFromHubCenter ?? 0.0}km');
          debugPrint('   📏 Territory radius: ${_selectedTerritory!.bounds.radiusKm}km');
          context.showError('Selected location is outside the territory bounds. Please select a location within ${_selectedTerritory!.municipality}, ${_selectedTerritory!.province}.');
          return;
        }

        debugPrint('✅ [LOCATION_VALIDATION] All location checks passed:');
        debugPrint('   📍 Coordinates: ${coordinates.latitude}, ${coordinates.longitude}');
        debugPrint('   🔗 Plus Code: $plusCode');
        debugPrint('   ✓ Within Philippines bounds: ✓');
        debugPrint('   ✓ Plus Code format valid: ✓');
        debugPrint('   ✓ Within territory bounds: ✓');

        unifiedLocation = LocationData.fromRestaurantLocation(
          display: _selectedLocation!.formattedAddress,
          plusCode: plusCode,
          lat: coordinates.latitude,
          lng: coordinates.longitude,
          accuracyMeters: _selectedLocation!.accuracyMeters,
          source: _selectedLocation!.source.toString().split('.').last,
          validationStatus: _selectedLocation!.isWithinTerritoryBounds ? 'valid' : 'pending',
          administrative: {
            'region': '',
            'province': _selectedTerritory!.province,
            'municipality': _selectedTerritory!.municipality,
            'barangay': _selectedTerritory!.barangay,
            'zone': _selectedTerritory!.zone,
            'district': _selectedTerritory!.district,
          },
          radiusKm: _selectedTerritory!.bounds.radiusKm,
          isWithinBounds: _selectedLocation!.isWithinTerritoryBounds,
          distanceFromCenter: _selectedLocation!.distanceFromHubCenter ?? 0.0,
        );

        debugPrint('✅ [LOCATION_SUBMISSION] LocationData created successfully');
        debugPrint('   📄 Display: ${unifiedLocation.display}');
        debugPrint('   🔗 Plus Code: ${unifiedLocation.plusCode}');
        debugPrint('   📍 Final Coordinates: ${unifiedLocation.coordinates}');
      } else {
        debugPrint('❌ [LOCATION_SUBMISSION] ERROR: No location selected');
        context.showError('Please select your restaurant location on the map before submitting.');
        return;
      }

      // Create merchant registration data with unified location
      final merchant = MerchantModel(
        userId: '', // Will be set by auth service
        businessName: _businessNameController.text.trim(),
        businessType: _businessTypeController.text.trim(),
        businessDescription: _businessDescriptionController.text.trim(),
        address: _selectedLocation?.formattedAddress ?? 'Location not set',
        municipality: _selectedTerritory!.municipality,
        province: _selectedTerritory!.province,
        contactNumber: _contactNumberController.text.trim(),
        gcashNumber: _gcashNumberController.text.trim(),
        businessHubId: null, // Will be set by admin during approval

        // New unified location field (JSONB)
        location: unifiedLocation,

        // Custom operating hours from user input
        operatingHours: _operatingHours,

        preparationTime: 30, // Default 30 minutes
        deliveryRadius: _selectedTerritory!.bounds.radiusKm.toInt(),
        bhcode: _selectedTerritory!.bhcode, // Store BHCODE for reference
        cuisineTypes: [], // To be added later in menu setup
        isOpen: false, // Initially closed until approved
        acceptingOrders: false, // Initially not accepting orders
      );

      // Territory validation is now handled by location selection
      debugPrint('✅ Registration data prepared for submission');
      debugPrint('   - Business: ${merchant.businessName}');
      debugPrint('   - Territory: ${merchant.municipality}, ${merchant.province}');
      debugPrint('   - Address: ${merchant.address}');
      debugPrint('   - Operating Hours: ${merchant.operatingHours}');

      // Register merchant account
      debugPrint('🚀 [REGISTRATION_SCREEN] Starting merchant registration...');
      debugPrint('   📧 Email: ${_emailController.text.trim()}');
      debugPrint('   👤 Manager: ${_managerNameController.text.trim()}');
      debugPrint('   🏪 Business: ${merchant.businessName}');
      debugPrint('   📄 DTI Document: ${_dtiDocument != null ? 'Provided' : 'Not provided'}');
      debugPrint('   🖼️ Business Logo: ${_businessLogo != null ? 'Provided' : 'Not provided'}');
      debugPrint('   💳 GCash QR: ${_gcashQrCode != null ? 'Provided' : 'Not provided'}');
      debugPrint('   🏢 Business Permit: ${_businessPermitDocument != null ? 'Provided' : 'Not provided'}');
      debugPrint('   🧾 BIR Registration: ${_birDocument != null ? 'Provided' : 'Not provided'}');
      debugPrint('   🏥 DOH Sanitary Permit: ${_dohSanitaryDocument != null ? 'Provided' : 'Not provided'}');
      debugPrint('   📍 Location: ${unifiedLocation.display}');
      debugPrint('   🔗 Plus Code: ${unifiedLocation.plusCode ?? 'None'}');

      final success = await ref.read(merchantNotifierProvider.notifier).registerMerchantWithAuth(
        merchant: merchant,
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        managerName: _managerNameController.text.trim(),
        dtiDocument: _dtiDocument,
        businessLogo: _businessLogo,
        gcashQrCode: _gcashQrCode,
        businessPermitFile: _businessPermitDocument,
        birDocument: _birDocument,
        dohSanitaryDocument: _dohSanitaryDocument,
      );

      if (success && mounted) {
        debugPrint('✅ [REGISTRATION_SCREEN] Registration successful!');
        debugPrint('   🎉 Merchant account created and documents uploaded');
        debugPrint('   📧 Welcome email should be sent to: ${_emailController.text.trim()}');

        // Show success dialog with enhanced information
        await _showEnhancedRegistrationSuccess();

        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        debugPrint('❌ [REGISTRATION_SCREEN] Registration failed!');
        debugPrint('   📧 Failed to create account for: ${_emailController.text.trim()}');
        debugPrint('   🔍 Check merchant provider logs for detailed error information');

        if (mounted) {
          final errorState = ref.read(merchantNotifierProvider);
          final errorMessage = errorState.error ?? 'Registration failed. Please try again.';
          debugPrint('   💬 Error message: $errorMessage');
          context.showError(errorMessage);
        }
      }
    } catch (e, stackTrace) {
      debugPrint('💥 [REGISTRATION_SCREEN] Registration failed with exception:');
      debugPrint('   🐛 Error: ${e.toString()}');
      debugPrint('   📑 Type: ${e.runtimeType}');
      debugPrint('   📍 Stack trace: $stackTrace');

      if (mounted) {
        context.showError('Registration failed: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        _validationController.setRegistrationSubmitting(false);
      }
    }
  }

  /// Show simplified Business Hub selection modal
  Future<void> _showTerritorySelector() async {
    final result = await showDialog<TerritorySelectionData>(
      context: context,
      barrierDismissible: false,
      builder: (context) => TerritorySelectionModal(
        initialSelection: _selectedTerritory,
        onTerritorySelected: _onTerritorySelected,
      ),
    );

    if (result != null && result != _selectedTerritory) {
      await _onTerritorySelected(result);
    }
  }

  /// Build territory selection card widget
  Widget _buildTerritorySelectionCard() {
    final hasTerritory = _selectedTerritory != null;

    return InkWell(
      onTap: _showTerritorySelector,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: hasTerritory
              ? Colors.green.withValues(alpha: 0.05)
              : AppTheme.neutral100,
          border: Border.all(
            color: hasTerritory
                ? Colors.green.withValues(alpha: 0.3)
                : AppTheme.neutral200,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  hasTerritory ? Icons.check_circle : Icons.location_on_outlined,
                  color: hasTerritory ? Colors.green : AppTheme.lagonaPrimaryOrange,
                  size: 24.w,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    hasTerritory
                        ? 'Business Hub Connected'
                        : 'Choose Business Hub',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: hasTerritory
                          ? Colors.green.shade700
                          : AppTheme.lagonaDeepBlack,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppTheme.neutral400,
                  size: 16.w,
                ),
              ],
            ),

            if (hasTerritory) ...[
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: AppTheme.lagonaPureWhite,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: AppTheme.neutral200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Location',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppTheme.neutral600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                '${_selectedTerritory!.municipality}, ${_selectedTerritory!.province}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.lagonaDeepBlack,
                                ),
                              ),
                              if (_selectedLocation != null) ...[
                                SizedBox(height: 8.h),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 14.w,
                                      color: _selectedLocation!.isWithinTerritoryBounds ? Colors.green : Colors.orange,
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: Text(
                                        _selectedLocation!.addressSummary,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w600,
                                          color: _selectedLocation!.isWithinTerritoryBounds
                                            ? Colors.green.shade700
                                            : Colors.orange.shade700,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (_selectedLocation != null) ...[
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: (_selectedLocation!.isWithinTerritoryBounds ? Colors.green : Colors.orange).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(4.r),
                                  border: Border.all(color: (_selectedLocation!.isWithinTerritoryBounds ? Colors.green : Colors.orange).withValues(alpha: 0.3)),
                                ),
                                child: Text(
                                  _selectedLocation!.isWithinTerritoryBounds ? 'VALID' : 'CHECK',
                                  style: TextStyle(
                                    fontSize: 9.sp,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedLocation!.isWithinTerritoryBounds ? Colors.green.shade700 : Colors.orange.shade700,
                                  ),
                                ),
                              ),
                              SizedBox(height: 4.h),
                            ],
                            Text(
                              'BHCODE',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppTheme.neutral600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              _selectedTerritory!.bhcode,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: _selectedLocation != null
                                    ? (_selectedLocation!.isWithinTerritoryBounds ? Colors.green : Colors.orange)
                                    : AppTheme.lagonaPrimaryOrange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ] else ...[
              SizedBox(height: 8.h),
              Text(
                'Tap to open map and select your municipality',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.neutral600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutral50,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background gradient decoration
          Positioned.fill(
            child: CustomPaint(
              painter: LoginBackgroundPainter(),
            ),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                24.w,
                0,
                24.w,
                MediaQuery.of(context).viewInsets.bottom + 24.h,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Top spacing
                  SizedBox(height: 40.h),

                  // Logo and welcome section
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            // LAGONA Logo
                            const LagonaLogoLarge(
                              variant: LogoVariant.withBackground,
                            ),

                            SizedBox(height: 24.h),

                            // LAGONA Branding
                            Text(
                              'LAGONA',
                              style: TextStyle(
                                fontSize: 28.sp,
                                fontWeight: FontWeight.w800,
                                foreground: Paint()
                                  ..shader = AppTheme.lagonaGradient.createShader(
                                    Rect.fromLTWH(0, 0, 200.w, 50.h),
                                  ),
                                letterSpacing: 2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Merchant Registration',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.neutral600,
                                letterSpacing: 1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 32.h),

                            // Welcome text
                            Text(
                              'Partner with Us',
                              style: TextStyle(
                                fontSize: 32.sp,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.lagonaDeepBlack,
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            SizedBox(height: 8.h),

                            Text(
                              'Join our restaurant partner network and grow your business',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppTheme.neutral600,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 32.h),

                  // Registration form
                  AnimatedBuilder(
                    animation: _slideAnimation,
                    builder: (context, child) {
                      return SlideTransition(
                        position: _slideAnimation,
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: Container(
                            padding: EdgeInsets.all(24.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lagonaPureWhite,
                              borderRadius: BorderRadius.circular(16.r),
                              boxShadow: AppTheme.lagonaShadow,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildBusinessInfoSection(),
                                SizedBox(height: 24.h),
                                _buildLocationSection(),
                                SizedBox(height: 24.h),
                                _buildContactInfoSection(),
                                SizedBox(height: 24.h),
                                _buildOperatingHoursSection(),
                                SizedBox(height: 24.h),
                                _buildDocumentUploadSection(),
                                SizedBox(height: 24.h),
                                _buildAccountInfoSection(),
                                SizedBox(height: 24.h),
                                _buildApprovalInfoSection(),
                                SizedBox(height: 24.h),
                                _buildSubmitButton(),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  // Footer spacing
                  SizedBox(height: 32.h),

                  // Footer text
                  AnimatedBuilder(
                    animation: _fadeAnimation,
                    builder: (context, child) {
                      return FadeTransition(
                        opacity: _fadeAnimation,
                        child: Column(
                          children: [
                            Text(
                              'Already have a merchant account?',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppTheme.neutral600,
                              ),
                            ),

                            SizedBox(height: 8.h),

                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: Text(
                                'Sign In',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: AppTheme.lagonaPrimaryOrange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildBusinessInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Restaurant Information Section
        Text(
          'Restaurant Information',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 16.h),

        ModernTextField(
          label: 'Restaurant Name',
          hint: 'e.g., Juan\'s Lechon House',
          controller: _businessNameController,
          focusNode: _businessNameFocusNode,
          validator: (value) => Validators.validateRequired(value, 'Restaurant Name'),
          onValidationChanged: (state) {
            debugPrint('🔧 [VALIDATION] Business Name validation changed: ${state.toString().split('.').last}');
            _validationController.updateRestaurantName(state);
            debugPrint('📊 [VALIDATION] Registration completion: ${(_validationController.merchantCompletionPercentage * 100).toStringAsFixed(1)}%');
            debugPrint('🔲 [VALIDATION] Can submit: ${_validationController.canSubmitMerchantRegistration}');
          },
          onSubmitted: (_) => _businessTypeFocusNode.requestFocus(),
        ),

        SizedBox(height: 16.h),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Business Type',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppTheme.lagonaDeepBlack,
              ),
            ),
            SizedBox(height: 8.h),
            DropdownButtonFormField<String>(
              value: _businessTypeController.text.isNotEmpty ? _businessTypeController.text : null,
              focusNode: _businessTypeFocusNode,
              decoration: InputDecoration(
                hintText: 'Select business type',
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.neutral600,
                ),
                filled: true,
                fillColor: AppTheme.lagonaPureWhite,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppTheme.neutral200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppTheme.neutral200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppTheme.lagonaPrimaryOrange, width: 2),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppTheme.error),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppTheme.error, width: 2),
                ),
              ),
              items: const [
                DropdownMenuItem(value: 'restaurant', child: Text('Restaurant')),
                DropdownMenuItem(value: 'grocery', child: Text('Grocery Store')),
                DropdownMenuItem(value: 'pharmacy', child: Text('Pharmacy')),
                DropdownMenuItem(value: 'retail', child: Text('Retail Store')),
                DropdownMenuItem(value: 'bakery', child: Text('Bakery')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              validator: (value) => Validators.validateRequired(value, 'Business Type'),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  _businessTypeController.text = newValue;
                  _validationController.updateBusinessType(
                    FieldValidationState.valid
                  );
                  _businessDescriptionFocusNode.requestFocus();
                }
              },
            ),
          ],
        ),

        SizedBox(height: 16.h),

        ModernTextField(
          label: 'Business Description',
          hint: 'Brief description of your specialties and cuisine',
          controller: _businessDescriptionController,
          focusNode: _businessDescriptionFocusNode,
          maxLines: 3,
          validator: (value) => Validators.validateRequired(value, 'Business Description'),
          onValidationChanged: (state) {
            _validationController.updateBusinessDescription(state);
          },
          onSubmitted: (_) => _managerNameFocusNode.requestFocus(),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Territory Location',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Select your municipality to connect with the local Business Hub',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppTheme.neutral600,
          ),
        ),
        SizedBox(height: 12.h),

        // Territory Selection Card
        _buildTerritorySelectionCard(),

        SizedBox(height: 16.h),

        // Restaurant Location Picker (only show if territory is selected)
        if (_selectedTerritory != null) ...[
          RestaurantLocationPicker(
            territory: _selectedTerritory!,
            initialLocation: _selectedLocation,
            onLocationSelected: _onLocationSelected,
            googleApiKey: AppConstants.googleMapsApiKey,
          ),
        ] else ...[
          Container(
            height: 120.h,
            decoration: BoxDecoration(
              color: AppTheme.neutral100,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppTheme.neutral300),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_disabled,
                    size: 32.w,
                    color: AppTheme.neutral400,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Select territory first to choose\nrestaurant location',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppTheme.neutral600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildContactInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact Information',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 16.h),

        // Manager Name
        ModernTextField(
          label: 'Manager/Owner Name',
          hint: 'e.g., Juan Santos',
          controller: _managerNameController,
          focusNode: _managerNameFocusNode,
          validator: (value) => Validators.validateRequired(value, 'Manager Name'),
          onValidationChanged: (state) {
            _validationController.updateManagerName(state);
          },
          onSubmitted: (_) => _contactNumberFocusNode.requestFocus(),
        ),

        SizedBox(height: 16.h),

        // Phone Number (Required) - with Philippine auto-formatting
        ModernPhoneField(
          label: 'Restaurant Contact Number *',
          hint: 'e.g., 09123456789 → +639123456789',
          controller: _contactNumberController,
          focusNode: _contactNumberFocusNode,
          onValidationChanged: (state) {
            _validationController.updatePhoneNumber(state);
          },
          onSubmitted: (_) => _gcashNumberFocusNode.requestFocus(),
        ),

        SizedBox(height: 16.h),

        // GCash Number
        ModernPhoneField(
          label: 'GCash Number *',
          hint: 'e.g., 09123456789 (for payments)',
          controller: _gcashNumberController,
          focusNode: _gcashNumberFocusNode,
          onValidationChanged: (state) {
            _validationController.updateGCashNumber(state);
          },
          onSubmitted: (_) => _emailFocusNode.requestFocus(),
        ),

        SizedBox(height: 16.h),

        // Payment info card
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.lagonaPrimaryOrange,
                size: 20.w,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'LAGONA charges a 5% platform fee on each order. Payments are processed through your GCash account.',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppTheme.neutral700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOperatingHoursSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Operating Hours Section Header
        Row(
          children: [
            Expanded(
              child: Text(
                'Operating Hours',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.lagonaDeepBlack,
                ),
              ),
            ),
            // Quick action buttons
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: AppTheme.neutral600,
                size: 20.w,
              ),
              onSelected: (String value) {
                switch (value) {
                  case 'copy_monday':
                    _copyHoursToAllDays('monday');
                    break;
                  case '24_7':
                    _setAll24Hours();
                    break;
                }
              },
              itemBuilder: (BuildContext context) => [
                PopupMenuItem<String>(
                  value: 'copy_monday',
                  child: Row(
                    children: [
                      Icon(Icons.content_copy, size: 18.w),
                      SizedBox(width: 8.w),
                      Text('Copy Monday to all days'),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: '24_7',
                  child: Row(
                    children: [
                      Icon(Icons.access_time, size: 18.w),
                      SizedBox(width: 8.w),
                      Text('Set all days 24/7'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(
          'Set your restaurant operating hours for each day of the week',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppTheme.neutral600,
          ),
        ),
        SizedBox(height: 16.h),

        // Days of the week
        ...days.asMap().entries.map((entry) {
          final index = entry.key;
          final day = entry.value;
          final dayLabel = dayLabels[index];
          final dayData = _operatingHours[day]!;
          final isClosed = dayData['is_closed'] as bool;

          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: isClosed
                  ? AppTheme.neutral50
                  : AppTheme.lagonaPureWhite,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isClosed
                    ? AppTheme.neutral200
                    : AppTheme.neutral300,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Day header with toggle
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dayLabel,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: isClosed
                              ? AppTheme.neutral500
                              : AppTheme.lagonaDeepBlack,
                        ),
                      ),
                    ),
                    Text(
                      'Open',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppTheme.neutral600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Switch(
                      value: !isClosed,
                      onChanged: (bool value) {
                        _updateOperatingHours(day, 'is_closed', !value);
                      },
                      activeColor: AppTheme.lagonaPrimaryOrange,
                    ),
                  ],
                ),

                // Time pickers (only show if not closed)
                if (!isClosed) ...{
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Opens',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppTheme.neutral600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            GestureDetector(
                              onTap: () => _selectTime(day, 'open'),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.neutral50,
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(color: AppTheme.neutral300),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 16.w,
                                      color: AppTheme.lagonaPrimaryOrange,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      _formatTime(dayData['open'] as String),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.lagonaDeepBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Closes',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppTheme.neutral600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            GestureDetector(
                              onTap: () => _selectTime(day, 'close'),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 8.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.neutral50,
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(color: AppTheme.neutral300),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 16.w,
                                      color: AppTheme.lagonaPrimaryOrange,
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      _formatTime(dayData['close'] as String),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.lagonaDeepBlack,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                } else ...{
                  SizedBox(height: 8.h),
                  Text(
                    'Closed all day',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppTheme.neutral500,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                },
              ],
            ),
          );
        }).toList(),

        // Operating hours info
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.lagonaPrimaryOrange,
                size: 20.w,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'You can update operating hours anytime in the merchant app. Customers will see these hours on your restaurant profile.',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppTheme.neutral700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccountInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Account Credentials Section
        Text(
          'Mobile App Credentials',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'These credentials will be used to login to your merchant app',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppTheme.neutral600,
          ),
        ),
        SizedBox(height: 16.h),

        // Email field
        ModernEmailField(
          label: 'Email Address',
          hint: 'e.g., manager@restaurant.com',
          controller: _emailController,
          focusNode: _emailFocusNode,
          onValidationChanged: (state) {
            debugPrint('🔧 [VALIDATION] Email validation changed: ${state.toString().split('.').last}');
            _validationController.updateEmail(state);
            debugPrint('📊 [VALIDATION] Registration completion: ${(_validationController.merchantCompletionPercentage * 100).toStringAsFixed(1)}%');
            debugPrint('🔲 [VALIDATION] Can submit: ${_validationController.canSubmitMerchantRegistration}');
          },
          onSubmitted: (_) => _passwordFocusNode.requestFocus(),
        ),

        SizedBox(height: 16.h),

        // Password field
        ModernPasswordField(
          label: 'Password',
          hint: 'Minimum 8 characters',
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          showStrengthIndicator: true,
          onValidationChanged: (state) {
            _validationController.updatePassword(state);
          },
          onSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
        ),

        SizedBox(height: 16.h),

        // Confirm Password field
        ModernPasswordField(
          label: 'Confirm Password',
          hint: 'Re-enter your password',
          controller: _confirmPasswordController,
          focusNode: _confirmPasswordFocusNode,
          showStrengthIndicator: false,
          onValidationChanged: (state) {
            // Custom validation for confirm password
            final error = Validators.validateConfirmPassword(
              _confirmPasswordController.text,
              _passwordController.text,
            );
            final validationState = error == null && _confirmPasswordController.text.isNotEmpty
                ? FieldValidationState.valid
                : error != null && _confirmPasswordController.text.isNotEmpty
                    ? FieldValidationState.invalid
                    : FieldValidationState.initial;
            _validationController.updateConfirmPassword(validationState, error);
          },
          onSubmitted: (_) => _submitRegistration(),
        ),
      ],
    );
  }

  Widget _buildApprovalInfoSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 20.w,
                color: AppTheme.lagonaPrimaryOrange,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'Account Approval Process',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaPrimaryOrange,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Status progression
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppTheme.lagonaPureWhite,
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status Progression:',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                ),
                SizedBox(height: 8.h),

                // Step indicators
                _buildStatusStep(
                  '1',
                  'Pending',
                  'Account created and awaiting review',
                  AppTheme.lagonaPrimaryYellow,
                ),
                SizedBox(height: 6.h),
                _buildStatusStep(
                  '2',
                  'Active',
                  'Account approved - you can now sign in',
                  Colors.green,
                ),
              ],
            ),
          ),

          SizedBox(height: 12.h),

          Text(
            '• Your account status starts as "Pending" after registration\n'
            '• Admin and Business Hub review your information and documents\n'
            '• Business Hub manager verifies your territory and location\n'
            '• Once approved, your status changes to "Active" and you can sign in\n'
            '• Set up your menu in the app and start accepting orders',
            style: TextStyle(
              fontSize: 12.sp,
              color: AppTheme.neutral700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusStep(String stepNumber, String title, String description, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20.w,
          height: 20.w,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              stepNumber,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: AppTheme.lagonaPureWhite,
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lagonaDeepBlack,
                ),
              ),
              Text(
                description,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppTheme.neutral600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    // Debug validation states when button is built
    _logValidationStates();

    return ModernRegistrationButton(
      controller: _validationController,
      onPressed: _submitRegistration,
      text: 'Submit Registration',
      width: double.infinity,
    );
  }

  /// Debug helper to log all validation states
  void _logValidationStates() {
    debugPrint('🔍 [VALIDATION DEBUG] === Merchant Registration Validation States ===');
    debugPrint('📊 Completion: ${(_validationController.merchantCompletionPercentage * 100).toStringAsFixed(1)}%');
    debugPrint('🔲 Can Submit Merchant: ${_validationController.canSubmitMerchantRegistration}');
    debugPrint('⏳ Is Submitting: ${_validationController.isSubmitting}');
    debugPrint('');
    debugPrint('📝 Field Validation States:');
    debugPrint('   • Business Name: ${_validationController.isHubNameValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Business Type: ${_validationController.isBusinessTypeValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Business Description: ${_validationController.isBusinessDescriptionValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Municipality: ${_validationController.isMunicipalityValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Province: ${_validationController.isProvinceValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Manager Name: ${_validationController.isManagerNameValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Phone Number: ${_validationController.isPhoneNumberValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • GCash Number: ${_validationController.isGCashNumberValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Email: ${_validationController.isEmailValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Password: ${_validationController.isPasswordValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Confirm Password: ${_validationController.isConfirmPasswordValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Territory Selected: ${_validationController.isTerritorySelected ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • Address/Location: ${_validationController.isAddressValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('   • DTI Document: ${_validationController.isDtiDocumentValid ? "✅ VALID" : "❌ INVALID"}');
    debugPrint('');
    debugPrint('📋 Form Data Summary:');
    debugPrint('   • Business Name: "${_businessNameController.text.trim()}"');
    debugPrint('   • Business Type: "${_businessTypeController.text.trim()}"');
    debugPrint('   • Selected Territory: ${_selectedTerritory?.municipality ?? "NONE"}, ${_selectedTerritory?.province ?? "NONE"}');
    debugPrint('   • Location Selected: ${_selectedLocation != null ? "YES" : "NO"}');
    debugPrint('   • DTI Document: ${_dtiDocument != null ? "UPLOADED" : "MISSING"}');
    debugPrint('   • BIR Registration: ${_birDocument != null ? "UPLOADED" : "MISSING"}');
    debugPrint('   • DOH Sanitary Permit: ${_dohSanitaryDocument != null ? "UPLOADED" : "MISSING"}');
    debugPrint('   • Manager Name: "${_managerNameController.text.trim()}"');
    debugPrint('   • Contact Number: "${_contactNumberController.text.trim()}"');
    debugPrint('   • GCash Number: "${_gcashNumberController.text.trim()}"');
    debugPrint('   • Email: "${_emailController.text.trim()}"');
    debugPrint('   • Password: "${_passwordController.text.trim().isNotEmpty ? "SET" : "EMPTY"}"');
    debugPrint('   • Confirm Password: "${_confirmPasswordController.text.trim().isNotEmpty ? "SET" : "EMPTY"}"');
    debugPrint('=== END VALIDATION DEBUG ===');
  }

  /// Document Upload Section
  Widget _buildDocumentUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Business Documents',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          'Upload required business documents and branding materials',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppTheme.neutral600,
          ),
        ),
        SizedBox(height: 16.h),

        // DTI/Mayor's Permit Upload
        _buildDocumentUploadCard(
          title: 'DTI/Mayor\'s Permit *',
          description: 'Upload your DTI registration or Mayor\'s business permit',
          file: _dtiDocument,
          onTap: () => _pickDocument('dti'),
          icon: Icons.description,
        ),

        SizedBox(height: 16.h),

        // Business Permit Upload
        _buildDocumentUploadCard(
          title: 'Business Permit *',
          description: 'Upload your business permit certificate',
          file: _businessPermitDocument,
          onTap: () => _pickDocument('business_permit'),
          icon: Icons.business_center,
          isRequired: true,
        ),

        SizedBox(height: 16.h),

        // BIR Registration Upload
        _buildDocumentUploadCard(
          title: 'BIR Registration *',
          description: 'Upload your Bureau of Internal Revenue registration certificate',
          file: _birDocument,
          onTap: () => _pickDocument('bir'),
          icon: Icons.receipt_long,
          isRequired: true,
        ),

        SizedBox(height: 16.h),

        // DOH Sanitary Permit Upload
        _buildDocumentUploadCard(
          title: 'DOH Sanitary Permit *',
          description: 'Upload Department of Health sanitary permit for food establishments',
          file: _dohSanitaryDocument,
          onTap: () => _pickDocument('doh'),
          icon: Icons.health_and_safety,
          isRequired: true,
        ),

        SizedBox(height: 16.h),

        // Business Logo Upload
        _buildDocumentUploadCard(
          title: 'Business Logo',
          description: 'Upload your restaurant logo for branding',
          file: _businessLogo,
          onTap: () => _pickDocument('logo'),
          icon: Icons.image,
          isRequired: false,
        ),

        SizedBox(height: 16.h),

        // GCash QR Code Upload
        _buildDocumentUploadCard(
          title: 'GCash QR Code',
          description: 'Upload your GCash QR code for payments',
          file: _gcashQrCode,
          onTap: () => _pickDocument('gcash'),
          icon: Icons.qr_code,
          isRequired: false,
        ),

        SizedBox(height: 16.h),


        // Document requirements info
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppTheme.lagonaPrimaryOrange,
                size: 20.w,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Documents will be reviewed by admin for verification. High-quality photos ensure faster approval.',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppTheme.neutral700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Document Upload Card Widget
  Widget _buildDocumentUploadCard({
    required String title,
    required String description,
    required File? file,
    required VoidCallback onTap,
    required IconData icon,
    bool isRequired = true,
  }) {
    final hasFile = file != null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: hasFile
              ? Colors.green.withValues(alpha: 0.05)
              : AppTheme.neutral50,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: hasFile
                ? Colors.green.withValues(alpha: 0.3)
                : AppTheme.neutral200,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: hasFile
                    ? Colors.green.withValues(alpha: 0.1)
                    : AppTheme.neutral100,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                hasFile ? Icons.check_circle : icon,
                color: hasFile ? Colors.green : AppTheme.neutral600,
                size: 24.w,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                      if (isRequired) ...[
                        SizedBox(width: 4.w),
                        Text(
                          '*',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: AppTheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    hasFile ? 'Document uploaded successfully' : description,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: hasFile ? Colors.green.shade700 : AppTheme.neutral600,
                    ),
                  ),
                  if (hasFile) ...[
                    SizedBox(height: 4.h),
                    Text(
                      file.path.split('/').last,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppTheme.neutral500,
                        fontStyle: FontStyle.italic,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              hasFile ? Icons.edit : Icons.camera_alt,
              color: hasFile ? Colors.green : AppTheme.neutral500,
              size: 20.w,
            ),
          ],
        ),
      ),
    );
  }

  /// Pick document using camera or gallery
  Future<void> _pickDocument(String documentType) async {
    try {
      final ImageSource? source = await _showImageSourceDialog();
      if (source == null) return;

      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        setState(() {
          switch (documentType) {
            case 'dti':
              _dtiDocument = File(pickedFile.path);
              _validationController.updateDtiDocument(FieldValidationState.valid);
              break;
            case 'logo':
              _businessLogo = File(pickedFile.path);
              _validationController.updateBusinessLogo(FieldValidationState.valid);
              break;
            case 'gcash':
              _gcashQrCode = File(pickedFile.path);
              _validationController.updateGcashQr(FieldValidationState.valid);
              break;
            case 'business_permit':
              _businessPermitDocument = File(pickedFile.path);
              _validationController.updateBusinessPermit(FieldValidationState.valid);
              break;
            case 'bir':
              _birDocument = File(pickedFile.path);
              _validationController.updateBirDocument(FieldValidationState.valid);
              break;
            case 'doh':
              _dohSanitaryDocument = File(pickedFile.path);
              _validationController.updateDohDocument(FieldValidationState.valid);
              break;
          }
        });

        if (mounted) {
          context.showSuccess('${_getDocumentName(documentType)} uploaded successfully!');
        }
      }
    } catch (e) {
      if (mounted) {
        context.showError('Failed to pick image: $e');
      }
    }
  }

  /// Show image source selection dialog
  Future<ImageSource?> _showImageSourceDialog() async {
    return showDialog<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Get document name for success message
  String _getDocumentName(String documentType) {
    switch (documentType) {
      case 'dti':
        return 'DTI/Mayor\'s Permit';
      case 'logo':
        return 'Business Logo';
      case 'gcash':
        return 'GCash QR Code';
      case 'business_permit':
        return 'Business Permit';
      case 'bir':
        return 'BIR Registration';
      case 'doh':
        return 'DOH Sanitary Permit';
      default:
        return 'Document';
    }
  }


  /// Show enhanced registration success dialog
  Future<void> _showEnhancedRegistrationSuccess() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          contentPadding: EdgeInsets.zero,
          content: Container(
            width: double.maxFinite,
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.lagonaPureWhite,
                  AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.02),
                ],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Success icon
                Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    gradient: AppTheme.lagonaGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check,
                    size: 40.w,
                    color: AppTheme.lagonaPureWhite,
                  ),
                ),
                SizedBox(height: 24.h),

                // Success title
                Text(
                  'Registration Submitted!',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8.h),

                // Business info
                Text(
                  _businessNameController.text.trim(),
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaPrimaryOrange,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 4.h),
                Text(
                  '${_selectedTerritory?.municipality}, ${_selectedTerritory?.province}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppTheme.neutral600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24.h),

                // Registration summary
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: Colors.green.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What happens next:',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.lagonaDeepBlack,
                        ),
                      ),
                      SizedBox(height: 12.h),

                      // Registration details
                      _buildSuccessItem(Icons.location_on, 'Restaurant location: ${_selectedLocation?.addressSummary ?? "Not set"}'),
                      if (_dtiDocument != null) _buildSuccessItem(Icons.description, 'DTI/Mayor\'s Permit uploaded'),
                      if (_businessPermitDocument != null) _buildSuccessItem(Icons.business_center, 'Business Permit uploaded'),
                      if (_birDocument != null) _buildSuccessItem(Icons.receipt_long, 'BIR Registration uploaded'),
                      if (_dohSanitaryDocument != null) _buildSuccessItem(Icons.health_and_safety, 'DOH Sanitary Permit uploaded'),
                      if (_businessLogo != null) _buildSuccessItem(Icons.image, 'Business logo uploaded'),
                      if (_gcashQrCode != null) _buildSuccessItem(Icons.qr_code, 'GCash QR code uploaded'),

                      SizedBox(height: 12.h),
                      Divider(color: Colors.green.withValues(alpha: 0.3)),
                      SizedBox(height: 8.h),

                      Text(
                        '1. Admin will review your documents and information\n'
                        '2. Business Hub will verify your territory and location\n'
                        '3. You\'ll receive email notification when approved\n'
                        '4. Sign in and start accepting orders',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppTheme.neutral700,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // Continue button
                SizedBox(
                  width: double.infinity,
                  height: 48.h,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.lagonaPrimaryOrange,
                      foregroundColor: AppTheme.lagonaPureWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Helper method for success dialog items
  Widget _buildSuccessItem(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16.w,
            color: Colors.green.shade600,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.sp,
                color: AppTheme.neutral700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to select time using time picker
  Future<void> _selectTime(String day, String type) async {
    final dayData = _operatingHours[day]!;
    final currentTime = type == 'open' ? dayData['open'] as String : dayData['close'] as String;
    final currentTimeOfDay = _parseTimeString(currentTime);

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTimeOfDay,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.lagonaPrimaryOrange,
              onPrimary: AppTheme.lagonaPureWhite,
              surface: AppTheme.lagonaPureWhite,
              onSurface: AppTheme.lagonaDeepBlack,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final timeString = _formatTimeOfDay(picked);

      // Validate time selection
      if (type == 'open') {
        final closeTime = dayData['close'] as String;
        if (_isTimeAfter(timeString, closeTime)) {
          _showTimeValidationError('Opening time cannot be after closing time');
          return;
        }
      } else {
        final openTime = dayData['open'] as String;
        if (_isTimeAfter(openTime, timeString)) {
          _showTimeValidationError('Closing time cannot be before opening time');
          return;
        }
      }

      _updateOperatingHours(day, type, timeString);
    }
  }

  // Helper method to format time string for display
  String _formatTime(String time) {
    try {
      final timeOfDay = _parseTimeString(time);
      final hour = timeOfDay.hourOfPeriod;
      final minute = timeOfDay.minute.toString().padLeft(2, '0');
      final period = timeOfDay.period == DayPeriod.am ? 'AM' : 'PM';
      final displayHour = hour == 0 ? 12 : hour;
      return '$displayHour:$minute $period';
    } catch (e) {
      return time; // Return original if parsing fails
    }
  }

  // Helper method to parse time string to TimeOfDay
  TimeOfDay _parseTimeString(String time) {
    final parts = time.split(':');
    if (parts.length == 2) {
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    }
    return const TimeOfDay(hour: 9, minute: 0); // Default fallback
  }

  // Helper method to format TimeOfDay to 24-hour string
  String _formatTimeOfDay(TimeOfDay timeOfDay) {
    final hour = timeOfDay.hour.toString().padLeft(2, '0');
    final minute = timeOfDay.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  // Helper method to check if time1 is after time2
  bool _isTimeAfter(String time1, String time2) {
    try {
      final timeOfDay1 = _parseTimeString(time1);
      final timeOfDay2 = _parseTimeString(time2);

      final minutes1 = timeOfDay1.hour * 60 + timeOfDay1.minute;
      final minutes2 = timeOfDay2.hour * 60 + timeOfDay2.minute;

      return minutes1 > minutes2;
    } catch (e) {
      return false;
    }
  }

  // Helper method to show time validation error
  void _showTimeValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: AppTheme.lagonaPureWhite,
              size: 20.w,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppTheme.lagonaPureWhite,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.r),
        ),
      ),
    );
  }
}

