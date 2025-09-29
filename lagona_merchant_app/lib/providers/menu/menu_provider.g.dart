// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$categoriesStreamHash() => r'9cba16b53911532cf3b48b21e44623646a5f6a42';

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

/// See also [categoriesStream].
@ProviderFor(categoriesStream)
const categoriesStreamProvider = CategoriesStreamFamily();

/// See also [categoriesStream].
class CategoriesStreamFamily
    extends Family<AsyncValue<List<MenuCategoryModel>>> {
  /// See also [categoriesStream].
  const CategoriesStreamFamily();

  /// See also [categoriesStream].
  CategoriesStreamProvider call(
    String merchantId,
  ) {
    return CategoriesStreamProvider(
      merchantId,
    );
  }

  @override
  CategoriesStreamProvider getProviderOverride(
    covariant CategoriesStreamProvider provider,
  ) {
    return call(
      provider.merchantId,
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
  String? get name => r'categoriesStreamProvider';
}

/// See also [categoriesStream].
class CategoriesStreamProvider
    extends AutoDisposeStreamProvider<List<MenuCategoryModel>> {
  /// See also [categoriesStream].
  CategoriesStreamProvider(
    String merchantId,
  ) : this._internal(
          (ref) => categoriesStream(
            ref as CategoriesStreamRef,
            merchantId,
          ),
          from: categoriesStreamProvider,
          name: r'categoriesStreamProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$categoriesStreamHash,
          dependencies: CategoriesStreamFamily._dependencies,
          allTransitiveDependencies:
              CategoriesStreamFamily._allTransitiveDependencies,
          merchantId: merchantId,
        );

  CategoriesStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.merchantId,
  }) : super.internal();

  final String merchantId;

  @override
  Override overrideWith(
    Stream<List<MenuCategoryModel>> Function(CategoriesStreamRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CategoriesStreamProvider._internal(
        (ref) => create(ref as CategoriesStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        merchantId: merchantId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<MenuCategoryModel>> createElement() {
    return _CategoriesStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoriesStreamProvider && other.merchantId == merchantId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, merchantId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CategoriesStreamRef
    on AutoDisposeStreamProviderRef<List<MenuCategoryModel>> {
  /// The parameter `merchantId` of this provider.
  String get merchantId;
}

class _CategoriesStreamProviderElement
    extends AutoDisposeStreamProviderElement<List<MenuCategoryModel>>
    with CategoriesStreamRef {
  _CategoriesStreamProviderElement(super.provider);

  @override
  String get merchantId => (origin as CategoriesStreamProvider).merchantId;
}

String _$menuItemsStreamHash() => r'ad5923e2eab4817406f3f788e95fdbf3598d5b81';

/// See also [menuItemsStream].
@ProviderFor(menuItemsStream)
const menuItemsStreamProvider = MenuItemsStreamFamily();

/// See also [menuItemsStream].
class MenuItemsStreamFamily extends Family<AsyncValue<List<MenuItemModel>>> {
  /// See also [menuItemsStream].
  const MenuItemsStreamFamily();

  /// See also [menuItemsStream].
  MenuItemsStreamProvider call(
    String merchantId, {
    String? categoryId,
  }) {
    return MenuItemsStreamProvider(
      merchantId,
      categoryId: categoryId,
    );
  }

  @override
  MenuItemsStreamProvider getProviderOverride(
    covariant MenuItemsStreamProvider provider,
  ) {
    return call(
      provider.merchantId,
      categoryId: provider.categoryId,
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
  String? get name => r'menuItemsStreamProvider';
}

/// See also [menuItemsStream].
class MenuItemsStreamProvider
    extends AutoDisposeStreamProvider<List<MenuItemModel>> {
  /// See also [menuItemsStream].
  MenuItemsStreamProvider(
    String merchantId, {
    String? categoryId,
  }) : this._internal(
          (ref) => menuItemsStream(
            ref as MenuItemsStreamRef,
            merchantId,
            categoryId: categoryId,
          ),
          from: menuItemsStreamProvider,
          name: r'menuItemsStreamProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$menuItemsStreamHash,
          dependencies: MenuItemsStreamFamily._dependencies,
          allTransitiveDependencies:
              MenuItemsStreamFamily._allTransitiveDependencies,
          merchantId: merchantId,
          categoryId: categoryId,
        );

  MenuItemsStreamProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.merchantId,
    required this.categoryId,
  }) : super.internal();

  final String merchantId;
  final String? categoryId;

  @override
  Override overrideWith(
    Stream<List<MenuItemModel>> Function(MenuItemsStreamRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MenuItemsStreamProvider._internal(
        (ref) => create(ref as MenuItemsStreamRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        merchantId: merchantId,
        categoryId: categoryId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<MenuItemModel>> createElement() {
    return _MenuItemsStreamProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MenuItemsStreamProvider &&
        other.merchantId == merchantId &&
        other.categoryId == categoryId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, merchantId.hashCode);
    hash = _SystemHash.combine(hash, categoryId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MenuItemsStreamRef on AutoDisposeStreamProviderRef<List<MenuItemModel>> {
  /// The parameter `merchantId` of this provider.
  String get merchantId;

  /// The parameter `categoryId` of this provider.
  String? get categoryId;
}

class _MenuItemsStreamProviderElement
    extends AutoDisposeStreamProviderElement<List<MenuItemModel>>
    with MenuItemsStreamRef {
  _MenuItemsStreamProviderElement(super.provider);

  @override
  String get merchantId => (origin as MenuItemsStreamProvider).merchantId;
  @override
  String? get categoryId => (origin as MenuItemsStreamProvider).categoryId;
}

String _$menuNotifierHash() => r'293b2a04858a19b3d59fc1c47aeeef046e7b8720';

/// See also [MenuNotifier].
@ProviderFor(MenuNotifier)
final menuNotifierProvider =
    AutoDisposeNotifierProvider<MenuNotifier, MenuState>.internal(
  MenuNotifier.new,
  name: r'menuNotifierProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$menuNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MenuNotifier = AutoDisposeNotifier<MenuState>;
String _$categoryFormNotifierHash() =>
    r'5ed21b2df7d586fc55159ec77ead24b348e74597';

/// See also [CategoryFormNotifier].
@ProviderFor(CategoryFormNotifier)
final categoryFormNotifierProvider = AutoDisposeNotifierProvider<
    CategoryFormNotifier, CategoryFormState>.internal(
  CategoryFormNotifier.new,
  name: r'categoryFormNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$categoryFormNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CategoryFormNotifier = AutoDisposeNotifier<CategoryFormState>;
String _$menuItemFormNotifierHash() =>
    r'375215a1df70f1eedadbc1c9e8183e9e4b8ac2a7';

/// See also [MenuItemFormNotifier].
@ProviderFor(MenuItemFormNotifier)
final menuItemFormNotifierProvider = AutoDisposeNotifierProvider<
    MenuItemFormNotifier, MenuItemFormState>.internal(
  MenuItemFormNotifier.new,
  name: r'menuItemFormNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$menuItemFormNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$MenuItemFormNotifier = AutoDisposeNotifier<MenuItemFormState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
