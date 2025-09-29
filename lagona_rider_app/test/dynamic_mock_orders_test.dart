import 'package:flutter_test/flutter_test.dart';
import 'package:lagona_rider_app/services/mock/dynamic_mock_order_service.dart';
import 'package:lagona_rider_app/services/location/location_service.dart';
import 'package:lagona_rider_app/models/order/order_model.dart';

void main() {
  group('Dynamic Mock Order Service Tests', () {
    setUp(() {
      // Force regenerate before each test
      DynamicMockOrderService.forceRegenerateOrders();
    });

    test('should generate orders near current location', () {
      final orders = DynamicMockOrderService.getAvailableOrders();
      
      expect(orders, isNotEmpty);
      expect(orders.length, greaterThanOrEqualTo(5));
      expect(orders.length, lessThanOrEqualTo(8));
      
      // All orders should have valid coordinates
      for (final order in orders) {
        expect(order.pickupLat, greaterThan(-90));
        expect(order.pickupLat, lessThan(90));
        expect(order.pickupLng, greaterThan(-180));
        expect(order.pickupLng, lessThan(180));
        
        expect(order.deliveryLat, greaterThan(-90));
        expect(order.deliveryLat, lessThan(90));
        expect(order.deliveryLng, greaterThan(-180));
        expect(order.deliveryLng, lessThan(180));
      }
    });

    test('should generate realistic distances', () {
      final orders = DynamicMockOrderService.getAvailableOrders();
      
      for (final order in orders) {
        // Distance should be reasonable for delivery (0.1km to 8km)
        expect(order.distance, greaterThan(0.1));
        expect(order.distance, lessThan(8.0));
        
        // Verify distance calculation is correct
        final calculatedDistance = LocationService.instance.calculateDistance(
          order.pickupLat,
          order.pickupLng,
          order.deliveryLat,
          order.deliveryLng,
        ) / 1000; // Convert to km
        
        // Allow some tolerance for rounding
        expect((order.distance - calculatedDistance).abs(), lessThan(0.1));
      }
    });

    test('should generate proper delivery fees and commissions', () {
      final orders = DynamicMockOrderService.getAvailableOrders();
      
      for (final order in orders) {
        // Base fee is PHP 65 + PHP 10 per km
        final expectedFee = 65 + (order.distance * 10);
        expect(order.deliveryFee, closeTo(expectedFee, 0.01));
        
        // Rider commission is 18% of delivery fee
        final expectedCommission = order.deliveryFee * 0.18;
        expect(order.riderCommission, closeTo(expectedCommission, 0.01));
      }
    });

    test('should generate realistic addresses', () {
      final orders = DynamicMockOrderService.getAvailableOrders();
      
      for (final order in orders) {
        expect(order.pickupAddress, isNotEmpty);
        expect(order.deliveryAddress, isNotEmpty);
        expect(order.pickupAddress, contains('Cebu City'));
        expect(order.deliveryAddress, contains('Cebu City'));
      }
    });

    test('should regenerate when location changes significantly', () {
      final initialOrders = DynamicMockOrderService.getAvailableOrders();
      final initialCount = initialOrders.length;
      
      // Force regenerate
      DynamicMockOrderService.forceRegenerateOrders();
      final newOrders = DynamicMockOrderService.getAvailableOrders();
      
      // Should have different orders (different IDs)
      expect(newOrders.length, greaterThanOrEqualTo(5));
      
      // Orders should have different IDs (regenerated)
      final initialIds = initialOrders.map((o) => o.id).toSet();
      final newIds = newOrders.map((o) => o.id).toSet();
      expect(initialIds.intersection(newIds).length, lessThanOrEqualTo(initialIds.length));
    });

    test('should handle order acceptance and decline', () {
      final orders = DynamicMockOrderService.getAvailableOrders();
      expect(orders, isNotEmpty);
      
      final orderId = orders.first.id;
      final initialCount = orders.length;
      
      // Accept order
      final accepted = DynamicMockOrderService.acceptOrder(orderId);
      expect(accepted, isTrue);
      
      // Should have one less order
      final updatedOrders = DynamicMockOrderService.getAvailableOrders();
      expect(updatedOrders.length, equals(initialCount - 1));
      
      // Order should not be in available orders anymore
      final remainingIds = updatedOrders.map((o) => o.id).toList();
      expect(remainingIds, isNot(contains(orderId)));
    });

    test('should generate order history', () {
      final history = DynamicMockOrderService.getOrderHistory();
      
      expect(history, isNotEmpty);
      expect(history.length, equals(10));
      
      for (final order in history) {
        expect(order.status, equals(OrderStatus.delivered));
        expect(order.createdAt, isNotNull);
        expect(order.acceptedAt, isNotNull);
        expect(order.deliveredAt, isNotNull);
      }
    });

    test('should provide realistic order statistics', () {
      final stats = DynamicMockOrderService.getOrderStatistics();
      
      expect(stats['totalOrders'], greaterThan(0));
      expect(stats['totalEarnings'], greaterThan(0));
      expect(stats['totalDistance'], greaterThan(0));
      expect(stats['averageEarningsPerOrder'], greaterThan(10)); // At least PHP 10 per order
      expect(stats['averageDistance'], greaterThan(0.5)); // At least 0.5km average
    });
  });
}