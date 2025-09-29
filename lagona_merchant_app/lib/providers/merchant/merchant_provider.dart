import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../services/merchant/merchant_service.dart';
import '../../services/auth/auth_service.dart';
import '../../models/merchant/merchant_model.dart';
import '../../models/user/user_model.dart';
import '../auth/auth_provider.dart';

part 'merchant_provider.g.dart';

// Merchant state class
class MerchantState {
  final MerchantModel? merchant;
  final bool isLoading;
  final String? error;
  final MerchantStatus status;

  const MerchantState({
    this.merchant,
    this.isLoading = false,
    this.error,
    this.status = MerchantStatus.notRegistered,
  });

  MerchantState copyWith({
    MerchantModel? merchant,
    bool? isLoading,
    String? error,
    MerchantStatus? status,
  }) {
    return MerchantState(
      merchant: merchant ?? this.merchant,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      status: status ?? this.status,
    );
  }
}

enum MerchantStatus {
  notRegistered,
  pendingApproval,
  active,
  inactive,
  suspended,
  rejected,
}

// Merchant StateNotifier
class MerchantNotifier extends StateNotifier<MerchantState> {
  final Ref ref;
  final MerchantService _merchantService;

  MerchantNotifier(this.ref, this._merchantService) : super(const MerchantState());

  // Load merchant profile
  Future<void> loadMerchantProfile(String userId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final merchant = await _merchantService.getMerchantByUserId(userId);

      if (merchant != null) {
        final status = _mapStringToStatus(merchant.status);
        state = state.copyWith(
          merchant: merchant,
          status: status,
          isLoading: false,
        );
      } else {
        state = state.copyWith(
          merchant: null,
          status: MerchantStatus.notRegistered,
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Register new merchant
  Future<bool> registerMerchant(MerchantModel merchant) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final registeredMerchant = await _merchantService.registerMerchant(merchant);

      if (registeredMerchant != null) {
        state = state.copyWith(
          merchant: registeredMerchant,
          status: MerchantStatus.pendingApproval,
          isLoading: false,
        );
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        error: 'Failed to register merchant',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // Register merchant with authentication
  Future<bool> registerMerchantWithAuth({
    required MerchantModel merchant,
    required String email,
    required String password,
    required String managerName,
    File? dtiDocument,
    File? businessLogo,
    File? gcashQrCode,
    File? businessPermitFile,
    File? birDocument,
    File? dohSanitaryDocument,
  }) async {
    debugPrint('🚀 [MERCHANT_PROVIDER] Starting merchant registration with auth');
    debugPrint('   • Email: $email');
    debugPrint('   • Business: ${merchant.businessName}');
    debugPrint('   • Territory: ${merchant.municipality}, ${merchant.province}');
    debugPrint('   • BHCODE: ${merchant.bhcode}');

    state = state.copyWith(isLoading: true, error: null);

    try {
      debugPrint('📝 [MERCHANT_PROVIDER] Step 1: Creating auth user account...');

      // First, register the user account
      // ✅ Enhanced debug logging for operating hours data flow
      debugPrint('🕐 [MERCHANT_PROVIDER] === Operating Hours Debug Trace ===');
      debugPrint('🕐 [MERCHANT_PROVIDER] Operating hours from MerchantModel:');
      debugPrint('   • Raw value: ${merchant.operatingHours}');
      debugPrint('   • Type: ${merchant.operatingHours.runtimeType}');
      debugPrint('   • Is null: ${merchant.operatingHours == null}');
      if (merchant.operatingHours != null) {
        final hours = merchant.operatingHours!;
        debugPrint('   • Keys: ${hours.keys.join(', ')}');
        debugPrint('   • Monday: ${hours['monday']}');
        debugPrint('   • Sample day structure: ${hours.values.first}');
      }
      debugPrint('🕐 [MERCHANT_PROVIDER] Passing operating hours to AuthService...');

      final authService = ref.read(authServiceProvider);
      final authResult = await authService.signUp(
        email: email,
        password: password,
        fullName: managerName,
        phoneNumber: merchant.contactNumber ?? '',
        role: UserRole.merchant,
        dtiDocument: dtiDocument,
        businessLogo: businessLogo,
        gcashQrCode: gcashQrCode,
        businessPermitFile: businessPermitFile,
        birDocument: birDocument,
        dohSanitaryDocument: dohSanitaryDocument,
        businessData: {
          'name': merchant.businessName,
          'municipality': merchant.municipality ?? '',
          'province': merchant.province ?? '',
          'restaurant_type': merchant.businessType,
          'business_description': merchant.businessDescription ?? '',
          'operating_hours': merchant.operatingHours, // ✅ FIX: Add missing operating hours
          'phone_number': merchant.contactNumber ?? '',
          'bhcode': merchant.bhcode ?? '', // Use proper bhcode from merchant model
          'coordinates': _buildCoordinatesMap(merchant),
          'location': _buildLocationData(merchant), // Include unified location data
          'gcash_number': merchant.gcashNumber ?? '',
          'location_validation_status': merchant.location?.validationStatus.value ?? 'pending',
          'is_within_territory_bounds': merchant.location?.territory?.isWithinBounds ?? false,
          'distance_from_hub_center': merchant.location?.territory?.distanceFromCenter ?? 0.0,
          'location_selected_at': merchant.location?.territory?.selectedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
          'location_accuracy_meters': merchant.location?.accuracyMeters ?? 0.0,
        },
      );

      debugPrint('✅ [MERCHANT_PROVIDER] Step 1 completed: Auth user created');
      debugPrint('   • User ID: ${authResult.id}');
      debugPrint('   • Email: ${authResult.email}');
      debugPrint('   • Role: ${authResult.role}');

      debugPrint('📱 [MERCHANT_PROVIDER] Step 2: Updating auth provider state...');
      // The AuthService.signUp method already creates both user and merchant records
      // So we just need to update the auth provider state with the returned user
      ref.read(authNotifierProvider.notifier).setCurrentUser(authResult);
      debugPrint('✅ [MERCHANT_PROVIDER] Step 2 completed: Auth state updated');

      debugPrint('🔍 [MERCHANT_PROVIDER] Step 3: Retrieving created merchant record...');
      // Get the merchant record that was created by the auth service
      final merchantRecord = await _merchantService.getMerchantByUserId(authResult.id);

      if (merchantRecord != null) {
        debugPrint('✅ [MERCHANT_PROVIDER] Step 3 completed: Merchant record found');
        debugPrint('   • Merchant ID: ${merchantRecord.id}');
        debugPrint('   • Business Name: ${merchantRecord.businessName}');
        debugPrint('   • Status: ${merchantRecord.status}');
        debugPrint('   • MCODE: ${merchantRecord.mcode}');

        state = state.copyWith(
          merchant: merchantRecord,
          status: MerchantStatus.pendingApproval,
          isLoading: false,
        );

        debugPrint('🎉 [MERCHANT_PROVIDER] Registration completed successfully!');
        return true;
      }

      debugPrint('❌ [MERCHANT_PROVIDER] Step 3 failed: Merchant record not found');
      debugPrint('   • User was created but merchant record is missing');
      debugPrint('   • This indicates the _createMerchant() method failed silently');

      state = state.copyWith(
        isLoading: false,
        error: 'Failed to register merchant profile - merchant record not created',
      );
      return false;
    } catch (e, stackTrace) {
      debugPrint('💥 [MERCHANT_PROVIDER] Registration failed with exception:');
      debugPrint('   • Error: ${e.toString()}');
      debugPrint('   • Type: ${e.runtimeType}');
      debugPrint('   • Stack trace: $stackTrace');

      state = state.copyWith(
        isLoading: false,
        error: 'Registration failed: ${e.toString()}',
      );
      return false;
    }
  }

  // Update merchant profile
  Future<bool> updateMerchantProfile(MerchantModel updates) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedMerchant = await _merchantService.updateMerchant(updates);

      if (updatedMerchant != null) {
        state = state.copyWith(
          merchant: updatedMerchant,
          isLoading: false,
        );
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update merchant profile',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // Clear merchant data
  void clearMerchant() {
    state = const MerchantState();
  }

  // Sync document URLs for existing merchants (fix legacy field issues)
  Future<Map<String, dynamic>> syncDocumentUrls({String? specificMerchantId}) async {
    try {
      debugPrint('🔄 [MERCHANT_PROVIDER] Starting document URL sync...');

      final result = await _merchantService.syncAllMerchantDocumentUrls(
        specificMerchantId: specificMerchantId,
      );

      debugPrint('✅ [MERCHANT_PROVIDER] Document URL sync completed');
      debugPrint('   • Success: ${result['success']}');
      debugPrint('   • Merchants synced: ${result['merchants_synced']}');
      debugPrint('   • Documents synced: ${result['total_documents_synced']}');

      return result;
    } catch (e) {
      debugPrint('❌ [MERCHANT_PROVIDER] Document URL sync failed: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Helper method to map string status to enum
  MerchantStatus _mapStringToStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return MerchantStatus.active;
      case 'inactive':
        return MerchantStatus.inactive;
      case 'pending':
        return MerchantStatus.pendingApproval;
      case 'suspended':
        return MerchantStatus.suspended;
      case 'rejected':
        return MerchantStatus.rejected;
      default:
        return MerchantStatus.notRegistered;
    }
  }

  // Helper method to build type-safe coordinates map
  Map<String, dynamic> _buildCoordinatesMap(MerchantModel merchant) {
    // Prefer new location data, fallback to deprecated coordinates
    if (merchant.location != null) {
      return {
        'latitude': merchant.location!.coordinates.latitude,
        'longitude': merchant.location!.coordinates.longitude,
      };
    }

    // ignore: deprecated_member_use_from_same_package
    if (merchant.coordinates != null && merchant.coordinates!.isNotEmpty) {
      // ignore: deprecated_member_use_from_same_package
      final coords = merchant.coordinates!;
      return {
        'latitude': (coords['latitude'] as num?)?.toDouble() ?? 0.0,
        'longitude': (coords['longitude'] as num?)?.toDouble() ?? 0.0,
      };
    }

    // Return empty coordinates as fallback
    return {
      'latitude': 0.0,
      'longitude': 0.0,
    };
  }

  // Helper method to build type-safe location data
  Map<String, dynamic>? _buildLocationData(MerchantModel merchant) {
    // Prefer new unified location field
    if (merchant.location != null) {
      return merchant.location!.toJson();
    }

    // Fallback: build from deprecated fields if available
    // ignore: deprecated_member_use_from_same_package
    if (merchant.coordinates != null && merchant.coordinates!.isNotEmpty) {
      return merchant.locationFromDeprecatedFields?.toJson();
    }

    // Return null if no location data available
    return null;
  }
}

// Merchant Service Provider
@riverpod
MerchantService merchantService(Ref ref) {
  return MerchantService();
}

// Merchant StateNotifier Provider
final merchantNotifierProvider = StateNotifierProvider<MerchantNotifier, MerchantState>((ref) {
  final merchantService = ref.watch(merchantServiceProvider);
  return MerchantNotifier(ref, merchantService);
});

// Convenience providers
final merchantProvider = Provider<MerchantModel?>((ref) {
  return ref.watch(merchantNotifierProvider).merchant;
});

final merchantStatusProvider = Provider<MerchantStatus>((ref) {
  return ref.watch(merchantNotifierProvider).status;
});

final isMerchantLoadingProvider = Provider<bool>((ref) {
  return ref.watch(merchantNotifierProvider).isLoading;
});

final merchantErrorProvider = Provider<String?>((ref) {
  return ref.watch(merchantNotifierProvider).error;
});