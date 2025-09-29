// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_hub_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$businessHubStatsHash() => r'79212d155c4b03d5bf69fcf07bc1a297dad79320';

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

/// See also [businessHubStats].
@ProviderFor(businessHubStats)
const businessHubStatsProvider = BusinessHubStatsFamily();

/// See also [businessHubStats].
class BusinessHubStatsFamily extends Family<AsyncValue<Map<String, dynamic>>> {
  /// See also [businessHubStats].
  const BusinessHubStatsFamily();

  /// See also [businessHubStats].
  BusinessHubStatsProvider call(
    String businessHubId,
  ) {
    return BusinessHubStatsProvider(
      businessHubId,
    );
  }

  @override
  BusinessHubStatsProvider getProviderOverride(
    covariant BusinessHubStatsProvider provider,
  ) {
    return call(
      provider.businessHubId,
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
  String? get name => r'businessHubStatsProvider';
}

/// See also [businessHubStats].
class BusinessHubStatsProvider
    extends AutoDisposeFutureProvider<Map<String, dynamic>> {
  /// See also [businessHubStats].
  BusinessHubStatsProvider(
    String businessHubId,
  ) : this._internal(
          (ref) => businessHubStats(
            ref as BusinessHubStatsRef,
            businessHubId,
          ),
          from: businessHubStatsProvider,
          name: r'businessHubStatsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$businessHubStatsHash,
          dependencies: BusinessHubStatsFamily._dependencies,
          allTransitiveDependencies:
              BusinessHubStatsFamily._allTransitiveDependencies,
          businessHubId: businessHubId,
        );

  BusinessHubStatsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.businessHubId,
  }) : super.internal();

  final String businessHubId;

  @override
  Override overrideWith(
    FutureOr<Map<String, dynamic>> Function(BusinessHubStatsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BusinessHubStatsProvider._internal(
        (ref) => create(ref as BusinessHubStatsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        businessHubId: businessHubId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<Map<String, dynamic>> createElement() {
    return _BusinessHubStatsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BusinessHubStatsProvider &&
        other.businessHubId == businessHubId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, businessHubId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BusinessHubStatsRef
    on AutoDisposeFutureProviderRef<Map<String, dynamic>> {
  /// The parameter `businessHubId` of this provider.
  String get businessHubId;
}

class _BusinessHubStatsProviderElement
    extends AutoDisposeFutureProviderElement<Map<String, dynamic>>
    with BusinessHubStatsRef {
  _BusinessHubStatsProviderElement(super.provider);

  @override
  String get businessHubId =>
      (origin as BusinessHubStatsProvider).businessHubId;
}

String _$loadingStationsHash() => r'70f5227b51f7106cc52b29fae99c641455fac62a';

/// See also [loadingStations].
@ProviderFor(loadingStations)
const loadingStationsProvider = LoadingStationsFamily();

/// See also [loadingStations].
class LoadingStationsFamily
    extends Family<AsyncValue<List<Map<String, dynamic>>>> {
  /// See also [loadingStations].
  const LoadingStationsFamily();

  /// See also [loadingStations].
  LoadingStationsProvider call(
    String businessHubId,
  ) {
    return LoadingStationsProvider(
      businessHubId,
    );
  }

  @override
  LoadingStationsProvider getProviderOverride(
    covariant LoadingStationsProvider provider,
  ) {
    return call(
      provider.businessHubId,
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
  String? get name => r'loadingStationsProvider';
}

/// See also [loadingStations].
class LoadingStationsProvider
    extends AutoDisposeFutureProvider<List<Map<String, dynamic>>> {
  /// See also [loadingStations].
  LoadingStationsProvider(
    String businessHubId,
  ) : this._internal(
          (ref) => loadingStations(
            ref as LoadingStationsRef,
            businessHubId,
          ),
          from: loadingStationsProvider,
          name: r'loadingStationsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$loadingStationsHash,
          dependencies: LoadingStationsFamily._dependencies,
          allTransitiveDependencies:
              LoadingStationsFamily._allTransitiveDependencies,
          businessHubId: businessHubId,
        );

  LoadingStationsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.businessHubId,
  }) : super.internal();

  final String businessHubId;

  @override
  Override overrideWith(
    FutureOr<List<Map<String, dynamic>>> Function(LoadingStationsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: LoadingStationsProvider._internal(
        (ref) => create(ref as LoadingStationsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        businessHubId: businessHubId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Map<String, dynamic>>> createElement() {
    return _LoadingStationsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is LoadingStationsProvider &&
        other.businessHubId == businessHubId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, businessHubId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin LoadingStationsRef
    on AutoDisposeFutureProviderRef<List<Map<String, dynamic>>> {
  /// The parameter `businessHubId` of this provider.
  String get businessHubId;
}

class _LoadingStationsProviderElement
    extends AutoDisposeFutureProviderElement<List<Map<String, dynamic>>>
    with LoadingStationsRef {
  _LoadingStationsProviderElement(super.provider);

  @override
  String get businessHubId => (origin as LoadingStationsProvider).businessHubId;
}

String _$merchantsInTerritoryHash() =>
    r'7966b03efb02b6f048b5c2b39aed17788606aa2d';

/// See also [merchantsInTerritory].
@ProviderFor(merchantsInTerritory)
const merchantsInTerritoryProvider = MerchantsInTerritoryFamily();

/// See also [merchantsInTerritory].
class MerchantsInTerritoryFamily
    extends Family<AsyncValue<List<Map<String, dynamic>>>> {
  /// See also [merchantsInTerritory].
  const MerchantsInTerritoryFamily();

  /// See also [merchantsInTerritory].
  MerchantsInTerritoryProvider call(
    String businessHubId,
  ) {
    return MerchantsInTerritoryProvider(
      businessHubId,
    );
  }

  @override
  MerchantsInTerritoryProvider getProviderOverride(
    covariant MerchantsInTerritoryProvider provider,
  ) {
    return call(
      provider.businessHubId,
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
  String? get name => r'merchantsInTerritoryProvider';
}

/// See also [merchantsInTerritory].
class MerchantsInTerritoryProvider
    extends AutoDisposeFutureProvider<List<Map<String, dynamic>>> {
  /// See also [merchantsInTerritory].
  MerchantsInTerritoryProvider(
    String businessHubId,
  ) : this._internal(
          (ref) => merchantsInTerritory(
            ref as MerchantsInTerritoryRef,
            businessHubId,
          ),
          from: merchantsInTerritoryProvider,
          name: r'merchantsInTerritoryProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$merchantsInTerritoryHash,
          dependencies: MerchantsInTerritoryFamily._dependencies,
          allTransitiveDependencies:
              MerchantsInTerritoryFamily._allTransitiveDependencies,
          businessHubId: businessHubId,
        );

  MerchantsInTerritoryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.businessHubId,
  }) : super.internal();

  final String businessHubId;

  @override
  Override overrideWith(
    FutureOr<List<Map<String, dynamic>>> Function(
            MerchantsInTerritoryRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MerchantsInTerritoryProvider._internal(
        (ref) => create(ref as MerchantsInTerritoryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        businessHubId: businessHubId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Map<String, dynamic>>> createElement() {
    return _MerchantsInTerritoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MerchantsInTerritoryProvider &&
        other.businessHubId == businessHubId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, businessHubId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MerchantsInTerritoryRef
    on AutoDisposeFutureProviderRef<List<Map<String, dynamic>>> {
  /// The parameter `businessHubId` of this provider.
  String get businessHubId;
}

class _MerchantsInTerritoryProviderElement
    extends AutoDisposeFutureProviderElement<List<Map<String, dynamic>>>
    with MerchantsInTerritoryRef {
  _MerchantsInTerritoryProviderElement(super.provider);

  @override
  String get businessHubId =>
      (origin as MerchantsInTerritoryProvider).businessHubId;
}

String _$recentOrdersHash() => r'b8502d3b7d19d04924ee79fb2c422eb6e230af1c';

/// See also [recentOrders].
@ProviderFor(recentOrders)
const recentOrdersProvider = RecentOrdersFamily();

/// See also [recentOrders].
class RecentOrdersFamily
    extends Family<AsyncValue<List<Map<String, dynamic>>>> {
  /// See also [recentOrders].
  const RecentOrdersFamily();

  /// See also [recentOrders].
  RecentOrdersProvider call(
    String businessHubId,
  ) {
    return RecentOrdersProvider(
      businessHubId,
    );
  }

  @override
  RecentOrdersProvider getProviderOverride(
    covariant RecentOrdersProvider provider,
  ) {
    return call(
      provider.businessHubId,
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
  String? get name => r'recentOrdersProvider';
}

/// See also [recentOrders].
class RecentOrdersProvider
    extends AutoDisposeFutureProvider<List<Map<String, dynamic>>> {
  /// See also [recentOrders].
  RecentOrdersProvider(
    String businessHubId,
  ) : this._internal(
          (ref) => recentOrders(
            ref as RecentOrdersRef,
            businessHubId,
          ),
          from: recentOrdersProvider,
          name: r'recentOrdersProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$recentOrdersHash,
          dependencies: RecentOrdersFamily._dependencies,
          allTransitiveDependencies:
              RecentOrdersFamily._allTransitiveDependencies,
          businessHubId: businessHubId,
        );

  RecentOrdersProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.businessHubId,
  }) : super.internal();

  final String businessHubId;

  @override
  Override overrideWith(
    FutureOr<List<Map<String, dynamic>>> Function(RecentOrdersRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: RecentOrdersProvider._internal(
        (ref) => create(ref as RecentOrdersRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        businessHubId: businessHubId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Map<String, dynamic>>> createElement() {
    return _RecentOrdersProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is RecentOrdersProvider &&
        other.businessHubId == businessHubId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, businessHubId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin RecentOrdersRef
    on AutoDisposeFutureProviderRef<List<Map<String, dynamic>>> {
  /// The parameter `businessHubId` of this provider.
  String get businessHubId;
}

class _RecentOrdersProviderElement
    extends AutoDisposeFutureProviderElement<List<Map<String, dynamic>>>
    with RecentOrdersRef {
  _RecentOrdersProviderElement(super.provider);

  @override
  String get businessHubId => (origin as RecentOrdersProvider).businessHubId;
}

String _$businessHubStreamHash() => r'e9810638e683c5ab0fd68ec7ced2d57fef52c32a';

/// See also [businessHubStream].
@ProviderFor(businessHubStream)
const businessHubStreamProvider = BusinessHubStreamFamily();

/// See also [businessHubStream].
class BusinessHubStreamFamily
    extends Family<AsyncValue<Map<String, dynamic>?>> {
  /// See also [businessHubStream].
  const BusinessHubStreamFamily();

  /// See also [businessHubStream].
  BusinessHubStreamProvider call(
    String businessHubId,
  ) {
    return BusinessHubStreamProvider(
      businessHubId,
    );
  }

  @override
  BusinessHubStreamProvider getProviderOverride(
    covariant BusinessHubStreamProvider provider,
  ) {
    return call(
      provider.businessHubId,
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
  String? get name => r'businessHubStreamProvider';
}

/// See also [businessHubStream].
class BusinessHubStreamProvider
    extends AutoDisposeStreamProvider<Map<String, dynamic>?> {
  /// See also [businessHubStream].
  BusinessHubStreamProvider(
    String businessHubId,
  ) : this._internal(
          (ref) => businessHubStream(
            ref as BusinessHubStreamRef,
            businessHubId,
          ),
          from: businessHubStreamProvider,
          name: r'businessHubStreamProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$businessHubStreamHash,
          dependencies: BusinessHubStreamFamily._dependencies,
          allTransitiveDependencies:
              BusinessHubStreamFamily._allTransitiveDependencies,
          businessHubId: businessHubId,
        );

  BusinessHubStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.businessHubId,
  }) : super.internal();

  final String businessHubId;

  @override
  Override overrideWith(
    Stream<Map<String, dynamic>?> Function(BusinessHubStreamRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BusinessHubStreamProvider._internal(
        (ref) => create(ref as BusinessHubStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        businessHubId: businessHubId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<Map<String, dynamic>?> createElement() {
    return _BusinessHubStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BusinessHubStreamProvider &&
        other.businessHubId == businessHubId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, businessHubId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BusinessHubStreamRef
    on AutoDisposeStreamProviderRef<Map<String, dynamic>?> {
  /// The parameter `businessHubId` of this provider.
  String get businessHubId;
}

class _BusinessHubStreamProviderElement
    extends AutoDisposeStreamProviderElement<Map<String, dynamic>?>
    with BusinessHubStreamRef {
  _BusinessHubStreamProviderElement(super.provider);

  @override
  String get businessHubId =>
      (origin as BusinessHubStreamProvider).businessHubId;
}

String _$businessHubNotifierHash() =>
    r'f9c6aba56d7fd7035a1552302b625921047d35e0';

/// See also [BusinessHubNotifier].
@ProviderFor(BusinessHubNotifier)
final businessHubNotifierProvider = AutoDisposeAsyncNotifierProvider<
    BusinessHubNotifier, BusinessHubModel?>.internal(
  BusinessHubNotifier.new,
  name: r'businessHubNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$businessHubNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BusinessHubNotifier = AutoDisposeAsyncNotifier<BusinessHubModel?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
