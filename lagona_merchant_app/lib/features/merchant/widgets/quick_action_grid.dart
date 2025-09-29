import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';

class QuickActionGrid extends StatelessWidget {
  final bool isOpen;
  final bool acceptingOrders;
  final Function(bool) onToggleOpen;
  final Function(bool) onToggleAcceptingOrders;
  final VoidCallback onMenuManagement;
  final VoidCallback onViewAnalytics;

  const QuickActionGrid({
    super.key,
    required this.isOpen,
    required this.acceptingOrders,
    required this.onToggleOpen,
    required this.onToggleAcceptingOrders,
    required this.onMenuManagement,
    required this.onViewAnalytics,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          // Toggle Switches
          Row(
            children: [
              Expanded(
                child: _buildToggleCard(
                  title: 'Restaurant',
                  subtitle: isOpen ? 'Open' : 'Closed',
                  value: isOpen,
                  onChanged: onToggleOpen,
                  activeColor: AppTheme.success,
                  icon: isOpen ? Icons.store : Icons.store_outlined,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildToggleCard(
                  title: 'Orders',
                  subtitle: acceptingOrders ? 'Accepting' : 'Paused',
                  value: acceptingOrders,
                  onChanged: onToggleAcceptingOrders,
                  activeColor: AppTheme.lagonaPrimaryOrange,
                  icon: acceptingOrders ? Icons.shopping_bag : Icons.shopping_bag_outlined,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  title: 'Menu',
                  icon: Icons.menu_book,
                  color: AppTheme.info,
                  onTap: onMenuManagement,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildActionButton(
                  title: 'Analytics',
                  icon: Icons.bar_chart,
                  color: AppTheme.lagonaPrimaryYellow,
                  onTap: onViewAnalytics,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleCard({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required Color activeColor,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: value ? activeColor.withValues(alpha: 0.05) : AppTheme.neutral100,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: value ? activeColor.withValues(alpha: 0.2) : AppTheme.neutral300,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: value ? activeColor : AppTheme.neutral500,
            size: 20.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppTheme.neutral600,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: value ? activeColor : AppTheme.neutral700,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeColor: activeColor,
              activeTrackColor: activeColor.withValues(alpha: 0.3),
              inactiveThumbColor: AppTheme.neutral400,
              inactiveTrackColor: AppTheme.neutral300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: color.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}