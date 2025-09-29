import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/order/order_model.dart';
import '../supabase/supabase_service.dart';

part 'order_service.g.dart';

@riverpod
OrderService orderService(Ref ref) {
  final supabase = ref.watch(supabaseServiceProvider);
  return OrderService(supabase);
}

class OrderService {
  final SupabaseClient _supabase;

  OrderService(this._supabase);

  // Get orders for a specific merchant with real-time streaming
  Stream<List<OrderModel>> getOrdersStream(String merchantId) {
    return _supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('merchant_id', merchantId)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => _parseOrderFromJson(json)).toList());
  }

  // Get orders by status
  Future<List<OrderModel>> getOrdersByStatus(String merchantId, OrderStatus status) async {
    try {
      final response = await _supabase
          .from('orders')
          .select(_getOrderSelectQuery())
          .eq('merchant_id', merchantId)
          .eq('status', status.name)
          .order('created_at', ascending: false);

      return response.map((json) => _parseOrderFromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get orders by status: $e');
    }
  }

  // Get recent orders (last 10)
  Future<List<OrderModel>> getRecentOrders(String merchantId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select(_getOrderSelectQuery())
          .eq('merchant_id', merchantId)
          .order('created_at', ascending: false)
          .limit(10);

      return response.map((json) => _parseOrderFromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get recent orders: $e');
    }
  }

  // Get single order with full details
  Future<OrderModel> getOrderById(String orderId) async {
    try {
      final response = await _supabase
          .from('orders')
          .select(_getOrderSelectQuery())
          .eq('id', orderId)
          .single();

      return _parseOrderFromJson(response);
    } catch (e) {
      throw Exception('Failed to get order: $e');
    }
  }

  // Update order status
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      final response = await _supabase
          .from('orders')
          .update({
            'status': status.name,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId)
          .select(_getOrderSelectQuery())
          .single();

      return _parseOrderFromJson(response);
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // Accept order
  Future<OrderModel> acceptOrder(String orderId) async {
    return await updateOrderStatus(orderId, OrderStatus.confirmed);
  }

  // Reject order
  Future<OrderModel> rejectOrder(String orderId) async {
    return await updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  // Start preparing order
  Future<OrderModel> startPreparing(String orderId) async {
    return await updateOrderStatus(orderId, OrderStatus.preparing);
  }

  // Mark order as ready
  Future<OrderModel> markAsReady(String orderId) async {
    return await updateOrderStatus(orderId, OrderStatus.ready);
  }

  // Get order statistics for merchant
  Future<Map<String, dynamic>> getOrderStatistics(String merchantId) async {
    try {
      // Get today's date range
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));

      final response = await _supabase
          .from('orders')
          .select('status, total_amount, created_at')
          .eq('merchant_id', merchantId)
          .gte('created_at', today.toIso8601String())
          .lt('created_at', tomorrow.toIso8601String());

      int totalOrders = response.length;
      int pendingOrders = 0;
      int completedOrders = 0;
      double totalRevenue = 0;

      for (final order in response) {
        final status = order['status'] as String;
        final amount = (order['total_amount'] as num).toDouble();

        switch (status) {
          case 'pending':
            pendingOrders++;
            break;
          case 'delivered':
            completedOrders++;
            totalRevenue += amount;
            break;
          case 'confirmed':
          case 'preparing':
          case 'ready':
          case 'picked_up':
            totalRevenue += amount;
            break;
        }
      }

      return {
        'today_orders': totalOrders,
        'pending_orders': pendingOrders,
        'completed_orders': completedOrders,
        'revenue_today': totalRevenue,
        'recent_orders': await getRecentOrders(merchantId),
      };
    } catch (e) {
      throw Exception('Failed to get order statistics: $e');
    }
  }

  // Get orders by date range
  Future<List<OrderModel>> getOrdersByDateRange(
    String merchantId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final response = await _supabase
          .from('orders')
          .select(_getOrderSelectQuery())
          .eq('merchant_id', merchantId)
          .gte('created_at', startDate.toIso8601String())
          .lte('created_at', endDate.toIso8601String())
          .order('created_at', ascending: false);

      return response.map((json) => _parseOrderFromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get orders by date range: $e');
    }
  }

  // Private helper methods
  String _getOrderSelectQuery() {
    return '''
      id,
      customer_id,
      merchant_id,
      rider_id,
      loading_station_id,
      business_hub_id,
      status,
      total_amount,
      delivery_fee,
      distance_km,
      commission_distributed,
      created_at,
      updated_at,
      order_items (
        id,
        order_id,
        item_id,
        quantity,
        unit_price,
        total_price,
        variations,
        special_instructions,
        merchant_items (
          name,
          image_url
        )
      ),
      users:customer_id (
        id,
        full_name,
        phone_number,
        profile_image_url
      )
    ''';
  }

  OrderModel _parseOrderFromJson(Map<String, dynamic> json) {
    // Parse order items
    List<OrderItemModel>? items;
    if (json['order_items'] != null) {
      items = (json['order_items'] as List).map((item) {
        final merchantItem = item['merchant_items'] ?? {};
        return OrderItemModel(
          id: item['id'] as String,
          orderId: item['order_id'] as String,
          itemId: item['item_id'] as String,
          quantity: item['quantity'] as int,
          unitPrice: (item['unit_price'] as num).toDouble(),
          totalPrice: (item['total_price'] as num).toDouble(),
          variations: (item['variations'] as Map<String, dynamic>?) ?? {},
          specialInstructions: item['special_instructions'] as String?,
          itemName: merchantItem['name'] as String?,
          itemImageUrl: merchantItem['image_url'] as String?,
        );
      }).toList();
    }

    // Parse customer info
    CustomerInfo? customer;
    if (json['users'] != null) {
      final userData = json['users'] as Map<String, dynamic>;
      customer = CustomerInfo(
        id: userData['id'] as String,
        fullName: userData['full_name'] as String? ?? '',
        phoneNumber: userData['phone_number'] as String?,
        profileImageUrl: userData['profile_image_url'] as String?,
      );
    }

    // Parse order status
    OrderStatus status;
    switch (json['status'] as String) {
      case 'pending':
        status = OrderStatus.pending;
        break;
      case 'confirmed':
        status = OrderStatus.confirmed;
        break;
      case 'preparing':
        status = OrderStatus.preparing;
        break;
      case 'ready':
        status = OrderStatus.ready;
        break;
      case 'picked_up':
        status = OrderStatus.pickedUp;
        break;
      case 'delivered':
        status = OrderStatus.delivered;
        break;
      case 'cancelled':
        status = OrderStatus.cancelled;
        break;
      default:
        status = OrderStatus.pending;
    }

    return OrderModel(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      merchantId: json['merchant_id'] as String,
      riderId: json['rider_id'] as String?,
      loadingStationId: json['loading_station_id'] as String?,
      businessHubId: json['business_hub_id'] as String?,
      status: status,
      totalAmount: (json['total_amount'] as num).toDouble(),
      deliveryFee: (json['delivery_fee'] as num).toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
      commissionDistributed: json['commission_distributed'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      items: items,
      customer: customer,
    );
  }
}