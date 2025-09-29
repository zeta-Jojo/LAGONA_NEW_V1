import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/order/order_model.dart';
import '../../services/order/order_service.dart';
import '../merchant/merchant_provider.dart';

part 'order_provider.g.dart';

// Stream provider for all orders
@riverpod
Stream<List<OrderModel>> ordersStream(Ref ref) {
  final merchant = ref.watch(merchantProvider);
  if (merchant?.id == null) {
    return Stream.value([]);
  }

  final orderService = ref.watch(orderServiceProvider);
  return orderService.getOrdersStream(merchant!.id!);
}

// Provider for pending orders
@riverpod
Stream<List<OrderModel>> pendingOrdersStream(Ref ref) async* {
  final merchant = ref.watch(merchantProvider);
  if (merchant?.id == null) {
    yield [];
    return;
  }

  final orderService = ref.watch(orderServiceProvider);
  await for (final orders in orderService.getOrdersStream(merchant!.id!)) {
    yield orders.where((order) => order.status == OrderStatus.pending).toList();
  }
}

// Provider for active orders (confirmed, preparing, ready, picked_up)
@riverpod
Stream<List<OrderModel>> activeOrdersStream(Ref ref) async* {
  final merchant = ref.watch(merchantProvider);
  if (merchant?.id == null) {
    yield [];
    return;
  }

  final orderService = ref.watch(orderServiceProvider);
  await for (final orders in orderService.getOrdersStream(merchant!.id!)) {
    yield orders.where((order) =>
      order.status == OrderStatus.confirmed ||
      order.status == OrderStatus.preparing ||
      order.status == OrderStatus.ready ||
      order.status == OrderStatus.pickedUp
    ).toList();
  }
}

// Provider for completed orders (delivered, cancelled)
@riverpod
Stream<List<OrderModel>> completedOrdersStream(Ref ref) async* {
  final merchant = ref.watch(merchantProvider);
  if (merchant?.id == null) {
    yield [];
    return;
  }

  final orderService = ref.watch(orderServiceProvider);
  await for (final orders in orderService.getOrdersStream(merchant!.id!)) {
    yield orders.where((order) =>
      order.status == OrderStatus.delivered ||
      order.status == OrderStatus.cancelled
    ).toList();
  }
}

// Provider for order statistics
@riverpod
class OrderStatistics extends _$OrderStatistics {
  @override
  Future<Map<String, dynamic>> build() async {
    final merchant = ref.watch(merchantProvider);
    if (merchant?.id == null) {
      return {};
    }

    final orderService = ref.watch(orderServiceProvider);
    return await orderService.getOrderStatistics(merchant!.id!);
  }

  // Method to refresh statistics
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final merchant = ref.read(merchantProvider);
      if (merchant?.id == null) return {};

      final orderService = ref.read(orderServiceProvider);
      return await orderService.getOrderStatistics(merchant!.id!);
    });
  }
}

// Provider for single order details
@riverpod
class OrderDetails extends _$OrderDetails {
  @override
  Future<OrderModel?> build(String orderId) async {
    if (orderId.isEmpty) return null;

    final orderService = ref.watch(orderServiceProvider);
    try {
      return await orderService.getOrderById(orderId);
    } catch (e) {
      throw Exception('Failed to load order details: $e');
    }
  }
}

// Notifier for order actions
@riverpod
class OrderActions extends _$OrderActions {
  @override
  Future<void> build() async {}

  // Accept order
  Future<bool> acceptOrder(String orderId) async {
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() async {
      final orderService = ref.read(orderServiceProvider);
      await orderService.acceptOrder(orderId);

      // Refresh statistics
      ref.invalidate(orderStatisticsProvider);
      return true;
    });

    state = result;
    return result.hasValue && result.value == true;
  }

  // Reject order
  Future<bool> rejectOrder(String orderId) async {
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() async {
      final orderService = ref.read(orderServiceProvider);
      await orderService.rejectOrder(orderId);

      // Refresh statistics
      ref.invalidate(orderStatisticsProvider);
      return true;
    });

    state = result;
    return result.hasValue && result.value == true;
  }

  // Start preparing order
  Future<bool> startPreparing(String orderId) async {
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() async {
      final orderService = ref.read(orderServiceProvider);
      await orderService.startPreparing(orderId);

      // Refresh statistics
      ref.invalidate(orderStatisticsProvider);
      return true;
    });

    state = result;
    return result.hasValue && result.value == true;
  }

  // Mark order as ready
  Future<bool> markAsReady(String orderId) async {
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() async {
      final orderService = ref.read(orderServiceProvider);
      await orderService.markAsReady(orderId);

      // Refresh statistics
      ref.invalidate(orderStatisticsProvider);
      return true;
    });

    state = result;
    return result.hasValue && result.value == true;
  }

  // Update order status
  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    state = const AsyncValue.loading();

    final result = await AsyncValue.guard(() async {
      final orderService = ref.read(orderServiceProvider);
      await orderService.updateOrderStatus(orderId, status);

      // Refresh statistics
      ref.invalidate(orderStatisticsProvider);
      return true;
    });

    state = result;
    return result.hasValue && result.value == true;
  }
}