// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$ordersStreamHash() => r'8e0539ba9a28a301a80793c494f77aa6811c21bc';

/// See also [ordersStream].
@ProviderFor(ordersStream)
final ordersStreamProvider =
    AutoDisposeStreamProvider<List<OrderModel>>.internal(
  ordersStream,
  name: r'ordersStreamProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$ordersStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef OrdersStreamRef = AutoDisposeStreamProviderRef<List<OrderModel>>;
String _$pendingOrdersStreamHash() =>
    r'bfeea7928bec7dde09022ef09b250101e203a976';

/// See also [pendingOrdersStream].
@ProviderFor(pendingOrdersStream)
final pendingOrdersStreamProvider =
    AutoDisposeStreamProvider<List<OrderModel>>.internal(
  pendingOrdersStream,
  name: r'pendingOrdersStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$pendingOrdersStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PendingOrdersStreamRef = AutoDisposeStreamProviderRef<List<OrderModel>>;
String _$activeOrdersStreamHash() =>
    r'b74a09875f244c5326ad6582c6e411a633067208';

/// See also [activeOrdersStream].
@ProviderFor(activeOrdersStream)
final activeOrdersStreamProvider =
    AutoDisposeStreamProvider<List<OrderModel>>.internal(
  activeOrdersStream,
  name: r'activeOrdersStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeOrdersStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveOrdersStreamRef = AutoDisposeStreamProviderRef<List<OrderModel>>;
String _$completedOrdersStreamHash() =>
    r'9bc94af0f633de541526e30eda9fccd52f039689';

/// See also [completedOrdersStream].
@ProviderFor(completedOrdersStream)
final completedOrdersStreamProvider =
    AutoDisposeStreamProvider<List<OrderModel>>.internal(
  completedOrdersStream,
  name: r'completedOrdersStreamProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$completedOrdersStreamHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CompletedOrdersStreamRef
    = AutoDisposeStreamProviderRef<List<OrderModel>>;
String _$orderStatisticsHash() => r'815dfef76f9a6d7179e70cc208c7673df7e04e33';

/// See also [OrderStatistics].
@ProviderFor(OrderStatistics)
final orderStatisticsProvider = AutoDisposeAsyncNotifierProvider<
    OrderStatistics, Map<String, dynamic>>.internal(
  OrderStatistics.new,
  name: r'orderStatisticsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$orderStatisticsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$OrderStatistics = AutoDisposeAsyncNotifier<Map<String, dynamic>>;
String _$orderDetailsHash() => r'97b200c14ef80e2f1100fb44c83a6e63a99eca18';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$OrderDetails
    extends BuildlessAutoDisposeAsyncNotifier<OrderModel?> {
  late final String orderId;

  FutureOr<OrderModel?> build(
    String orderId,
  );
}

/// See also [OrderDetails].
@ProviderFor(OrderDetails)
const orderDetailsProvider = OrderDetailsFamily();

/// See also [OrderDetails].
class OrderDetailsFamily extends Family<AsyncValue<OrderModel?>> {
  /// See also [OrderDetails].
  const OrderDetailsFamily();

  /// See also [OrderDetails].
  OrderDetailsProvider call(
    String orderId,
  ) {
    return OrderDetailsProvider(
      orderId,
    );
  }

  @override
  OrderDetailsProvider getProviderOverride(
    covariant OrderDetailsProvider provider,
  ) {
    return call(
      provider.orderId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'orderDetailsProvider';
}

/// See also [OrderDetails].
class OrderDetailsProvider
    extends AutoDisposeAsyncNotifierProviderImpl<OrderDetails, OrderModel?> {
  /// See also [OrderDetails].
  OrderDetailsProvider(
    String orderId,
  ) : this._internal(
          () => OrderDetails()..orderId = orderId,
          from: orderDetailsProvider,
          name: r'orderDetailsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$orderDetailsHash,
          dependencies: OrderDetailsFamily._dependencies,
          allTransitiveDependencies:
              OrderDetailsFamily._allTransitiveDependencies,
          orderId: orderId,
        );

  OrderDetailsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.orderId,
  }) : super.internal();

  final String orderId;

  @override
  FutureOr<OrderModel?> runNotifierBuild(
    covariant OrderDetails notifier,
  ) {
    return notifier.build(
      orderId,
    );
  }

  @override
  Override overrideWith(OrderDetails Function() create) {
    return ProviderOverride(
      origin: this,
      override: OrderDetailsProvider._internal(
        () => create()..orderId = orderId,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        orderId: orderId,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<OrderDetails, OrderModel?>
      createElement() {
    return _OrderDetailsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is OrderDetailsProvider && other.orderId == orderId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, orderId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin OrderDetailsRef on AutoDisposeAsyncNotifierProviderRef<OrderModel?> {
  /// The parameter `orderId` of this provider.
  String get orderId;
}

class _OrderDetailsProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<OrderDetails, OrderModel?>
    with OrderDetailsRef {
  _OrderDetailsProviderElement(super.provider);

  @override
  String get orderId => (origin as OrderDetailsProvider).orderId;
}

String _$orderActionsHash() => r'e6f743a328eaefda7ed1db5f5e34a16c63a4379e';

/// See also [OrderActions].
@ProviderFor(OrderActions)
final orderActionsProvider =
    AutoDisposeAsyncNotifierProvider<OrderActions, void>.internal(
  OrderActions.new,
  name: r'orderActionsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$orderActionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$OrderActions = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
