import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../providers/merchant/merchant_provider.dart';
import '../../../providers/auth/auth_provider.dart';
import 'dashboard_screen.dart';
import '../../auth/screens/register_screen.dart';
import 'menu_screen.dart';
import 'orders_screen.dart';
import 'analytics_screen.dart';

class HomeScreenContainer extends ConsumerStatefulWidget {
  const HomeScreenContainer({super.key});

  @override
  ConsumerState<HomeScreenContainer> createState() => _HomeScreenContainerState();
}

class _HomeScreenContainerState extends ConsumerState<HomeScreenContainer> {
  int _currentIndex = 0;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeMerchant();
  }

  Future<void> _initializeMerchant() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      await ref.read(merchantNotifierProvider.notifier).loadMerchantProfile(user.id);
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final merchantStatus = ref.watch(merchantStatusProvider);
    final isLoading = ref.watch(isMerchantLoadingProvider);

    if (!_isInitialized || isLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.lagonaPureWhite,
        body: Center(
          child: LagonaLoading(),
        ),
      );
    }

    // If merchant is not registered, show registration screen
    if (merchantStatus == MerchantStatus.notRegistered) {
      return const RegisterScreen();
    }

    // Main merchant app with bottom navigation
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          MerchantDashboardScreen(),
          OrdersScreen(),
          MenuScreen(),
          AnalyticsScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, -2),
            blurRadius: 16,
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.dashboard_outlined,
                activeIcon: Icons.dashboard,
                label: 'Dashboard',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long,
                label: 'Orders',
                badge: _getOrderBadge(),
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.menu_book_outlined,
                activeIcon: Icons.menu_book,
                label: 'Menu',
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.analytics_outlined,
                activeIcon: Icons.analytics,
                label: 'Analytics',
              ),
              _buildNavItem(
                index: 4,
                icon: Icons.person_outline,
                activeIcon: Icons.person,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    Widget? badge,
  }) {
    final isActive = _currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.all(isActive ? 8.w : 6.w),
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      isActive ? activeIcon : icon,
                      size: 24.sp,
                      color: isActive
                          ? AppTheme.lagonaPrimaryOrange
                          : AppTheme.neutral600,
                    ),
                  ),
                  if (badge != null)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: badge,
                    ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive
                      ? AppTheme.lagonaPrimaryOrange
                      : AppTheme.neutral600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _getOrderBadge() {
    // In a real app, this would show the number of pending orders
    // For now, we'll return null (no badge)
    return null;
  }
}




class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.neutral100,
      appBar: AppBar(
        backgroundColor: AppTheme.lagonaPureWhite,
        elevation: 0,
        title: Text(
          'Profile',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 80.sp,
              color: AppTheme.neutral400,
            ),
            SizedBox(height: 24.h),
            Text(
              'Merchant Profile',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.lagonaDeepBlack,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Coming Soon',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppTheme.neutral600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}