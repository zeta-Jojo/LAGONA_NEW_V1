import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import 'restaurant_detail_screen.dart';

class AllRestaurantsScreen extends ConsumerStatefulWidget {
  const AllRestaurantsScreen({super.key});

  @override
  ConsumerState<AllRestaurantsScreen> createState() => _AllRestaurantsScreenState();
}

class _AllRestaurantsScreenState extends ConsumerState<AllRestaurantsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  String _selectedSort = 'Popular';

  final List<String> _filters = ['All', 'Fast Food', 'Asian', 'Pizza', 'Filipino', 'Desserts', 'Healthy'];
  final List<String> _sortOptions = ['Popular', 'Rating', 'Delivery Time', 'Distance'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 2),
                spreadRadius: 0,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 22, color: Colors.black87),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
        title: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
          child: const Text(
            'All Restaurants',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: IconButton(
              icon: Icon(Icons.search_rounded, color: AppColors.customerAccent),
              onPressed: () {
                HapticFeedback.lightImpact();
                // Expand search field
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                // Search Bar
                Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.grey200, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.customerAccent.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                        child: const Icon(
                          Icons.search_rounded,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Search restaurants or cuisine...',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 18),
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          onTap: () {
                            HapticFeedback.lightImpact();
                          },
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.customerAccent.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Filter and Sort Row
                Row(
                  children: [
                    // Filter Dropdown
                    Expanded(
                      child: _buildDropdown(
                        'Filter: $_selectedFilter',
                        _filters,
                        _selectedFilter,
                        (value) => setState(() => _selectedFilter = value),
                        Icons.tune_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    
                    // Sort Dropdown
                    Expanded(
                      child: _buildDropdown(
                        'Sort: $_selectedSort',
                        _sortOptions,
                        _selectedSort,
                        (value) => setState(() => _selectedSort = value),
                        Icons.sort_rounded,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Results Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      ShaderMask(
                        blendMode: BlendMode.srcIn,
                        shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
                        child: const Icon(
                          Icons.restaurant_rounded,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '156 restaurants found',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.customerAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 16, color: AppColors.customerAccent),
                      const SizedBox(width: 6),
                      Text(
                        'Makati City',
                        style: TextStyle(
                          color: AppColors.customerAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Restaurant List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              physics: const BouncingScrollPhysics(),
              itemCount: _getFilteredRestaurants().length,
              itemBuilder: (context, index) {
                return _buildRestaurantCard(_getFilteredRestaurants()[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String title,
    List<String> options,
    String selectedValue,
    Function(String) onChanged,
    IconData icon,
  ) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedValue,
          isExpanded: true,
          icon: ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
            child: Icon(icon, size: 16),
          ),
          style: TextStyle(
            color: Colors.black87,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          items: options.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) {
              HapticFeedback.selectionClick();
              onChanged(newValue);
            }
          },
        ),
      ),
    );
  }

  Widget _buildRestaurantCard(Map<String, dynamic> restaurant) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 0,
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RestaurantDetailScreen(
                restaurant: restaurant,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant Image
            Stack(
              children: [
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      image: DecorationImage(
                        image: AssetImage(restaurant['image']),
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Add image overlay gradient
                    foregroundDecoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.4),
                        ],
                        stops: const [0.7, 1.0],
                      ),
                    ),
                  ),
                  
                  // Rating Badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            restaurant['rating'].toString(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Delivery Fee Badge
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.customerAccent.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        restaurant['deliveryFee'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  
                  // Restaurant name overlay
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Text(
                      restaurant['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  
                  // Favorite Button
                  Positioned(
                    bottom: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            spreadRadius: 0,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.favorite_border_rounded,
                        color: AppColors.customerAccent,
                        size: 20,
                      ),
                    ),
                  ),
                ],
            ),
            
            // Restaurant Info
            Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Distance and Delivery Time Row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.customerAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color: AppColors.customerAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          restaurant['distance'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.customerAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: AppColors.customerAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          restaurant['deliveryTime'],
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Reviews
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.customerAccent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.people_alt_rounded,
                            size: 16,
                            color: AppColors.customerAccent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${restaurant['reviews']} reviews',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Tags - optimized with max of 3 and +X more indicator
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: (restaurant['tags'] as List<String>).take(3).map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.grey100,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        if ((restaurant['tags'] as List<String>).length > 3) 
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              "+${(restaurant['tags'] as List<String>).length - 3} more",
                              style: TextStyle(
                                color: AppColors.customerAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
  }

  List<Map<String, dynamic>> _getFilteredRestaurants() {
    final allRestaurants = [
      {
        'name': 'Burger Palace',
        'image': 'assets/images/order_from_favorites.jpg',
        'rating': 4.8,
        'deliveryTime': '20-30 min',
        'deliveryFee': 'PHP 45',
        'distance': '1.2 km',
        'tags': ['Burgers', 'Fast Food'],
        'reviews': 324,
        'category': 'Fast Food',
      },
      {
        'name': 'Pizza Heaven',
        'image': 'assets/images/grow_your_business.jpg',
        'rating': 4.5,
        'deliveryTime': '25-35 min',
        'deliveryFee': 'PHP 39',
        'distance': '2.1 km',
        'tags': ['Pizza', 'Italian'],
        'reviews': 187,
        'category': 'Pizza',
      },
      {
        'name': 'Asian Wok',
        'image': 'assets/images/choose_your_role.jpg',
        'rating': 4.6,
        'deliveryTime': '30-40 min',
        'deliveryFee': 'PHP 55',
        'distance': '3.2 km',
        'tags': ['Asian', 'Chinese'],
        'reviews': 142,
        'category': 'Asian',
      },
      {
        'name': 'Chicken Express',
        'image': 'assets/images/money_delivering.jpg',
        'rating': 4.3,
        'deliveryTime': '15-25 min',
        'deliveryFee': 'PHP 29',
        'distance': '0.8 km',
        'tags': ['Chicken', 'Fast Food'],
        'reviews': 259,
        'category': 'Fast Food',
      },
      {
        'name': 'Sushi Bar',
        'image': 'assets/images/order_from_favorites.jpg',
        'rating': 4.7,
        'deliveryTime': '35-45 min',
        'deliveryFee': 'PHP 65',
        'distance': '4.1 km',
        'tags': ['Sushi', 'Japanese'],
        'reviews': 89,
        'category': 'Asian',
      },
      {
        'name': 'Filipino Feast',
        'image': 'assets/images/grow_your_business.jpg',
        'rating': 4.4,
        'deliveryTime': '25-35 min',
        'deliveryFee': 'PHP 35',
        'distance': '1.8 km',
        'tags': ['Filipino', 'Local'],
        'reviews': 203,
        'category': 'Filipino',
      },
    ];

    // Filter by category
    List<Map<String, dynamic>> filtered = _selectedFilter == 'All' 
        ? allRestaurants
        : allRestaurants.where((restaurant) => restaurant['category'] == _selectedFilter).toList();

    // Sort by selected option
    switch (_selectedSort) {
      case 'Rating':
        filtered.sort((a, b) => (b['rating'] as double).compareTo(a['rating'] as double));
        break;
      case 'Delivery Time':
        filtered.sort((a, b) => a['deliveryTime'].compareTo(b['deliveryTime']));
        break;
      case 'Distance':
        filtered.sort((a, b) => a['distance'].compareTo(b['distance']));
        break;
      default: // Popular
        break;
    }

    return filtered;
  }
}