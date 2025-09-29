import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user/user_role.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final UserRole userRole;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            spreadRadius: 0,
            offset: const Offset(0, -5),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: onTap,
            backgroundColor: Colors.white,
            selectedItemColor: _getRoleColor(),
            unselectedItemColor: AppColors.grey400,
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            type: BottomNavigationBarType.fixed,
            elevation: 0,
            items: _getNavItems(),
          ),
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _getNavItems() {
    switch (userRole) {
      case UserRole.customer:
        return [
          const BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Explore',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.track_changes),
            label: 'Track',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ];

      case UserRole.rider:
        return [
          const BottomNavigationBarItem(
            icon: Icon(Icons.delivery_dining),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Earnings',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ];

      case UserRole.merchant:
        return [
          const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ];
    }
  }

  Color _getRoleColor() {
    switch (userRole) {
      case UserRole.customer:
        return AppColors.customerAccent;
      case UserRole.rider:
        return AppColors.riderAccent;
      case UserRole.merchant:
        return AppColors.merchantAccent;
    }
  }
}

// Modern animated bottom navigation bar with enhanced visual effects
class AnimatedBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final UserRole userRole;

  const AnimatedBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, -6),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        child: Container(
          height: 70,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _buildNavItems(context),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildNavItems(BuildContext context) {
    final items = _getNavItemsData();
    return List.generate(
      items.length,
      (index) => _buildNavItem(
        context,
        icon: items[index]['icon'] as IconData,
        label: items[index]['label'] as String,
        isSelected: currentIndex == index,
        onTap: () => onTap(index),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final color = isSelected ? _getRoleColor() : AppColors.grey400;
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCirc,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? LinearGradient(
                  colors: [
                    _getRoleColor().withOpacity(0.15),
                    _getRoleColor().withOpacity(0.05),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                )
              : null,
          color: isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected ? [
            BoxShadow(
              color: _getRoleColor().withOpacity(0.1),
              blurRadius: 8,
              spreadRadius: 0,
              offset: const Offset(0, 2),
            ),
          ] : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 24,
              width: 24,
              child: isSelected 
                ? ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (bounds) => _getRoleGradient().createShader(bounds),
                    child: Icon(
                      icon,
                      size: 24,
                    ),
                  )
                : Icon(
                    icon,
                    color: color,
                    size: 22,
                  ),
            ),
            const SizedBox(height: 4),
            // Animated Text
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                color: color,
                fontSize: isSelected ? 13 : 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: isSelected ? 0.2 : 0,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getNavItemsData() {
    switch (userRole) {
      case UserRole.customer:
        return [
          {'icon': Icons.restaurant_menu_rounded, 'label': 'Explore'},
          {'icon': Icons.shopping_cart_rounded, 'label': 'Orders'},
          {'icon': Icons.near_me_rounded, 'label': 'Track'},
          {'icon': Icons.person_rounded, 'label': 'Profile'},
        ];

      case UserRole.rider:
        return [
          {'icon': Icons.delivery_dining_rounded, 'label': 'Orders'},
          {'icon': Icons.history_rounded, 'label': 'History'},
          {'icon': Icons.account_balance_wallet_rounded, 'label': 'Earnings'},
          {'icon': Icons.person_rounded, 'label': 'Profile'},
        ];

      case UserRole.merchant:
        return [
          {'icon': Icons.dashboard_rounded, 'label': 'Dashboard'},
          {'icon': Icons.restaurant_menu_rounded, 'label': 'Menu'},
          {'icon': Icons.receipt_long_rounded, 'label': 'Orders'},
          {'icon': Icons.analytics_rounded, 'label': 'Analytics'},
          {'icon': Icons.person_rounded, 'label': 'Profile'},
        ];
    }
  }

  Color _getRoleColor() {
    switch (userRole) {
      case UserRole.customer:
        return AppColors.customerAccent;
      case UserRole.rider:
        return AppColors.riderAccent;
      case UserRole.merchant:
        return AppColors.merchantAccent;
    }
  }
  
  LinearGradient _getRoleGradient() {
    switch (userRole) {
      case UserRole.customer:
        return AppColors.primaryGradient;
      case UserRole.rider:
        return LinearGradient(
          colors: [AppColors.riderAccent, AppColors.riderAccent.withBlue(200)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case UserRole.merchant:
        return LinearGradient(
          colors: [AppColors.merchantAccent, AppColors.merchantAccent.withGreen(200)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }
}