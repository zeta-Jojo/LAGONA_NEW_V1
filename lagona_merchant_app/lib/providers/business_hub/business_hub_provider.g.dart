// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_hub_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$businessHubValidationServiceHash() =>
    r'656938147916f2f718eb22a54f6dcc661632d551';

/// Provider for Business Hub validation service
///
/// Copied from [businessHubValidationService].
@ProviderFor(businessHubValidationService)
final businessHubValidationServiceProvider =
    AutoDisposeProvider<BusinessHubValidationService>.internal(
  businessHubValidationService,
  name: r'businessHubValidationServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$businessHubValidationServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BusinessHubValidationServiceRef
    = AutoDisposeProviderRef<BusinessHubValidationService>;
String _$getActiveBusinessHubHash() =>
    r'a7afe2adb95e96778b4dc9346492aa52ee8e0507';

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

/// Provider for getting active Business Hub by municipality and province
///
/// Copied from [getActiveBusinessHub].
@ProviderFor(getActiveBusinessHub)
const getActiveBusinessHubProvider = GetActiveBusinessHubFamily();

/// Provider for getting active Business Hub by municipality and province
///
/// Copied from [getActiveBusinessHub].
class GetActiveBusinessHubFamily extends Family<AsyncValue<BusinessHubModel?>> {
  /// Provider for getting active Business Hub by municipality and province
  ///
  /// Copied from [getActiveBusinessHub].
  const GetActiveBusinessHubFamily();

  /// Provider for getting active Business Hub by municipality and province
  ///
  /// Copied from [getActiveBusinessHub].
  GetActiveBusinessHubProvider call(
    String municipality,
    String province,
  ) {
    return GetActiveBusinessHubProvider(
      municipality,
      province,
    );
  }

  @override
  GetActiveBusinessHubProvider getProviderOverride(
    covariant GetActiveBusinessHubProvider provider,
  ) {
    return call(
      provider.municipality,
      provider.province,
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
  String? get name => r'getActiveBusinessHubProvider';
}

/// Provider for getting active Business Hub by municipality and province
///
/// Copied from [getActiveBusinessHub].
class GetActiveBusinessHubProvider
    extends AutoDisposeFutureProvider<BusinessHubModel?> {
  /// Provider for getting active Business Hub by municipality and province
  ///
  /// Copied from [getActiveBusinessHub].
  GetActiveBusinessHubProvider(
    String municipality,
    String province,
  ) : this._internal(
          (ref) => getActiveBusinessHub(
            ref as GetActiveBusinessHubRef,
            municipality,
            province,
          ),
          from: getActiveBusinessHubProvider,
          name: r'getActiveBusinessHubProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$getActiveBusinessHubHash,
          dependencies: GetActiveBusinessHubFamily._dependencies,
          allTransitiveDependencies:
              GetActiveBusinessHubFamily._allTransitiveDependencies,
          municipality: municipality,
          province: province,
        );

  GetActiveBusinessHubProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.municipality,
    required this.province,
  }) : super.internal();

  final String municipality;
  final String province;

  @override
  Override overrideWith(
    FutureOr<BusinessHubModel?> Function(GetActiveBusinessHubRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: GetActiveBusinessHubProvider._internal(
        (ref) => create(ref as GetActiveBusinessHubRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        municipality: municipality,
        province: province,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<BusinessHubModel?> createElement() {
    return _GetActiveBusinessHubProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GetActiveBusinessHubProvider &&
        other.municipality == municipality &&
        other.province == province;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, municipality.hashCode);
    hash = _SystemHash.combine(hash, province.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GetActiveBusinessHubRef
    on AutoDisposeFutureProviderRef<BusinessHubModel?> {
  /// The parameter `municipality` of this provider.
  String get municipality;

  /// The parameter `province` of this provider.
  String get province;
}

class _GetActiveBusinessHubProviderElement
    extends AutoDisposeFutureProviderElement<BusinessHubModel?>
    with GetActiveBusinessHubRef {
  _GetActiveBusinessHubProviderElement(super.provider);

  @override
  String get municipality =>
      (origin as GetActiveBusinessHubProvider).municipality;
  @override
  String get province => (origin as GetActiveBusinessHubProvider).province;
}

String _$businessHubStatusStreamHash() =>
    r'446d5c266584b5e6366d29a974bb053d7458ebcf';

/// Provider for Business Hub status monitoring (simplified)
///
/// Copied from [businessHubStatusStream].
@ProviderFor(businessHubStatusStream)
const businessHubStatusStreamProvider = BusinessHubStatusStreamFamily();

/// Provider for Business Hub status monitoring (simplified)
///
/// Copied from [businessHubStatusStream].
class BusinessHubStatusStreamFamily
    extends Family<AsyncValue<BusinessHubModel?>> {
  /// Provider for Business Hub status monitoring (simplified)
  ///
  /// Copied from [businessHubStatusStream].
  const BusinessHubStatusStreamFamily();

  /// Provider for Business Hub status monitoring (simplified)
  ///
  /// Copied from [businessHubStatusStream].
  BusinessHubStatusStreamProvider call(
    String municipality,
    String province,
  ) {
    return BusinessHubStatusStreamProvider(
      municipality,
      province,
    );
  }

  @override
  BusinessHubStatusStreamProvider getProviderOverride(
    covariant BusinessHubStatusStreamProvider provider,
  ) {
    return call(
      provider.municipality,
      provider.province,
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
  String? get name => r'businessHubStatusStreamProvider';
}

/// Provider for Business Hub status monitoring (simplified)
///
/// Copied from [businessHubStatusStream].
class BusinessHubStatusStreamProvider
    extends AutoDisposeStreamProvider<BusinessHubModel?> {
  /// Provider for Business Hub status monitoring (simplified)
  ///
  /// Copied from [businessHubStatusStream].
  BusinessHubStatusStreamProvider(
    String municipality,
    String province,
  ) : this._internal(
          (ref) => businessHubStatusStream(
            ref as BusinessHubStatusStreamRef,
            municipality,
            province,
          ),
          from: businessHubStatusStreamProvider,
          name: r'businessHubStatusStreamProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$businessHubStatusStreamHash,
          dependencies: BusinessHubStatusStreamFamily._dependencies,
          allTransitiveDependencies:
              BusinessHubStatusStreamFamily._allTransitiveDependencies,
          municipality: municipality,
          province: province,
        );

  BusinessHubStatusStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.municipality,
    required this.province,
  }) : super.internal();

  final String municipality;
  final String province;

  @override
  Override overrideWith(
    Stream<BusinessHubModel?> Function(BusinessHubStatusStreamRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: BusinessHubStatusStreamProvider._internal(
        (ref) => create(ref as BusinessHubStatusStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        municipality: municipality,
        province: province,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<BusinessHubModel?> createElement() {
    return _BusinessHubStatusStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is BusinessHubStatusStreamProvider &&
        other.municipality == municipality &&
        other.province == province;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, municipality.hashCode);
    hash = _SystemHash.combine(hash, province.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin BusinessHubStatusStreamRef
    on AutoDisposeStreamProviderRef<BusinessHubModel?> {
  /// The parameter `municipality` of this provider.
  String get municipality;

  /// The parameter `province` of this provider.
  String get province;
}

class _BusinessHubStatusStreamProviderElement
    extends AutoDisposeStreamProviderElement<BusinessHubModel?>
    with BusinessHubStatusStreamRef {
  _BusinessHubStatusStreamProviderElement(super.provider);

  @override
  String get municipality =>
      (origin as BusinessHubStatusStreamProvider).municipality;
  @override
  String get province => (origin as BusinessHubStatusStreamProvider).province;
}

String _$getMerchantDensityHash() =>
    r'ba68eb69d10af15fb75758734b30b4d45df52f03';

/// Provider for merchant density information
///
/// Copied from [getMerchantDensity].
@ProviderFor(getMerchantDensity)
const getMerchantDensityProvider = GetMerchantDensityFamily();

/// Provider for merchant density information
///
/// Copied from [getMerchantDensity].
class GetMerchantDensityFamily
    extends Family<AsyncValue<Map<String, dynamic>?>> {
  /// Provider for merchant density information
  ///
  /// Copied from [getMerchantDensity].
  const GetMerchantDensityFamily();

  /// Provider for merchant density information
  ///
  /// Copied from [getMerchantDensity].
  GetMerchantDensityProvider call(
    String businessHubId,
  ) {
    return GetMerchantDensityProvider(
      businessHubId,
    );
  }

  @override
  GetMerchantDensityProvider getProviderOverride(
    covariant GetMerchantDensityProvider provider,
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
  String? get name => r'getMerchantDensityProvider';
}

/// Provider for merchant density information
///
/// Copied from [getMerchantDensity].
class GetMerchantDensityProvider
    extends AutoDisposeFutureProvider<Map<String, dynamic>?> {
  /// Provider for merchant density information
  ///
  /// Copied from [getMerchantDensity].
  GetMerchantDensityProvider(
    String businessHubId,
  ) : this._internal(
          (ref) => getMerchantDensity(
            ref as GetMerchantDensityRef,
            businessHubId,
          ),
          from: getMerchantDensityProvider,
          name: r'getMerchantDensityProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$getMerchantDensityHash,
          dependencies: GetMerchantDensityFamily._dependencies,
          allTransitiveDependencies:
              GetMerchantDensityFamily._allTransitiveDependencies,
          businessHubId: businessHubId,
        );

  GetMerchantDensityProvider._internal(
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
    FutureOr<Map<String, dynamic>?> Function(GetMerchantDensityRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: GetMerchantDensityProvider._internal(
        (ref) => create(ref as GetMerchantDensityRef),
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
  AutoDisposeFutureProviderElement<Map<String, dynamic>?> createElement() {
    return _GetMerchantDensityProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GetMerchantDensityProvider &&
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
mixin GetMerchantDensityRef
    on AutoDisposeFutureProviderRef<Map<String, dynamic>?> {
  /// The parameter `businessHubId` of this provider.
  String get businessHubId;
}

class _GetMerchantDensityProviderElement
    extends AutoDisposeFutureProviderElement<Map<String, dynamic>?>
    with GetMerchantDensityRef {
  _GetMerchantDensityProviderElement(super.provider);

  @override
  String get businessHubId =>
      (origin as GetMerchantDensityProvider).businessHubId;
}

String _$validateMerchantTerritoryHash() =>
    r'b8d2add0da93c906a7ff776ec7e5df63b7a020d1';

/// Provider for validating merchant territory
///
/// Copied from [validateMerchantTerritory].
@ProviderFor(validateMerchantTerritory)
const validateMerchantTerritoryProvider = ValidateMerchantTerritoryFamily();

/// Provider for validating merchant territory
///
/// Copied from [validateMerchantTerritory].
class ValidateMerchantTerritoryFamily extends Family<AsyncValue<bool>> {
  /// Provider for validating merchant territory
  ///
  /// Copied from [validateMerchantTerritory].
  const ValidateMerchantTerritoryFamily();

  /// Provider for validating merchant territory
  ///
  /// Copied from [validateMerchantTerritory].
  ValidateMerchantTerritoryProvider call({
    required Map<String, double> merchantCoordinates,
    required int deliveryRadius,
    required String businessHubId,
  }) {
    return ValidateMerchantTerritoryProvider(
      merchantCoordinates: merchantCoordinates,
      deliveryRadius: deliveryRadius,
      businessHubId: businessHubId,
    );
  }

  @override
  ValidateMerchantTerritoryProvider getProviderOverride(
    covariant ValidateMerchantTerritoryProvider provider,
  ) {
    return call(
      merchantCoordinates: provider.merchantCoordinates,
      deliveryRadius: provider.deliveryRadius,
      businessHubId: provider.businessHubId,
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
  String? get name => r'validateMerchantTerritoryProvider';
}

/// Provider for validating merchant territory
///
/// Copied from [validateMerchantTerritory].
class ValidateMerchantTerritoryProvider
    extends AutoDisposeFutureProvider<bool> {
  /// Provider for validating merchant territory
  ///
  /// Copied from [validateMerchantTerritory].
  ValidateMerchantTerritoryProvider({
    required Map<String, double> merchantCoordinates,
    required int deliveryRadius,
    required String businessHubId,
  }) : this._internal(
          (ref) => validateMerchantTerritory(
            ref as ValidateMerchantTerritoryRef,
            merchantCoordinates: merchantCoordinates,
            deliveryRadius: deliveryRadius,
            businessHubId: businessHubId,
          ),
          from: validateMerchantTerritoryProvider,
          name: r'validateMerchantTerritoryProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$validateMerchantTerritoryHash,
          dependencies: ValidateMerchantTerritoryFamily._dependencies,
          allTransitiveDependencies:
              ValidateMerchantTerritoryFamily._allTransitiveDependencies,
          merchantCoordinates: merchantCoordinates,
          deliveryRadius: deliveryRadius,
          businessHubId: businessHubId,
        );

  ValidateMerchantTerritoryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.merchantCoordinates,
    required this.deliveryRadius,
    required this.businessHubId,
  }) : super.internal();

  final Map<String, double> merchantCoordinates;
  final int deliveryRadius;
  final String businessHubId;

  @override
  Override overrideWith(
    FutureOr<bool> Function(ValidateMerchantTerritoryRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ValidateMerchantTerritoryProvider._internal(
        (ref) => create(ref as ValidateMerchantTerritoryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        merchantCoordinates: merchantCoordinates,
        deliveryRadius: deliveryRadius,
        businessHubId: businessHubId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _ValidateMerchantTerritoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ValidateMerchantTerritoryProvider &&
        other.merchantCoordinates == merchantCoordinates &&
        other.deliveryRadius == deliveryRadius &&
        other.businessHubId == businessHubId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, merchantCoordinates.hashCode);
    hash = _SystemHash.combine(hash, deliveryRadius.hashCode);
    hash = _SystemHash.combine(hash, businessHubId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ValidateMerchantTerritoryRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `merchantCoordinates` of this provider.
  Map<String, double> get merchantCoordinates;

  /// The parameter `deliveryRadius` of this provider.
  int get deliveryRadius;

  /// The parameter `businessHubId` of this provider.
  String get businessHubId;
}

class _ValidateMerchantTerritoryProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with ValidateMerchantTerritoryRef {
  _ValidateMerchantTerritoryProviderElement(super.provider);

  @override
  Map<String, double> get merchantCoordinates =>
      (origin as ValidateMerchantTerritoryProvider).merchantCoordinates;
  @override
  int get deliveryRadius =>
      (origin as ValidateMerchantTerritoryProvider).deliveryRadius;
  @override
  String get businessHubId =>
      (origin as ValidateMerchantTerritoryProvider).businessHubId;
}

String _$canBusinessHubAcceptMerchantHash() =>
    r'6c7659876cf219954c5fdd720812443c218b1f02';

/// Provider for checking if Business Hub can accept new merchants
///
/// Copied from [canBusinessHubAcceptMerchant].
@ProviderFor(canBusinessHubAcceptMerchant)
const canBusinessHubAcceptMerchantProvider =
    CanBusinessHubAcceptMerchantFamily();

/// Provider for checking if Business Hub can accept new merchants
///
/// Copied from [canBusinessHubAcceptMerchant].
class CanBusinessHubAcceptMerchantFamily extends Family<AsyncValue<bool>> {
  /// Provider for checking if Business Hub can accept new merchants
  ///
  /// Copied from [canBusinessHubAcceptMerchant].
  const CanBusinessHubAcceptMerchantFamily();

  /// Provider for checking if Business Hub can accept new merchants
  ///
  /// Copied from [canBusinessHubAcceptMerchant].
  CanBusinessHubAcceptMerchantProvider call({
    required String businessHubId,
    required Map<String, double> merchantCoordinates,
    required int deliveryRadius,
  }) {
    return CanBusinessHubAcceptMerchantProvider(
      businessHubId: businessHubId,
      merchantCoordinates: merchantCoordinates,
      deliveryRadius: deliveryRadius,
    );
  }

  @override
  CanBusinessHubAcceptMerchantProvider getProviderOverride(
    covariant CanBusinessHubAcceptMerchantProvider provider,
  ) {
    return call(
      businessHubId: provider.businessHubId,
      merchantCoordinates: provider.merchantCoordinates,
      deliveryRadius: provider.deliveryRadius,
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
  String? get name => r'canBusinessHubAcceptMerchantProvider';
}

/// Provider for checking if Business Hub can accept new merchants
///
/// Copied from [canBusinessHubAcceptMerchant].
class CanBusinessHubAcceptMerchantProvider
    extends AutoDisposeFutureProvider<bool> {
  /// Provider for checking if Business Hub can accept new merchants
  ///
  /// Copied from [canBusinessHubAcceptMerchant].
  CanBusinessHubAcceptMerchantProvider({
    required String businessHubId,
    required Map<String, double> merchantCoordinates,
    required int deliveryRadius,
  }) : this._internal(
          (ref) => canBusinessHubAcceptMerchant(
            ref as CanBusinessHubAcceptMerchantRef,
            businessHubId: businessHubId,
            merchantCoordinates: merchantCoordinates,
            deliveryRadius: deliveryRadius,
          ),
          from: canBusinessHubAcceptMerchantProvider,
          name: r'canBusinessHubAcceptMerchantProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$canBusinessHubAcceptMerchantHash,
          dependencies: CanBusinessHubAcceptMerchantFamily._dependencies,
          allTransitiveDependencies:
              CanBusinessHubAcceptMerchantFamily._allTransitiveDependencies,
          businessHubId: businessHubId,
          merchantCoordinates: merchantCoordinates,
          deliveryRadius: deliveryRadius,
        );

  CanBusinessHubAcceptMerchantProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.businessHubId,
    required this.merchantCoordinates,
    required this.deliveryRadius,
  }) : super.internal();

  final String businessHubId;
  final Map<String, double> merchantCoordinates;
  final int deliveryRadius;

  @override
  Override overrideWith(
    FutureOr<bool> Function(CanBusinessHubAcceptMerchantRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CanBusinessHubAcceptMerchantProvider._internal(
        (ref) => create(ref as CanBusinessHubAcceptMerchantRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        businessHubId: businessHubId,
        merchantCoordinates: merchantCoordinates,
        deliveryRadius: deliveryRadius,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<bool> createElement() {
    return _CanBusinessHubAcceptMerchantProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CanBusinessHubAcceptMerchantProvider &&
        other.businessHubId == businessHubId &&
        other.merchantCoordinates == merchantCoordinates &&
        other.deliveryRadius == deliveryRadius;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, businessHubId.hashCode);
    hash = _SystemHash.combine(hash, merchantCoordinates.hashCode);
    hash = _SystemHash.combine(hash, deliveryRadius.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CanBusinessHubAcceptMerchantRef on AutoDisposeFutureProviderRef<bool> {
  /// The parameter `businessHubId` of this provider.
  String get businessHubId;

  /// The parameter `merchantCoordinates` of this provider.
  Map<String, double> get merchantCoordinates;

  /// The parameter `deliveryRadius` of this provider.
  int get deliveryRadius;
}

class _CanBusinessHubAcceptMerchantProviderElement
    extends AutoDisposeFutureProviderElement<bool>
    with CanBusinessHubAcceptMerchantRef {
  _CanBusinessHubAcceptMerchantProviderElement(super.provider);

  @override
  String get businessHubId =>
      (origin as CanBusinessHubAcceptMerchantProvider).businessHubId;
  @override
  Map<String, double> get merchantCoordinates =>
      (origin as CanBusinessHubAcceptMerchantProvider).merchantCoordinates;
  @override
  int get deliveryRadius =>
      (origin as CanBusinessHubAcceptMerchantProvider).deliveryRadius;
}

String _$getNearbyBusinessHubsHash() =>
    r'531f2b604c9eee74cbd776e8c1fc40b12491a48a';

/// Provider for getting nearby active Business Hubs
///
/// Copied from [getNearbyBusinessHubs].
@ProviderFor(getNearbyBusinessHubs)
const getNearbyBusinessHubsProvider = GetNearbyBusinessHubsFamily();

/// Provider for getting nearby active Business Hubs
///
/// Copied from [getNearbyBusinessHubs].
class GetNearbyBusinessHubsFamily
    extends Family<AsyncValue<List<BusinessHubModel>>> {
  /// Provider for getting nearby active Business Hubs
  ///
  /// Copied from [getNearbyBusinessHubs].
  const GetNearbyBusinessHubsFamily();

  /// Provider for getting nearby active Business Hubs
  ///
  /// Copied from [getNearbyBusinessHubs].
  GetNearbyBusinessHubsProvider call({
    required double latitude,
    required double longitude,
    double radiusKm = 50.0,
  }) {
    return GetNearbyBusinessHubsProvider(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
    );
  }

  @override
  GetNearbyBusinessHubsProvider getProviderOverride(
    covariant GetNearbyBusinessHubsProvider provider,
  ) {
    return call(
      latitude: provider.latitude,
      longitude: provider.longitude,
      radiusKm: provider.radiusKm,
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
  String? get name => r'getNearbyBusinessHubsProvider';
}

/// Provider for getting nearby active Business Hubs
///
/// Copied from [getNearbyBusinessHubs].
class GetNearbyBusinessHubsProvider
    extends AutoDisposeFutureProvider<List<BusinessHubModel>> {
  /// Provider for getting nearby active Business Hubs
  ///
  /// Copied from [getNearbyBusinessHubs].
  GetNearbyBusinessHubsProvider({
    required double latitude,
    required double longitude,
    double radiusKm = 50.0,
  }) : this._internal(
          (ref) => getNearbyBusinessHubs(
            ref as GetNearbyBusinessHubsRef,
            latitude: latitude,
            longitude: longitude,
            radiusKm: radiusKm,
          ),
          from: getNearbyBusinessHubsProvider,
          name: r'getNearbyBusinessHubsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$getNearbyBusinessHubsHash,
          dependencies: GetNearbyBusinessHubsFamily._dependencies,
          allTransitiveDependencies:
              GetNearbyBusinessHubsFamily._allTransitiveDependencies,
          latitude: latitude,
          longitude: longitude,
          radiusKm: radiusKm,
        );

  GetNearbyBusinessHubsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  }) : super.internal();

  final double latitude;
  final double longitude;
  final double radiusKm;

  @override
  Override overrideWith(
    FutureOr<List<BusinessHubModel>> Function(GetNearbyBusinessHubsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: GetNearbyBusinessHubsProvider._internal(
        (ref) => create(ref as GetNearbyBusinessHubsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        latitude: latitude,
        longitude: longitude,
        radiusKm: radiusKm,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<BusinessHubModel>> createElement() {
    return _GetNearbyBusinessHubsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GetNearbyBusinessHubsProvider &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.radiusKm == radiusKm;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, latitude.hashCode);
    hash = _SystemHash.combine(hash, longitude.hashCode);
    hash = _SystemHash.combine(hash, radiusKm.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GetNearbyBusinessHubsRef
    on AutoDisposeFutureProviderRef<List<BusinessHubModel>> {
  /// The parameter `latitude` of this provider.
  double get latitude;

  /// The parameter `longitude` of this provider.
  double get longitude;

  /// The parameter `radiusKm` of this provider.
  double get radiusKm;
}

class _GetNearbyBusinessHubsProviderElement
    extends AutoDisposeFutureProviderElement<List<BusinessHubModel>>
    with GetNearbyBusinessHubsRef {
  _GetNearbyBusinessHubsProviderElement(super.provider);

  @override
  double get latitude => (origin as GetNearbyBusinessHubsProvider).latitude;
  @override
  double get longitude => (origin as GetNearbyBusinessHubsProvider).longitude;
  @override
  double get radiusKm => (origin as GetNearbyBusinessHubsProvider).radiusKm;
}

String _$businessHubSelectionHash() =>
    r'bcf981ed4894dad1f919e7b30f01956e9145424f';

/// Business Hub state management provider
///
/// Copied from [BusinessHubSelection].
@ProviderFor(BusinessHubSelection)
final businessHubSelectionProvider = AutoDisposeNotifierProvider<
    BusinessHubSelection, BusinessHubSelectionState>.internal(
  BusinessHubSelection.new,
  name: r'businessHubSelectionProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$businessHubSelectionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$BusinessHubSelection = AutoDisposeNotifier<BusinessHubSelectionState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
