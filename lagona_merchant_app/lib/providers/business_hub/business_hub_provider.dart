import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/business/business_hub_model.dart';
import '../../services/business_hub_validation_service.dart';

part 'business_hub_provider.g.dart';

/// Provider for Business Hub validation service
@riverpod
BusinessHubValidationService businessHubValidationService(Ref ref) {
  return BusinessHubValidationService();
}

/// Provider for getting active Business Hub by municipality and province
@riverpod
Future<BusinessHubModel?> getActiveBusinessHub(
  Ref ref,
  String municipality,
  String province,
) async {
  final service = ref.watch(businessHubValidationServiceProvider);
  return await service.getActiveBusinessHub(municipality, province);
}

/// Provider for Business Hub status monitoring (simplified)
@riverpod
Stream<BusinessHubModel?> businessHubStatusStream(
  Ref ref,
  String municipality,
  String province,
) async* {
  final service = ref.watch(businessHubValidationServiceProvider);

  // For now, just emit the current status every 30 seconds
  while (true) {
    try {
      final businessHub = await service.getActiveBusinessHub(municipality, province);
      yield businessHub;
      await Future.delayed(const Duration(seconds: 30));
    } catch (e) {
      debugPrint('Error fetching business hub: $e');
      yield null;
      await Future.delayed(const Duration(seconds: 30));
    }
  }
}

/// Provider for merchant density information
@riverpod
Future<Map<String, dynamic>?> getMerchantDensity(
  Ref ref,
  String businessHubId,
) async {
  final service = ref.watch(businessHubValidationServiceProvider);
  return await service.getMerchantDensity(businessHubId);
}

/// Provider for validating merchant territory
@riverpod
Future<bool> validateMerchantTerritory(
  Ref ref, {
  required Map<String, double> merchantCoordinates,
  required int deliveryRadius,
  required String businessHubId,
}) async {
  final service = ref.watch(businessHubValidationServiceProvider);
  return await service.validateMerchantTerritory(
    merchantCoordinates: merchantCoordinates,
    deliveryRadius: deliveryRadius,
    businessHubId: businessHubId,
  );
}

/// Provider for checking if Business Hub can accept new merchants
@riverpod
Future<bool> canBusinessHubAcceptMerchant(
  Ref ref, {
  required String businessHubId,
  required Map<String, double> merchantCoordinates,
  required int deliveryRadius,
}) async {
  final service = ref.watch(businessHubValidationServiceProvider);
  return await service.canAcceptNewMerchant(
    businessHubId: businessHubId,
    merchantCoordinates: merchantCoordinates,
    deliveryRadius: deliveryRadius,
  );
}

/// Provider for getting nearby active Business Hubs
@riverpod
Future<List<BusinessHubModel>> getNearbyBusinessHubs(
  Ref ref, {
  required double latitude,
  required double longitude,
  double radiusKm = 50.0,
}) async {
  final service = ref.watch(businessHubValidationServiceProvider);
  return await service.getNearbyActiveBusinessHubs(
    latitude: latitude,
    longitude: longitude,
    radiusKm: radiusKm,
  );
}

/// Business Hub state management provider
@riverpod
class BusinessHubSelection extends _$BusinessHubSelection {
  @override
  BusinessHubSelectionState build() {
    return const BusinessHubSelectionState();
  }

  /// Set the selected Business Hub
  void setSelectedBusinessHub(BusinessHubModel businessHub) {
    state = state.copyWith(selectedBusinessHub: businessHub);
  }

  /// Set merchant density information
  void setMerchantDensityInfo(Map<String, dynamic> densityInfo) {
    state = state.copyWith(merchantDensityInfo: densityInfo);
  }

  /// Clear the selection
  void clearSelection() {
    state = const BusinessHubSelectionState();
  }

  /// Get the current selected Business Hub
  BusinessHubModel? get selectedBusinessHub => state.selectedBusinessHub;

  /// Check if a Business Hub is selected
  bool get hasSelection => state.selectedBusinessHub != null;
}

/// State class for Business Hub selection
class BusinessHubSelectionState {
  final BusinessHubModel? selectedBusinessHub;
  final Map<String, dynamic>? merchantDensityInfo;
  final bool isLoading;
  final String? error;

  const BusinessHubSelectionState({
    this.selectedBusinessHub,
    this.merchantDensityInfo,
    this.isLoading = false,
    this.error,
  });

  BusinessHubSelectionState copyWith({
    BusinessHubModel? selectedBusinessHub,
    Map<String, dynamic>? merchantDensityInfo,
    bool? isLoading,
    String? error,
  }) {
    return BusinessHubSelectionState(
      selectedBusinessHub: selectedBusinessHub ?? this.selectedBusinessHub,
      merchantDensityInfo: merchantDensityInfo ?? this.merchantDensityInfo,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

/// Helper function to map database fields to BusinessHubModel expected format
Map<String, dynamic> _mapDatabaseToModel(Map<String, dynamic> dbData) {
  return {
    'id': dbData['id'],
    'user_id': dbData['user_id'] ?? '',
    'name': dbData['name'],
    'bhcode': dbData['bhcode'],
    'municipality': dbData['municipality'],
    'province': dbData['province'],
    'region': dbData['region'],
    'barangay': dbData['barangay'],
    'zone': dbData['zone'],
    'district': dbData['district'],
    'territory_name': dbData['territory_name'],
    'manager_name': dbData['manager_name'],
    'commission_rate': dbData['commission_rate'],
    'coordinates': dbData['coordinates'],
    'territory_boundaries': dbData['territory_boundaries'],
    'hierarchical_address': dbData['hierarchical_address'],
    'current_balance': dbData['current_balance'] ?? 0.0,
    'initial_balance': dbData['initial_balance'] ?? 0.0,
    'total_revenue': dbData['total_revenue'] ?? 0.0,
    'uses_system_commission_rate': dbData['uses_system_commission_rate'] ?? true,
    'admin_notes': dbData['admin_notes'],
    'created_at': dbData['created_at'],
    'updated_at': dbData['updated_at'],
    'created_by': dbData['created_by'],
    'last_modified_by': dbData['last_modified_by'],
  };
}