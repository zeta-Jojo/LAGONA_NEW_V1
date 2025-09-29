import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/menu/menu_category_model.dart';
import '../../../models/menu/menu_item_model.dart';
import '../../../providers/merchant/merchant_provider.dart';
import '../../../providers/menu/menu_provider.dart';
import '../../../shared/widgets/widgets.dart';
import '../widgets/menu/category_card.dart';
import '../widgets/menu/menu_item_card.dart';
import '../widgets/menu/add_category_dialog.dart';
import '../widgets/menu/add_menu_item_dialog.dart';

class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedCategoryId;
  final List<String> _selectedItems = [];
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadData() {
    final merchantState = ref.read(merchantNotifierProvider);
    if (merchantState.merchant != null) {
      final merchantId = merchantState.merchant!.id!;
      ref.read(menuNotifierProvider.notifier).loadCategories(merchantId);
      ref.read(menuNotifierProvider.notifier).loadMenuStatistics(merchantId);
    }
  }

  void _onCategorySelected(String? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
    });

    final merchantState = ref.read(merchantNotifierProvider);
    if (merchantState.merchant != null) {
      ref.read(menuNotifierProvider.notifier).loadMenuItems(
        merchantState.merchant!.id!,
        categoryId: categoryId,
      );
    }
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedItems.clear();
      }
    });
  }

  void _toggleItemSelection(String itemId) {
    setState(() {
      if (_selectedItems.contains(itemId)) {
        _selectedItems.remove(itemId);
      } else {
        _selectedItems.add(itemId);
      }
    });
  }

  Future<void> _bulkToggleAvailability(bool isAvailable) async {
    if (_selectedItems.isEmpty) return;

    await ref.read(menuNotifierProvider.notifier)
        .bulkToggleAvailability(_selectedItems, isAvailable);

    setState(() {
      _selectedItems.clear();
      _isSelectionMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuNotifierProvider);
    final merchantState = ref.watch(merchantNotifierProvider);

    if (merchantState.merchant == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: AppTheme.neutral50,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          // Statistics cards
          if (menuState.statistics != null) _buildStatisticsCards(menuState.statistics!),

          // Tab bar
          Container(
            color: AppTheme.lagonaPureWhite,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.lagonaPrimaryOrange,
              unselectedLabelColor: AppTheme.neutral500,
              indicatorColor: AppTheme.lagonaPrimaryOrange,
              tabs: const [
                Tab(text: 'Categories'),
                Tab(text: 'Menu Items'),
              ],
            ),
          ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCategoriesTab(menuState),
                _buildMenuItemsTab(menuState),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  AppBar _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.lagonaPureWhite,
      elevation: 0,
      title: Text(
        'Menu Management',
        style: TextStyle(
          color: AppTheme.lagonaDeepBlack,
          fontSize: 20.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        if (_isSelectionMode && _selectedItems.isNotEmpty) ...[
          IconButton(
            onPressed: () => _bulkToggleAvailability(true),
            icon: Icon(Icons.check_circle, color: AppTheme.success),
            tooltip: 'Make Available',
          ),
          IconButton(
            onPressed: () => _bulkToggleAvailability(false),
            icon: Icon(Icons.cancel, color: AppTheme.error),
            tooltip: 'Make Unavailable',
          ),
          IconButton(
            onPressed: _toggleSelectionMode,
            icon: const Icon(Icons.close),
            tooltip: 'Cancel Selection',
          ),
        ] else if (_tabController.index == 1) ...[
          IconButton(
            onPressed: _toggleSelectionMode,
            icon: const Icon(Icons.checklist),
            tooltip: 'Bulk Actions',
          ),
        ],
      ],
    );
  }

  Widget _buildStatisticsCards(Map<String, dynamic> stats) {
    return Container(
      padding: EdgeInsets.all(16.w),
      color: AppTheme.lagonaPureWhite,
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              'Categories',
              '${stats['totalCategories'] ?? 0}',
              Icons.category,
              AppTheme.lagonaPrimaryOrange,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildStatCard(
              'Total Items',
              '${stats['totalItems'] ?? 0}',
              Icons.restaurant_menu,
              AppTheme.lagonaPrimaryBlue,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildStatCard(
              'Available',
              '${stats['availableItems'] ?? 0}',
              Icons.check_circle,
              AppTheme.success,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _buildStatCard(
              'Out of Stock',
              '${stats['outOfStockItems'] ?? 0}',
              Icons.warning,
              AppTheme.warning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20.w),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: AppTheme.lagonaDeepBlack,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppTheme.neutral600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTab(MenuState menuState) {
    if (menuState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (menuState.categories.isEmpty) {
      return _buildEmptyState(
        icon: Icons.category,
        title: 'No Categories Yet',
        message: 'Create your first menu category to organize your items',
        actionText: 'Add Category',
        onAction: () => _showAddCategoryDialog(),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: menuState.categories.length,
      itemBuilder: (context, index) {
        final category = menuState.categories[index];
        return CategoryCard(
          category: category,
          onTap: () => _onCategorySelected(category.id),
          onEdit: () => _showEditCategoryDialog(category),
          onDelete: () => _showDeleteCategoryDialog(category),
        );
      },
    );
  }

  Widget _buildMenuItemsTab(MenuState menuState) {
    if (_selectedCategoryId == null) {
      return _buildEmptyState(
        icon: Icons.restaurant_menu,
        title: 'Select a Category',
        message: 'Choose a category from the Categories tab to view its menu items',
        actionText: 'Go to Categories',
        onAction: () => _tabController.animateTo(0),
      );
    }

    if (menuState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (menuState.items.isEmpty) {
      return _buildEmptyState(
        icon: Icons.restaurant_menu,
        title: 'No Menu Items',
        message: 'Add your first menu item to this category',
        actionText: 'Add Menu Item',
        onAction: () => _showAddMenuItemDialog(),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: menuState.items.length,
      itemBuilder: (context, index) {
        final item = menuState.items[index];
        return MenuItemCard(
          item: item,
          isSelected: _selectedItems.contains(item.id),
          isSelectionMode: _isSelectionMode,
          onTap: () {
            if (_isSelectionMode) {
              _toggleItemSelection(item.id!);
            } else {
              _showEditMenuItemDialog(item);
            }
          },
          onToggleAvailability: (isAvailable) {
            ref.read(menuNotifierProvider.notifier)
                .toggleItemAvailability(item.id!, isAvailable);
          },
          onEdit: () => _showEditMenuItemDialog(item),
          onDelete: () => _showDeleteMenuItemDialog(item),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.neutral200,
              ),
              child: Icon(
                icon,
                size: 40.w,
                color: AppTheme.neutral500,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lagonaDeepBlack,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              message,
              style: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            LagonaButton(
              text: actionText,
              onPressed: onAction,
              variant: ButtonVariant.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    if (_tabController.index == 0) {
      return FloatingActionButton(
        onPressed: _showAddCategoryDialog,
        backgroundColor: AppTheme.lagonaPrimaryOrange,
        child: const Icon(Icons.add, color: Colors.white),
      );
    } else if (_selectedCategoryId != null) {
      return FloatingActionButton(
        onPressed: _showAddMenuItemDialog,
        backgroundColor: AppTheme.lagonaPrimaryOrange,
        child: const Icon(Icons.add, color: Colors.white),
      );
    }
    return null;
  }

  // Dialog methods
  void _showAddCategoryDialog() {
    final merchantId = ref.read(merchantNotifierProvider).merchant!.id!;
    showDialog(
      context: context,
      builder: (context) => AddCategoryDialog(merchantId: merchantId),
    );
  }

  void _showEditCategoryDialog(MenuCategoryModel category) {
    showDialog(
      context: context,
      builder: (context) => AddCategoryDialog(
        merchantId: category.merchantId,
        category: category,
      ),
    );
  }

  void _showDeleteCategoryDialog(MenuCategoryModel category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(categoryFormNotifierProvider.notifier)
                  .deleteCategory(category.id!, category.merchantId);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddMenuItemDialog() {
    if (_selectedCategoryId == null) return;
    final merchantId = ref.read(merchantNotifierProvider).merchant!.id!;
    showDialog(
      context: context,
      builder: (context) => AddMenuItemDialog(
        merchantId: merchantId,
        categoryId: _selectedCategoryId!,
      ),
    );
  }

  void _showEditMenuItemDialog(MenuItemModel item) {
    showDialog(
      context: context,
      builder: (context) => AddMenuItemDialog(
        merchantId: item.merchantId,
        categoryId: item.categoryId,
        item: item,
      ),
    );
  }

  void _showDeleteMenuItemDialog(MenuItemModel item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Menu Item'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(menuItemFormNotifierProvider.notifier)
                  .deleteMenuItem(item.id!, item.merchantId, item.categoryId);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}