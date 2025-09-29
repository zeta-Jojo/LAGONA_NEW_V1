import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../providers/auth/auth_provider.dart';
import 'all_restaurants_screen.dart';
import 'all_recent_orders_screen.dart';
import 'restaurant_detail_screen.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    
    return RefreshIndicator(
      color: AppColors.customerAccent,
      backgroundColor: Colors.white,
      onRefresh: () async {
        // Simulate refresh
        await Future.delayed(const Duration(milliseconds: 1500));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Greeting and user info with enhanced styling
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '$greeting, ',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.customerAccent,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              TextSpan(
                                text: '${currentUser?.fullName != null ? currentUser!.fullName.split(' ').first : 'there'}!',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Discover delicious food near you',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                            height: 1.4,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: currentUser?.profileImageUrl != null
                        ? CircleAvatar(
                            radius: 24,
                            backgroundImage: NetworkImage(currentUser!.profileImageUrl!),
                          )
                        : CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.customerAccent.withOpacity(0.1),
                            child: Icon(
                              Icons.person_rounded,
                              color: AppColors.customerAccent,
                              size: 26,
                            ),
                          ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Search bar
            _buildSearchBar(context),
            const SizedBox(height: 28),
            
            // Featured categories
            _buildCategorySection(context),
            const SizedBox(height: 32),
            
            // Popular restaurants
            _buildSectionHeader(context, 'Popular near you'),
            const SizedBox(height: 16),
            _buildRestaurantList(context),
            const SizedBox(height: 32),
            
            // Recently ordered
            _buildSectionHeader(context, 'Order again'),
            const SizedBox(height: 16),
            _buildRecentOrdersList(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
      ),
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  Widget _buildSearchBar(BuildContext context) {
    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(20),
      color: Colors.transparent,
      child: Container(
        height: 60,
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
            const SizedBox(width: 18),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
              child: const Icon(
                Icons.search_rounded,
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Search restaurants, cuisines, dishes...',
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
                  // Navigate to search screen or show search modal
                },
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              margin: const EdgeInsets.only(right: 10),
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
    );
  }

  Widget _buildCategorySection(BuildContext context) {
    final categories = [
      {
        'name': 'Fast Food', 
        'icon': Icons.fastfood, 
        'color': const Color(0xFFFD5C63),
        'gradient': const LinearGradient(
          colors: [Color(0xFFFD5C63), Color(0xFFFF8A65)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
      {
        'name': 'Asian', 
        'icon': Icons.ramen_dining, 
        'color': const Color(0xFF32A7E2),
        'gradient': const LinearGradient(
          colors: [Color(0xFF32A7E2), Color(0xFF5CBBFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
      {
        'name': 'Pizza', 
        'icon': Icons.local_pizza, 
        'color': const Color(0xFFFFA000),
        'gradient': const LinearGradient(
          colors: [Color(0xFFFFA000), Color(0xFFFFCC80)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
      {
        'name': 'Filipino', 
        'icon': Icons.rice_bowl, 
        'color': const Color(0xFF7E57C2),
        'gradient': const LinearGradient(
          colors: [Color(0xFF7E57C2), Color(0xFFB39DDB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
      {
        'name': 'Desserts', 
        'icon': Icons.cake, 
        'color': const Color(0xFFEC407A),
        'gradient': const LinearGradient(
          colors: [Color(0xFFEC407A), Color(0xFFF48FB1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
      {
        'name': 'Coffee', 
        'icon': Icons.coffee, 
        'color': const Color(0xFF8D6E63),
        'gradient': const LinearGradient(
          colors: [Color(0xFF8D6E63), Color(0xFFBCAAA4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
      {
        'name': 'Healthy', 
        'icon': Icons.eco, 
        'color': const Color(0xFF66BB6A),
        'gradient': const LinearGradient(
          colors: [Color(0xFF66BB6A), Color(0xFFA5D6A7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
      {
        'name': 'BBQ', 
        'icon': Icons.outdoor_grill, 
        'color': const Color(0xFFEF6C00),
        'gradient': const LinearGradient(
          colors: [Color(0xFFEF6C00), Color(0xFFFFB74D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, 'What are you craving?'),
        const SizedBox(height: AppDimensions.paddingM),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              return _buildCategoryItem(
                context, 
                categories[index]['name'] as String, 
                categories[index]['icon'] as IconData,
                categories[index]['gradient'] as LinearGradient,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryItem(BuildContext context, String name, IconData icon, LinearGradient gradient) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: gradient.colors.first.withOpacity(0.3),
                    blurRadius: 12,
                    spreadRadius: 0,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 36,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 6,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.black87,
            letterSpacing: -0.5,
          ),
        ),
        InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            if (title == 'Popular near you') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AllRestaurantsScreen(),
                ),
              );
            } else if (title == 'Order again') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AllRecentOrdersScreen(),
                ),
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.customerAccent.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'See all',
                  style: TextStyle(
                    color: AppColors.customerAccent,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: AppColors.customerAccent,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRestaurantList(BuildContext context) {
    final restaurants = [
      {
        'name': 'Burger Palace',
        'image': 'assets/images/order_from_favorites.jpg',
        'rating': 4.8,
        'deliveryTime': '20-30 min',
        'deliveryFee': 'PHP 45',
        'tags': ['Burgers', 'Fast Food'],
        'reviews': 324,
      },
      {
        'name': 'Pizza Heaven',
        'image': 'assets/images/grow_your_business.jpg',
        'rating': 4.5,
        'deliveryTime': '25-35 min',
        'deliveryFee': 'PHP 39',
        'tags': ['Pizza', 'Italian'],
        'reviews': 187,
      },
      {
        'name': 'Chicken Express',
        'image': 'assets/images/money_delivering.jpg',
        'rating': 4.3,
        'deliveryTime': '15-25 min',
        'deliveryFee': 'PHP 29',
        'tags': ['Chicken', 'Fast Food'],
        'reviews': 259,
      },
      {
        'name': 'Asian Wok',
        'image': 'assets/images/choose_your_role.jpg',
        'rating': 4.6,
        'deliveryTime': '30-40 min',
        'deliveryFee': 'PHP 55',
        'tags': ['Asian', 'Chinese'],
        'reviews': 142,
      },
    ];

    return SizedBox(
      height: 320,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          final restaurant = restaurants[index];
          return _buildRestaurantCard(
            context,
            restaurant['name'] as String,
            restaurant['rating'] as double,
            restaurant['deliveryTime'] as String,
            restaurant['deliveryFee'] as String,
            restaurant['tags'] as List<String>,
            restaurant['reviews'] as int,
          );
        },
      ),
    );
  }

  Widget _buildRestaurantCard(
    BuildContext context,
    String name,
    double rating,
    String deliveryTime,
    String deliveryFee,
    List<String> tags,
    int reviews,
  ) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RestaurantDetailScreen(
              restaurant: {
                'name': name,
                'rating': rating,
                'deliveryTime': deliveryTime,
                'deliveryFee': deliveryFee,
                'tags': tags,
                'reviews': reviews,
                'distance': '1.2 km',
                'image': 'assets/images/order_from_favorites.jpg',
              },
            ),
          ),
        );
      },
      child: Container(
          width: 320,
          margin: const EdgeInsets.only(right: 20),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Restaurant image
              Stack(
                children: [
                  // Image container with shimmer loading effect
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    child: Container(
                      height: 180,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: AssetImage('assets/images/order_from_favorites.jpg'),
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
                  ),
                  
                  // Rating badge - top left
                  Positioned(
                    top: 16,
                    left: 16,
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
                            rating.toString(),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  // Delivery fee badge - top right
                  Positioned(
                    top: 16,
                    right: 16,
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
                        deliveryFee,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  
                  // Favorite button - bottom right
                  Positioned(
                    bottom: 16,
                    right: 16,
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
                  
                  // Restaurant name on overlay
                  Positioned(
                    bottom: 16,
                    left: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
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
                      ],
                    ),
                  ),
                ],
              ),

              // Restaurant info
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Reviews and delivery time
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
                          '$reviews reviews',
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
                          deliveryTime,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Tags - optimized with max of 2 and reduced spacing
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: tags.take(2).map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.grey100,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        if (tags.length > 2) 
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Text(
                              "+${tags.length - 2} more",
                              style: TextStyle(
                                color: AppColors.customerAccent,
                                fontSize: 11,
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


  Widget _buildRecentOrdersList(BuildContext context) {
    final recentOrders = [
      {
        'restaurant': 'Burger Palace',
        'items': '1x Cheese Burger, 1x Fries',
        'date': '2 days ago',
        'price': 'PHP 245.00',
      },
      {
        'restaurant': 'Pizza Heaven',
        'items': '1x Hawaiian Pizza (Medium)',
        'date': '5 days ago',
        'price': 'PHP 385.00',
      },
    ];

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: recentOrders.length,
      itemBuilder: (context, index) {
        return _buildRecentOrderItem(
          context,
          recentOrders[index]['restaurant'] as String,
          recentOrders[index]['items'] as String,
          recentOrders[index]['date'] as String,
          recentOrders[index]['price'] as String,
        );
      },
    );
  }

  Widget _buildRecentOrderItem(
    BuildContext context,
    String restaurant,
    String items,
    String date,
    String price,
  ) {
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
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Restaurant Image Header with gradient overlay
            Stack(
              children: [
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    image: const DecorationImage(
                      image: AssetImage('assets/images/order_from_favorites.jpg'),
                      fit: BoxFit.cover,
                    ),
                    // Add image overlay gradient
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  // Image gradient overlay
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
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.6, 1.0],
                    ),
                  ),
                ),
                
                // Restaurant name overlay
                Positioned(
                  bottom: 12,
                  left: 16,
                  child: Text(
                    restaurant,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black38,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Reorder Button with gradient
                Positioned(
                  top: 12,
                  right: 12,
                  child: ElevatedButton(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      // Handle reorder
                    },
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      minimumSize: const Size(0, 32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ).copyWith(
                      backgroundColor: MaterialStateProperty.all(
                        AppColors.customerAccent,
                      ),
                      overlayColor: MaterialStateProperty.resolveWith<Color?>(
                        (Set<MaterialState> states) {
                          if (states.contains(MaterialState.pressed)) {
                            return Colors.white.withOpacity(0.2);
                          }
                          return null;
                        },
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.replay_rounded,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Reorder',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            
            // Order Info
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order items and price - fixed layout to prevent overflow
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order items with icon
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.customerAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.fastfood_rounded,
                              color: AppColors.customerAccent,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              items,
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Price, date and estimated delivery time
                      Row(
                        children: [
                          // Date and estimated delivery time
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.customerAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.access_time_rounded,
                              color: AppColors.customerAccent,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  date,
                                  style: TextStyle(
                                    color: Colors.grey.shade800,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Est. delivery: 25-35 min',
                                  style: TextStyle(
                                    color: AppColors.customerAccent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Price with highlight
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.customerAccent.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              price,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.customerAccent,
                              ),
                            ),
                          ),
                    ],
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
}