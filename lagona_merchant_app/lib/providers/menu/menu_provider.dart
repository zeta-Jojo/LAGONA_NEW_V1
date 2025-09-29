import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/menu/menu_category_model.dart';
import '../../models/menu/menu_item_model.dart';
import '../../services/menu/menu_service.dart';

part 'menu_provider.g.dart';

// Menu State Classes
class MenuState {
  final List<MenuCategoryModel> categories;
  final List<MenuItemModel> items;
  final Map<String, dynamic>? statistics;
  final bool isLoading;
  final String? error;
  final String? selectedCategoryId;

  MenuState({
    this.categories = const [],
    this.items = const [],
    this.statistics,
    this.isLoading = false,
    this.error,
    this.selectedCategoryId,
  });

  MenuState copyWith({
    List<MenuCategoryModel>? categories,
    List<MenuItemModel>? items,
    Map<String, dynamic>? statistics,
    bool? isLoading,
    String? error,
    String? selectedCategoryId,
  }) {
    return MenuState(
      categories: categories ?? this.categories,
      items: items ?? this.items,
      statistics: statistics ?? this.statistics,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
    );
  }
}

class CategoryFormState {
  final bool isLoading;
  final String? error;

  CategoryFormState({
    this.isLoading = false,
    this.error,
  });

  CategoryFormState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return CategoryFormState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class MenuItemFormState {
  final bool isLoading;
  final String? error;

  MenuItemFormState({
    this.isLoading = false,
    this.error,
  });

  MenuItemFormState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return MenuItemFormState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Main Menu Provider
@riverpod
class MenuNotifier extends _$MenuNotifier {
  late MenuService _menuService;

  @override
  MenuState build() {
    _menuService = ref.read(menuServiceProvider);
    return MenuState();
  }

  Future<void> loadCategories(String merchantId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final categories = await _menuService.getCategories(merchantId);
      state = state.copyWith(
        categories: categories,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMenuItems(String merchantId, {String? categoryId}) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final items = await _menuService.getMenuItems(merchantId, categoryId: categoryId);
      state = state.copyWith(
        items: items,
        isLoading: false,
        selectedCategoryId: categoryId,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadMenuStatistics(String merchantId) async {
    try {
      final statistics = await _menuService.getMenuStatistics(merchantId);
      state = state.copyWith(statistics: statistics);
    } catch (e) {
      // Don't update error state for statistics - non-critical
      print('Failed to load menu statistics: $e');
    }
  }

  void selectCategory(String? categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
  }

  Future<void> toggleItemAvailability(String itemId, bool isAvailable) async {
    try {
      await _menuService.updateItemAvailability(itemId, isAvailable);

      // Update local state
      final updatedItems = state.items.map((item) {
        if (item.id == itemId) {
          return item.copyWith(isAvailable: isAvailable);
        }
        return item;
      }).toList();

      state = state.copyWith(items: updatedItems);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> bulkToggleAvailability(List<String> itemIds, bool isAvailable) async {
    try {
      await _menuService.bulkUpdateAvailability(itemIds, isAvailable);

      // Update local state
      final updatedItems = state.items.map((item) {
        if (itemIds.contains(item.id)) {
          return item.copyWith(isAvailable: isAvailable);
        }
        return item;
      }).toList();

      state = state.copyWith(items: updatedItems);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

// Category Form Provider
@riverpod
class CategoryFormNotifier extends _$CategoryFormNotifier {
  late MenuService _menuService;

  @override
  CategoryFormState build() {
    _menuService = ref.read(menuServiceProvider);
    return CategoryFormState();
  }

  Future<bool> createCategory(MenuCategoryModel category) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _menuService.createCategory(category);
      state = state.copyWith(isLoading: false);

      // Refresh categories in main provider
      if (ref.read(menuNotifierProvider).categories.isNotEmpty) {
        ref.read(menuNotifierProvider.notifier).loadCategories(category.merchantId);
      }

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateCategory(MenuCategoryModel category) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _menuService.updateCategory(category);
      state = state.copyWith(isLoading: false);

      // Refresh categories in main provider
      ref.read(menuNotifierProvider.notifier).loadCategories(category.merchantId);

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId, String merchantId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _menuService.deleteCategory(categoryId);
      state = state.copyWith(isLoading: false);

      // Refresh categories in main provider
      ref.read(menuNotifierProvider.notifier).loadCategories(merchantId);

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }
}

// Menu Item Form Provider
@riverpod
class MenuItemFormNotifier extends _$MenuItemFormNotifier {
  late MenuService _menuService;

  @override
  MenuItemFormState build() {
    _menuService = ref.read(menuServiceProvider);
    return MenuItemFormState();
  }

  Future<bool> createMenuItem(MenuItemModel item) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _menuService.createMenuItem(item);
      state = state.copyWith(isLoading: false);

      // Refresh items in main provider
      ref.read(menuNotifierProvider.notifier).loadMenuItems(
        item.merchantId,
        categoryId: item.categoryId,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateMenuItem(MenuItemModel item) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _menuService.updateMenuItem(item);
      state = state.copyWith(isLoading: false);

      // Refresh items in main provider
      ref.read(menuNotifierProvider.notifier).loadMenuItems(
        item.merchantId,
        categoryId: item.categoryId,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteMenuItem(String itemId, String merchantId, String? categoryId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _menuService.deleteMenuItem(itemId);
      state = state.copyWith(isLoading: false);

      // Refresh items in main provider
      ref.read(menuNotifierProvider.notifier).loadMenuItems(
        merchantId,
        categoryId: categoryId,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }
}

// Stream providers for real-time updates
@riverpod
Stream<List<MenuCategoryModel>> categoriesStream(Ref ref, String merchantId) {
  final menuService = ref.read(menuServiceProvider);
  return menuService.watchCategories(merchantId);
}

@riverpod
Stream<List<MenuItemModel>> menuItemsStream(Ref ref, String merchantId, {String? categoryId}) {
  final menuService = ref.read(menuServiceProvider);
  return menuService.watchMenuItems(merchantId, categoryId: categoryId);
}