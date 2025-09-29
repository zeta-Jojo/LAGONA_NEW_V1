// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'territory_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$territoryServiceHash() => r'e3d0bba33fc4fb38ff095e607404df179f9a6259';

/// Provider for the territory service
///
/// Copied from [territoryService].
@ProviderFor(territoryService)
final territoryServiceProvider = AutoDisposeProvider<TerritoryService>.internal(
  territoryService,
  name: r'territoryServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$territoryServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TerritoryServiceRef = AutoDisposeProviderRef<TerritoryService>;
String _$searchPlacesHash() => r'0e6748c73cd95f22ec6cfebe2b3edbc4b90c6dfb';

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

/// Provider for place autocomplete search
///
/// Copied from [searchPlaces].
@ProviderFor(searchPlaces)
const searchPlacesProvider = SearchPlacesFamily();

/// Provider for place autocomplete search
///
/// Copied from [searchPlaces].
class SearchPlacesFamily extends Family<AsyncValue<List<PlaceAutocomplete>>> {
  /// Provider for place autocomplete search
  ///
  /// Copied from [searchPlaces].
  const SearchPlacesFamily();

  /// Provider for place autocomplete search
  ///
  /// Copied from [searchPlaces].
  SearchPlacesProvider call(
    String query,
  ) {
    return SearchPlacesProvider(
      query,
    );
  }

  @override
  SearchPlacesProvider getProviderOverride(
    covariant SearchPlacesProvider provider,
  ) {
    return call(
      provider.query,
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
  String? get name => r'searchPlacesProvider';
}

/// Provider for place autocomplete search
///
/// Copied from [searchPlaces].
class SearchPlacesProvider
    extends AutoDisposeFutureProvider<List<PlaceAutocomplete>> {
  /// Provider for place autocomplete search
  ///
  /// Copied from [searchPlaces].
  SearchPlacesProvider(
    String query,
  ) : this._internal(
          (ref) => searchPlaces(
            ref as SearchPlacesRef,
            query,
          ),
          from: searchPlacesProvider,
          name: r'searchPlacesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$searchPlacesHash,
          dependencies: SearchPlacesFamily._dependencies,
          allTransitiveDependencies:
              SearchPlacesFamily._allTransitiveDependencies,
          query: query,
        );

  SearchPlacesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<PlaceAutocomplete>> Function(SearchPlacesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SearchPlacesProvider._internal(
        (ref) => create(ref as SearchPlacesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PlaceAutocomplete>> createElement() {
    return _SearchPlacesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchPlacesProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SearchPlacesRef on AutoDisposeFutureProviderRef<List<PlaceAutocomplete>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _SearchPlacesProviderElement
    extends AutoDisposeFutureProviderElement<List<PlaceAutocomplete>>
    with SearchPlacesRef {
  _SearchPlacesProviderElement(super.provider);

  @override
  String get query => (origin as SearchPlacesProvider).query;
}

String _$searchAllPlacesHash() => r'cf9ddc61f9dfb757dbcce5a71cece76a82b2130a';

/// Provider for comprehensive place search (all types)
///
/// Copied from [searchAllPlaces].
@ProviderFor(searchAllPlaces)
const searchAllPlacesProvider = SearchAllPlacesFamily();

/// Provider for comprehensive place search (all types)
///
/// Copied from [searchAllPlaces].
class SearchAllPlacesFamily
    extends Family<AsyncValue<List<PlaceAutocomplete>>> {
  /// Provider for comprehensive place search (all types)
  ///
  /// Copied from [searchAllPlaces].
  const SearchAllPlacesFamily();

  /// Provider for comprehensive place search (all types)
  ///
  /// Copied from [searchAllPlaces].
  SearchAllPlacesProvider call(
    String query,
  ) {
    return SearchAllPlacesProvider(
      query,
    );
  }

  @override
  SearchAllPlacesProvider getProviderOverride(
    covariant SearchAllPlacesProvider provider,
  ) {
    return call(
      provider.query,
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
  String? get name => r'searchAllPlacesProvider';
}

/// Provider for comprehensive place search (all types)
///
/// Copied from [searchAllPlaces].
class SearchAllPlacesProvider
    extends AutoDisposeFutureProvider<List<PlaceAutocomplete>> {
  /// Provider for comprehensive place search (all types)
  ///
  /// Copied from [searchAllPlaces].
  SearchAllPlacesProvider(
    String query,
  ) : this._internal(
          (ref) => searchAllPlaces(
            ref as SearchAllPlacesRef,
            query,
          ),
          from: searchAllPlacesProvider,
          name: r'searchAllPlacesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$searchAllPlacesHash,
          dependencies: SearchAllPlacesFamily._dependencies,
          allTransitiveDependencies:
              SearchAllPlacesFamily._allTransitiveDependencies,
          query: query,
        );

  SearchAllPlacesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<PlaceAutocomplete>> Function(SearchAllPlacesRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SearchAllPlacesProvider._internal(
        (ref) => create(ref as SearchAllPlacesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PlaceAutocomplete>> createElement() {
    return _SearchAllPlacesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchAllPlacesProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SearchAllPlacesRef
    on AutoDisposeFutureProviderRef<List<PlaceAutocomplete>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _SearchAllPlacesProviderElement
    extends AutoDisposeFutureProviderElement<List<PlaceAutocomplete>>
    with SearchAllPlacesRef {
  _SearchAllPlacesProviderElement(super.provider);

  @override
  String get query => (origin as SearchAllPlacesProvider).query;
}

String _$searchRegionsHash() => r'ba23b7508d4c75687b11bcb5c8110038138a3b44';

/// Provider for region search
///
/// Copied from [searchRegions].
@ProviderFor(searchRegions)
const searchRegionsProvider = SearchRegionsFamily();

/// Provider for region search
///
/// Copied from [searchRegions].
class SearchRegionsFamily extends Family<AsyncValue<List<PlaceAutocomplete>>> {
  /// Provider for region search
  ///
  /// Copied from [searchRegions].
  const SearchRegionsFamily();

  /// Provider for region search
  ///
  /// Copied from [searchRegions].
  SearchRegionsProvider call(
    String query,
  ) {
    return SearchRegionsProvider(
      query,
    );
  }

  @override
  SearchRegionsProvider getProviderOverride(
    covariant SearchRegionsProvider provider,
  ) {
    return call(
      provider.query,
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
  String? get name => r'searchRegionsProvider';
}

/// Provider for region search
///
/// Copied from [searchRegions].
class SearchRegionsProvider
    extends AutoDisposeFutureProvider<List<PlaceAutocomplete>> {
  /// Provider for region search
  ///
  /// Copied from [searchRegions].
  SearchRegionsProvider(
    String query,
  ) : this._internal(
          (ref) => searchRegions(
            ref as SearchRegionsRef,
            query,
          ),
          from: searchRegionsProvider,
          name: r'searchRegionsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$searchRegionsHash,
          dependencies: SearchRegionsFamily._dependencies,
          allTransitiveDependencies:
              SearchRegionsFamily._allTransitiveDependencies,
          query: query,
        );

  SearchRegionsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<PlaceAutocomplete>> Function(SearchRegionsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SearchRegionsProvider._internal(
        (ref) => create(ref as SearchRegionsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PlaceAutocomplete>> createElement() {
    return _SearchRegionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchRegionsProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SearchRegionsRef
    on AutoDisposeFutureProviderRef<List<PlaceAutocomplete>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _SearchRegionsProviderElement
    extends AutoDisposeFutureProviderElement<List<PlaceAutocomplete>>
    with SearchRegionsRef {
  _SearchRegionsProviderElement(super.provider);

  @override
  String get query => (origin as SearchRegionsProvider).query;
}

String _$searchProvincesHash() => r'3fa2999e57561b49f3750f16f5b98bb4410762e5';

/// Provider for province search
///
/// Copied from [searchProvinces].
@ProviderFor(searchProvinces)
const searchProvincesProvider = SearchProvincesFamily();

/// Provider for province search
///
/// Copied from [searchProvinces].
class SearchProvincesFamily
    extends Family<AsyncValue<List<PlaceAutocomplete>>> {
  /// Provider for province search
  ///
  /// Copied from [searchProvinces].
  const SearchProvincesFamily();

  /// Provider for province search
  ///
  /// Copied from [searchProvinces].
  SearchProvincesProvider call(
    String query,
  ) {
    return SearchProvincesProvider(
      query,
    );
  }

  @override
  SearchProvincesProvider getProviderOverride(
    covariant SearchProvincesProvider provider,
  ) {
    return call(
      provider.query,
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
  String? get name => r'searchProvincesProvider';
}

/// Provider for province search
///
/// Copied from [searchProvinces].
class SearchProvincesProvider
    extends AutoDisposeFutureProvider<List<PlaceAutocomplete>> {
  /// Provider for province search
  ///
  /// Copied from [searchProvinces].
  SearchProvincesProvider(
    String query,
  ) : this._internal(
          (ref) => searchProvinces(
            ref as SearchProvincesRef,
            query,
          ),
          from: searchProvincesProvider,
          name: r'searchProvincesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$searchProvincesHash,
          dependencies: SearchProvincesFamily._dependencies,
          allTransitiveDependencies:
              SearchProvincesFamily._allTransitiveDependencies,
          query: query,
        );

  SearchProvincesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<PlaceAutocomplete>> Function(SearchProvincesRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SearchProvincesProvider._internal(
        (ref) => create(ref as SearchProvincesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PlaceAutocomplete>> createElement() {
    return _SearchProvincesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchProvincesProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SearchProvincesRef
    on AutoDisposeFutureProviderRef<List<PlaceAutocomplete>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _SearchProvincesProviderElement
    extends AutoDisposeFutureProviderElement<List<PlaceAutocomplete>>
    with SearchProvincesRef {
  _SearchProvincesProviderElement(super.provider);

  @override
  String get query => (origin as SearchProvincesProvider).query;
}

String _$searchCitiesHash() => r'feb38d3c96a6cbea0cb574a41d656287713264e9';

/// Provider for city search
///
/// Copied from [searchCities].
@ProviderFor(searchCities)
const searchCitiesProvider = SearchCitiesFamily();

/// Provider for city search
///
/// Copied from [searchCities].
class SearchCitiesFamily extends Family<AsyncValue<List<PlaceAutocomplete>>> {
  /// Provider for city search
  ///
  /// Copied from [searchCities].
  const SearchCitiesFamily();

  /// Provider for city search
  ///
  /// Copied from [searchCities].
  SearchCitiesProvider call(
    String query,
  ) {
    return SearchCitiesProvider(
      query,
    );
  }

  @override
  SearchCitiesProvider getProviderOverride(
    covariant SearchCitiesProvider provider,
  ) {
    return call(
      provider.query,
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
  String? get name => r'searchCitiesProvider';
}

/// Provider for city search
///
/// Copied from [searchCities].
class SearchCitiesProvider
    extends AutoDisposeFutureProvider<List<PlaceAutocomplete>> {
  /// Provider for city search
  ///
  /// Copied from [searchCities].
  SearchCitiesProvider(
    String query,
  ) : this._internal(
          (ref) => searchCities(
            ref as SearchCitiesRef,
            query,
          ),
          from: searchCitiesProvider,
          name: r'searchCitiesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$searchCitiesHash,
          dependencies: SearchCitiesFamily._dependencies,
          allTransitiveDependencies:
              SearchCitiesFamily._allTransitiveDependencies,
          query: query,
        );

  SearchCitiesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<PlaceAutocomplete>> Function(SearchCitiesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SearchCitiesProvider._internal(
        (ref) => create(ref as SearchCitiesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PlaceAutocomplete>> createElement() {
    return _SearchCitiesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchCitiesProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SearchCitiesRef on AutoDisposeFutureProviderRef<List<PlaceAutocomplete>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _SearchCitiesProviderElement
    extends AutoDisposeFutureProviderElement<List<PlaceAutocomplete>>
    with SearchCitiesRef {
  _SearchCitiesProviderElement(super.provider);

  @override
  String get query => (origin as SearchCitiesProvider).query;
}

String _$searchBarangaysHash() => r'9713a2d510940827f96419bf4558df1fe8e2bc2c';

/// Provider for barangay search
///
/// Copied from [searchBarangays].
@ProviderFor(searchBarangays)
const searchBarangaysProvider = SearchBarangaysFamily();

/// Provider for barangay search
///
/// Copied from [searchBarangays].
class SearchBarangaysFamily
    extends Family<AsyncValue<List<PlaceAutocomplete>>> {
  /// Provider for barangay search
  ///
  /// Copied from [searchBarangays].
  const SearchBarangaysFamily();

  /// Provider for barangay search
  ///
  /// Copied from [searchBarangays].
  SearchBarangaysProvider call(
    String query,
  ) {
    return SearchBarangaysProvider(
      query,
    );
  }

  @override
  SearchBarangaysProvider getProviderOverride(
    covariant SearchBarangaysProvider provider,
  ) {
    return call(
      provider.query,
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
  String? get name => r'searchBarangaysProvider';
}

/// Provider for barangay search
///
/// Copied from [searchBarangays].
class SearchBarangaysProvider
    extends AutoDisposeFutureProvider<List<PlaceAutocomplete>> {
  /// Provider for barangay search
  ///
  /// Copied from [searchBarangays].
  SearchBarangaysProvider(
    String query,
  ) : this._internal(
          (ref) => searchBarangays(
            ref as SearchBarangaysRef,
            query,
          ),
          from: searchBarangaysProvider,
          name: r'searchBarangaysProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$searchBarangaysHash,
          dependencies: SearchBarangaysFamily._dependencies,
          allTransitiveDependencies:
              SearchBarangaysFamily._allTransitiveDependencies,
          query: query,
        );

  SearchBarangaysProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<PlaceAutocomplete>> Function(SearchBarangaysRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SearchBarangaysProvider._internal(
        (ref) => create(ref as SearchBarangaysRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PlaceAutocomplete>> createElement() {
    return _SearchBarangaysProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchBarangaysProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SearchBarangaysRef
    on AutoDisposeFutureProviderRef<List<PlaceAutocomplete>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _SearchBarangaysProviderElement
    extends AutoDisposeFutureProviderElement<List<PlaceAutocomplete>>
    with SearchBarangaysRef {
  _SearchBarangaysProviderElement(super.provider);

  @override
  String get query => (origin as SearchBarangaysProvider).query;
}

String _$searchZonesAndDistrictsHash() =>
    r'afb4f0f29fc8aecceb90a7b0a60e8990dc2a6648';

/// Provider for zone and district search
///
/// Copied from [searchZonesAndDistricts].
@ProviderFor(searchZonesAndDistricts)
const searchZonesAndDistrictsProvider = SearchZonesAndDistrictsFamily();

/// Provider for zone and district search
///
/// Copied from [searchZonesAndDistricts].
class SearchZonesAndDistrictsFamily
    extends Family<AsyncValue<List<PlaceAutocomplete>>> {
  /// Provider for zone and district search
  ///
  /// Copied from [searchZonesAndDistricts].
  const SearchZonesAndDistrictsFamily();

  /// Provider for zone and district search
  ///
  /// Copied from [searchZonesAndDistricts].
  SearchZonesAndDistrictsProvider call(
    String query,
  ) {
    return SearchZonesAndDistrictsProvider(
      query,
    );
  }

  @override
  SearchZonesAndDistrictsProvider getProviderOverride(
    covariant SearchZonesAndDistrictsProvider provider,
  ) {
    return call(
      provider.query,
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
  String? get name => r'searchZonesAndDistrictsProvider';
}

/// Provider for zone and district search
///
/// Copied from [searchZonesAndDistricts].
class SearchZonesAndDistrictsProvider
    extends AutoDisposeFutureProvider<List<PlaceAutocomplete>> {
  /// Provider for zone and district search
  ///
  /// Copied from [searchZonesAndDistricts].
  SearchZonesAndDistrictsProvider(
    String query,
  ) : this._internal(
          (ref) => searchZonesAndDistricts(
            ref as SearchZonesAndDistrictsRef,
            query,
          ),
          from: searchZonesAndDistrictsProvider,
          name: r'searchZonesAndDistrictsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$searchZonesAndDistrictsHash,
          dependencies: SearchZonesAndDistrictsFamily._dependencies,
          allTransitiveDependencies:
              SearchZonesAndDistrictsFamily._allTransitiveDependencies,
          query: query,
        );

  SearchZonesAndDistrictsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.query,
  }) : super.internal();

  final String query;

  @override
  Override overrideWith(
    FutureOr<List<PlaceAutocomplete>> Function(
            SearchZonesAndDistrictsRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: SearchZonesAndDistrictsProvider._internal(
        (ref) => create(ref as SearchZonesAndDistrictsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        query: query,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PlaceAutocomplete>> createElement() {
    return _SearchZonesAndDistrictsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SearchZonesAndDistrictsProvider && other.query == query;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, query.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SearchZonesAndDistrictsRef
    on AutoDisposeFutureProviderRef<List<PlaceAutocomplete>> {
  /// The parameter `query` of this provider.
  String get query;
}

class _SearchZonesAndDistrictsProviderElement
    extends AutoDisposeFutureProviderElement<List<PlaceAutocomplete>>
    with SearchZonesAndDistrictsRef {
  _SearchZonesAndDistrictsProviderElement(super.provider);

  @override
  String get query => (origin as SearchZonesAndDistrictsProvider).query;
}

String _$placeDetailsHash() => r'6c48fb0b96e0bf655b3f5235adaba0472d23dc96';

/// Provider for place details
///
/// Copied from [placeDetails].
@ProviderFor(placeDetails)
const placeDetailsProvider = PlaceDetailsFamily();

/// Provider for place details
///
/// Copied from [placeDetails].
class PlaceDetailsFamily extends Family<AsyncValue<PlaceDetails?>> {
  /// Provider for place details
  ///
  /// Copied from [placeDetails].
  const PlaceDetailsFamily();

  /// Provider for place details
  ///
  /// Copied from [placeDetails].
  PlaceDetailsProvider call(
    String placeId,
  ) {
    return PlaceDetailsProvider(
      placeId,
    );
  }

  @override
  PlaceDetailsProvider getProviderOverride(
    covariant PlaceDetailsProvider provider,
  ) {
    return call(
      provider.placeId,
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
  String? get name => r'placeDetailsProvider';
}

/// Provider for place details
///
/// Copied from [placeDetails].
class PlaceDetailsProvider extends AutoDisposeFutureProvider<PlaceDetails?> {
  /// Provider for place details
  ///
  /// Copied from [placeDetails].
  PlaceDetailsProvider(
    String placeId,
  ) : this._internal(
          (ref) => placeDetails(
            ref as PlaceDetailsRef,
            placeId,
          ),
          from: placeDetailsProvider,
          name: r'placeDetailsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$placeDetailsHash,
          dependencies: PlaceDetailsFamily._dependencies,
          allTransitiveDependencies:
              PlaceDetailsFamily._allTransitiveDependencies,
          placeId: placeId,
        );

  PlaceDetailsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.placeId,
  }) : super.internal();

  final String placeId;

  @override
  Override overrideWith(
    FutureOr<PlaceDetails?> Function(PlaceDetailsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: PlaceDetailsProvider._internal(
        (ref) => create(ref as PlaceDetailsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        placeId: placeId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<PlaceDetails?> createElement() {
    return _PlaceDetailsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PlaceDetailsProvider && other.placeId == placeId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, placeId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin PlaceDetailsRef on AutoDisposeFutureProviderRef<PlaceDetails?> {
  /// The parameter `placeId` of this provider.
  String get placeId;
}

class _PlaceDetailsProviderElement
    extends AutoDisposeFutureProviderElement<PlaceDetails?>
    with PlaceDetailsRef {
  _PlaceDetailsProviderElement(super.provider);

  @override
  String get placeId => (origin as PlaceDetailsProvider).placeId;
}

String _$territorySelectionHash() =>
    r'6513b09f05b4a5c13384bd45cbbec7ffd059895e';

/// State provider for territory selection
///
/// Copied from [TerritorySelection].
@ProviderFor(TerritorySelection)
final territorySelectionProvider = AutoDisposeNotifierProvider<
    TerritorySelection, TerritorySelectionState>.internal(
  TerritorySelection.new,
  name: r'territorySelectionProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$territorySelectionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$TerritorySelection = AutoDisposeNotifier<TerritorySelectionState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
