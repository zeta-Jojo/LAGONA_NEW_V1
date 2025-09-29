import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/menu/menu_category_model.dart';
import '../../models/menu/menu_item_model.dart';
import '../supabase/supabase_service.dart';

part 'menu_service.g.dart';

@riverpod
MenuService menuService(Ref ref) {
  return MenuService(ref.read(supabaseServiceProvider));
}

class MenuService {
  final SupabaseClient _supabase;

  MenuService(this._supabase);

  // Categories Management
  Future<List<MenuCategoryModel>> getCategories(String merchantId) async {
    try {
      final response = await _supabase
          .from('merchant_categories')
          .select('*')
          .eq('merchant_id', merchantId)
          .order('display_order', ascending: true);

      return response
          .map((item) => MenuCategoryModel.fromJson(item))
          .toList();
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }

  Future<MenuCategoryModel> createCategory(MenuCategoryModel category) async {
    try {
      final categoryData = category.toJson()..remove('id');
      categoryData['created_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('merchant_categories')
          .insert(categoryData)
          .select()
          .single();

      return MenuCategoryModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create category: $e');
    }
  }

  Future<MenuCategoryModel> updateCategory(MenuCategoryModel category) async {
    try {
      final categoryData = category.toJson();
      categoryData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('merchant_categories')
          .update(categoryData)
          .eq('id', category.id!)
          .select()
          .single();

      return MenuCategoryModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _supabase
          .from('merchant_categories')
          .delete()
          .eq('id', categoryId);
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  Future<void> reorderCategories(String merchantId, List<String> categoryIds) async {
    try {
      for (int i = 0; i < categoryIds.length; i++) {
        await _supabase
            .from('merchant_categories')
            .update({
              'display_order': i,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', categoryIds[i])
            .eq('merchant_id', merchantId);
      }
    } catch (e) {
      throw Exception('Failed to reorder categories: $e');
    }
  }

  // Menu Items Management
  Future<List<MenuItemModel>> getMenuItems(String merchantId, {String? categoryId}) async {
    try {
      var query = _supabase
          .from('merchant_items')
          .select('*')
          .eq('merchant_id', merchantId);

      if (categoryId != null) {
        query = query.eq('category_id', categoryId);
      }

      final response = await query.order('created_at', ascending: true);

      return response
          .map((item) => MenuItemModel.fromJson(item))
          .toList();
    } catch (e) {
      throw Exception('Failed to get menu items: $e');
    }
  }

  Future<MenuItemModel> createMenuItem(MenuItemModel item) async {
    try {
      final itemData = item.toJson()..remove('id');
      itemData['created_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('merchant_items')
          .insert(itemData)
          .select()
          .single();

      return MenuItemModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create menu item: $e');
    }
  }

  Future<MenuItemModel> updateMenuItem(MenuItemModel item) async {
    try {
      final itemData = item.toJson();
      itemData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('merchant_items')
          .update(itemData)
          .eq('id', item.id!)
          .select()
          .single();

      return MenuItemModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update menu item: $e');
    }
  }

  Future<void> deleteMenuItem(String itemId) async {
    try {
      await _supabase
          .from('merchant_items')
          .delete()
          .eq('id', itemId);
    } catch (e) {
      throw Exception('Failed to delete menu item: $e');
    }
  }

  Future<void> updateItemAvailability(String itemId, bool isAvailable) async {
    try {
      await _supabase
          .from('merchant_items')
          .update({
            'is_available': isAvailable,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', itemId);
    } catch (e) {
      throw Exception('Failed to update item availability: $e');
    }
  }

  Future<void> bulkUpdateAvailability(List<String> itemIds, bool isAvailable) async {
    try {
      await _supabase
          .from('merchant_items')
          .update({
            'is_available': isAvailable,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .inFilter('id', itemIds);
    } catch (e) {
      throw Exception('Failed to bulk update availability: $e');
    }
  }

  Future<void> reorderMenuItems(String categoryId, List<String> itemIds) async {
    try {
      for (int i = 0; i < itemIds.length; i++) {
        await _supabase
            .from('merchant_items')
            .update({
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', itemIds[i])
            .eq('category_id', categoryId);
      }
    } catch (e) {
      throw Exception('Failed to reorder menu items: $e');
    }
  }

  // Statistics and Analytics
  Future<Map<String, dynamic>> getMenuStatistics(String merchantId) async {
    try {
      // Get total categories
      final categoriesResponse = await _supabase
          .from('merchant_categories')
          .select('id')
          .eq('merchant_id', merchantId)
          .eq('is_active', true)
          .count();

      // Get total items
      final itemsResponse = await _supabase
          .from('merchant_items')
          .select('id, is_available')
          .eq('merchant_id', merchantId);

      final totalItems = itemsResponse.length;
      final availableItems = itemsResponse.where((item) => item['is_available'] == true).length;
      final outOfStockItems = itemsResponse.where((item) => item['is_available'] == false).length;

      // Get top selling items from orders (placeholder for now)
      final topSellingItems = await _getTopSellingItems(merchantId);

      return {
        'totalCategories': categoriesResponse.count,
        'totalItems': totalItems,
        'availableItems': availableItems,
        'outOfStockItems': outOfStockItems,
        'topSellingItems': topSellingItems,
      };
    } catch (e) {
      throw Exception('Failed to get menu statistics: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _getTopSellingItems(String merchantId) async {
    try {
      // This would join with order_items table when available
      // For now, return empty list
      return [];
    } catch (e) {
      return [];
    }
  }

  // Real-time updates
  Stream<List<MenuCategoryModel>> watchCategories(String merchantId) {
    return _supabase
        .from('merchant_categories')
        .stream(primaryKey: ['id'])
        .eq('merchant_id', merchantId)
        .map((data) => data.map((item) => MenuCategoryModel.fromJson(item)).toList());
  }

  Stream<List<MenuItemModel>> watchMenuItems(String merchantId, {String? categoryId}) {
    return _supabase
        .from('merchant_items')
        .stream(primaryKey: ['id'])
        .map((data) {
          var filteredData = data.where((item) => item['merchant_id'] == merchantId);
          if (categoryId != null) {
            filteredData = filteredData.where((item) => item['category_id'] == categoryId);
          }
          return filteredData.map((item) => MenuItemModel.fromJson(item)).toList();
        });
  }
}