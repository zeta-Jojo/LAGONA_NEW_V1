import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/business/business_hub_model.dart';
import '../../services/business_hub/business_hub_service.dart';

part 'business_hub_provider.g.dart';

@riverpod
class BusinessHubNotifier extends _$BusinessHubNotifier {
  @override
  FutureOr<BusinessHubModel?> build() async {
    return await _fetchCurrentBusinessHub();
  }

  Future<BusinessHubModel?> _fetchCurrentBusinessHub() async {
    try {
      final service = ref.read(businessHubServiceProvider);
      return await service.getCurrentBusinessHub();
    } catch (e) {
      throw Exception('Failed to load business hub: $e');
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchCurrentBusinessHub());
  }
}

@riverpod
Future<Map<String, dynamic>> businessHubStats(Ref ref, String businessHubId) async {
  final service = ref.read(businessHubServiceProvider);
  return await service.getBusinessHubStats(businessHubId);
}

@riverpod
Future<List<Map<String, dynamic>>> loadingStations(Ref ref, String businessHubId) async {
  final service = ref.read(businessHubServiceProvider);
  return await service.getLoadingStations(businessHubId);
}

@riverpod
Future<List<Map<String, dynamic>>> merchantsInTerritory(Ref ref, String businessHubId) async {
  final service = ref.read(businessHubServiceProvider);
  return await service.getMerchantsInTerritory(businessHubId);
}

@riverpod
Future<List<Map<String, dynamic>>> recentOrders(Ref ref, String businessHubId) async {
  final service = ref.read(businessHubServiceProvider);
  return await service.getRecentOrders(businessHubId);
}

@riverpod
Stream<Map<String, dynamic>?> businessHubStream(Ref ref, String businessHubId) {
  final service = ref.read(businessHubServiceProvider);
  return service.watchBusinessHub(businessHubId);
}