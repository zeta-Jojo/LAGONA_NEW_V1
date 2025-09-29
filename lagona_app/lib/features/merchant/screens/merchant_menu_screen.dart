import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

class MerchantMenuScreen extends ConsumerStatefulWidget {
  const MerchantMenuScreen({super.key});

  @override
  ConsumerState<MerchantMenuScreen> createState() => _MerchantMenuScreenState();
}

class _MerchantMenuScreenState extends ConsumerState<MerchantMenuScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context),
        backgroundColor: AppColors.merchantAccent,
        child: const Icon(Icons.add),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with search
          Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Menu Management',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: Icon(_isSearching ? Icons.close : Icons.search),
                      onPressed: () {
                        setState(() {
                          _isSearching = !_isSearching;
                          if (!_isSearching) {
                            _searchController.clear();
                          }
                        });
                      },
                    ),
                  ],
                ),
                
                if (_isSearching) ...[
                  const SizedBox(height: AppDimensions.paddingM),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search menu items...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                ],
                
                const SizedBox(height: AppDimensions.paddingL),
                
                // Category tabs
                TabBar(
                  controller: _tabController,
                  labelColor: AppColors.merchantAccent,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.merchantAccent,
                  isScrollable: true,
                  tabs: const [
                    Tab(text: 'All Items'),
                    Tab(text: 'Main Course'),
                    Tab(text: 'Appetizers'),
                    Tab(text: 'Desserts'),
                  ],
                ),
              ],
            ),
          ),
          
          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllItemsTab(),
                _buildCategoryTab('Main Course'),
                _buildCategoryTab('Appetizers'),
                _buildCategoryTab('Desserts'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllItemsTab() {
    // Mock menu items for the "All" tab
    final allItems = [
      {
        'name': 'Cheeseburger Deluxe',
        'category': 'Main Course',
        'price': '₱150.00',
        'description': 'Juicy beef patty with cheese, lettuce, tomato, and special sauce',
        'availability': true,
      },
      {
        'name': 'Pepperoni Pizza',
        'category': 'Main Course',
        'price': '₱280.00',
        'description': 'Classic pepperoni pizza with mozzarella cheese and tomato sauce',
        'availability': true,
      },
      {
        'name': 'Chicken Wings',
        'category': 'Appetizers',
        'price': '₱220.00',
        'description': 'Spicy buffalo wings served with blue cheese dip',
        'availability': true,
      },
      {
        'name': 'Caesar Salad',
        'category': 'Appetizers',
        'price': '₱180.00',
        'description': 'Fresh romaine lettuce with caesar dressing, croutons, and parmesan',
        'availability': true,
      },
      {
        'name': 'Chocolate Cake',
        'category': 'Desserts',
        'price': '₱150.00',
        'description': 'Rich chocolate cake with ganache frosting',
        'availability': false,
      },
      {
        'name': 'Ice Cream Sundae',
        'category': 'Desserts',
        'price': '₱120.00',
        'description': 'Vanilla ice cream with chocolate sauce and whipped cream',
        'availability': true,
      },
    ];

    // Filter items if searching
    final filteredItems = _searchController.text.isEmpty
        ? allItems
        : allItems.where((item) => 
            (item['name'] as String).toLowerCase().contains(_searchController.text.toLowerCase()) ||
            (item['description'] as String).toLowerCase().contains(_searchController.text.toLowerCase()) ||
            (item['category'] as String).toLowerCase().contains(_searchController.text.toLowerCase())
          ).toList();

    if (filteredItems.isEmpty) {
      return _buildEmptyState(
        'No items found',
        'Try adjusting your search or add new items to your menu',
      );
    }

    return _buildMenuItemsList(filteredItems);
  }

  Widget _buildCategoryTab(String category) {
    // Mock items for specific categories
    final Map<String, List<Map<String, dynamic>>> categoryItems = {
      'Main Course': [
        {
          'name': 'Cheeseburger Deluxe',
          'category': 'Main Course',
          'price': '₱150.00',
          'description': 'Juicy beef patty with cheese, lettuce, tomato, and special sauce',
          'availability': true,
        },
        {
          'name': 'Pepperoni Pizza',
          'category': 'Main Course',
          'price': '₱280.00',
          'description': 'Classic pepperoni pizza with mozzarella cheese and tomato sauce',
          'availability': true,
        },
        {
          'name': 'Spaghetti Bolognese',
          'category': 'Main Course',
          'price': '₱200.00',
          'description': 'Classic Italian pasta with rich meat sauce',
          'availability': true,
        },
      ],
      'Appetizers': [
        {
          'name': 'Chicken Wings',
          'category': 'Appetizers',
          'price': '₱220.00',
          'description': 'Spicy buffalo wings served with blue cheese dip',
          'availability': true,
        },
        {
          'name': 'Caesar Salad',
          'category': 'Appetizers',
          'price': '₱180.00',
          'description': 'Fresh romaine lettuce with caesar dressing, croutons, and parmesan',
          'availability': true,
        },
        {
          'name': 'Mozzarella Sticks',
          'category': 'Appetizers',
          'price': '₱150.00',
          'description': 'Crispy breaded mozzarella sticks with marinara sauce',
          'availability': false,
        },
      ],
      'Desserts': [
        {
          'name': 'Chocolate Cake',
          'category': 'Desserts',
          'price': '₱150.00',
          'description': 'Rich chocolate cake with ganache frosting',
          'availability': false,
        },
        {
          'name': 'Ice Cream Sundae',
          'category': 'Desserts',
          'price': '₱120.00',
          'description': 'Vanilla ice cream with chocolate sauce and whipped cream',
          'availability': true,
        },
        {
          'name': 'Cheesecake',
          'category': 'Desserts',
          'price': '₱180.00',
          'description': 'New York style cheesecake with berry compote',
          'availability': true,
        },
      ],
    };

    final items = categoryItems[category] ?? [];
    
    // Filter items if searching
    final filteredItems = _searchController.text.isEmpty
        ? items
        : items.where((item) => 
            (item['name'] as String).toLowerCase().contains(_searchController.text.toLowerCase()) ||
            (item['description'] as String).toLowerCase().contains(_searchController.text.toLowerCase())
          ).toList();

    if (filteredItems.isEmpty) {
      return _buildEmptyState(
        'No ${category.toLowerCase()} items found',
        _searchController.text.isEmpty 
            ? 'Add new items to this category'
            : 'Try adjusting your search criteria',
      );
    }

    return _buildMenuItemsList(filteredItems);
  }

  Widget _buildMenuItemsList(List<Map<String, dynamic>> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _buildMenuItemCard(context, items[index]);
      },
    );
  }

  Widget _buildMenuItemCard(BuildContext context, Map<String, dynamic> item) {
    final isAvailable = item['availability'] as bool;
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radiusM),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Row(
        children: [
          // Item image (placeholder)
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.grey300,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppDimensions.radiusM),
                bottomLeft: Radius.circular(AppDimensions.radiusM),
              ),
              image: const DecorationImage(
                image: AssetImage('assets/images/placeholder.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          
          // Item details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and category
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['name'] as String,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              item['category'] as String,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Price
                      Text(
                        item['price'] as String,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.merchantAccent,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Description
                  Text(
                    item['description'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Availability toggle and actions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Availability toggle
                      Row(
                        children: [
                          Switch(
                            value: isAvailable,
                            onChanged: (value) {
                              // In a real app, update the item's availability
                            },
                            activeColor: AppColors.merchantAccent,
                          ),
                          Text(
                            isAvailable ? 'Available' : 'Unavailable',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isAvailable ? AppColors.success : AppColors.error,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      
                      // Action buttons
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              color: AppColors.merchantAccent,
                              size: 20,
                            ),
                            onPressed: () => _showEditItemDialog(context, item),
                            tooltip: 'Edit',
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                              size: 20,
                            ),
                            onPressed: () => _showDeleteConfirmationDialog(context, item),
                            tooltip: 'Delete',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.merchantAccent.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.restaurant_menu,
                size: 40,
                color: AppColors.merchantAccent,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingL),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingM),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXL),
            ElevatedButton.icon(
              onPressed: () => _showAddItemDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add New Item'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.merchantAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Menu Item'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // In a real app, this would be a form with TextFormFields
              // for name, price, category, description, etc.
              Text('Menu item form would go here'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // In a real app, save the new item
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.merchantAccent,
            ),
            child: const Text('Add Item'),
          ),
        ],
      ),
    );
  }

  void _showEditItemDialog(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Menu Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // In a real app, this would be a form with TextFormFields
              // populated with the item's current values
              Text('Editing: ${item['name']}'),
              const Text('Edit form would go here'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // In a real app, save the edited item
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.merchantAccent,
            ),
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, Map<String, dynamic> item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item['name']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // In a real app, delete the item
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}