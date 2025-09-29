import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../providers/auth/auth_provider.dart';
import '../../../providers/business_hub/business_hub_provider.dart';
import '../../auth/screens/login_screen.dart';
import '../../splash/screens/splash_screen.dart';
import 'dashboard_screen.dart';
import 'statistics_screen.dart';
import 'profile_screen.dart';

class HomeScreenContainer extends ConsumerStatefulWidget {
  const HomeScreenContainer({super.key});

  @override
  ConsumerState<HomeScreenContainer> createState() => _HomeScreenContainerState();
}

class _HomeScreenContainerState extends ConsumerState<HomeScreenContainer> {
  final PageController _pageController = PageController();
  int _currentPageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPageIndex = index;
    });
  }

  Future<void> _handleRefresh() async {
    await ref.read(businessHubNotifierProvider.notifier).refresh();
    
    if (mounted) {
      context.showSuccess('Dashboard data refreshed!');
    }
  }

  void _handleLogout() async {
    final confirmed = await context.showConfirmationDialog(
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmText: 'Sign Out',
      confirmColor: AppTheme.error,
    );

    if (confirmed == true) {
      await ref.read(authNotifierProvider.notifier).signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SplashScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;
    final businessHubAsync = ref.watch(businessHubNotifierProvider);

    return Scaffold(
      backgroundColor: AppTheme.neutral50,
      body: SafeArea(
        bottom: false,
        child: businessHubAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.lagonaPrimaryOrange),
            ),
          ),
          error: (error, stackTrace) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppTheme.error,
                ),
                SizedBox(height: 16),
                Text(
                  'Failed to load dashboard',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lagonaDeepBlack,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.neutral600,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => ref.invalidate(businessHubNotifierProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (businessHub) {
            if (businessHub == null) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.business_outlined,
                      size: 64,
                      color: AppTheme.neutral400,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No Business Hub Found',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lagonaDeepBlack,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Your account is not associated with a business hub',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.neutral600,
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _handleRefresh,
              color: AppTheme.lagonaPrimaryOrange,
              child: PageView(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                children: [
                  DashboardScreen(
                    user: user,
                    businessHub: businessHub,
                    onLogout: _handleLogout,
                  ),
                  StatisticsScreen(
                    businessHub: businessHub,
                  ),
                  ProfileScreen(
                    user: user,
                    businessHub: businessHub,
                    onLogout: _handleLogout,
                  ),
                ],
              ),
            );
          },
        ),
      ),
      
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.fromLTRB(0, 8.h, 0, 8.h),
        decoration: BoxDecoration(
          color: AppTheme.lagonaPureWhite,
          boxShadow: [
            BoxShadow(
              color: AppTheme.lagonaDeepBlack.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildNavItem('Dashboard', Icons.dashboard, 0),
            _buildNavItem('Statistics', Icons.analytics, 1),
            _buildNavItem('Profile', Icons.person, 2),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(String title, IconData icon, int index) {
    final isSelected = _currentPageIndex == index;
    
    return GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppTheme.lagonaPrimaryOrange.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24.w,
              color: isSelected 
                  ? AppTheme.lagonaPrimaryOrange 
                  : AppTheme.neutral500,
            ),
            SizedBox(height: 4.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected 
                    ? AppTheme.lagonaPrimaryOrange 
                    : AppTheme.neutral500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}