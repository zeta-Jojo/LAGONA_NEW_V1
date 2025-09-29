import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../models/menu/menu_item_model.dart';

class MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onToggleAvailability;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MenuItemCard({
    super.key,
    required this.item,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onTap,
    this.onToggleAvailability,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: AppTheme.lagonaPureWhite,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isSelected ? AppTheme.lagonaPrimaryOrange : AppTheme.neutral200,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: AppTheme.lagonaShadow,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              // Selection checkbox (shown in selection mode)
              if (isSelectionMode) ...[
                Checkbox(
                  value: isSelected,
                  onChanged: (value) => onTap?.call(),
                  activeColor: AppTheme.lagonaPrimaryOrange,
                ),
                SizedBox(width: 8.w),
              ],

              // Item image
              Container(
                width: 70.w,
                height: 70.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  color: AppTheme.neutral100,
                ),
                child: item.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: CachedNetworkImage(
                          imageUrl: item.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppTheme.neutral100,
                            child: Icon(
                              Icons.restaurant,
                              color: AppTheme.neutral500,
                              size: 24.w,
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppTheme.neutral100,
                            child: Icon(
                              Icons.restaurant,
                              color: AppTheme.neutral500,
                              size: 24.w,
                            ),
                          ),
                        ),
                      )
                    : Icon(
                        Icons.restaurant,
                        color: AppTheme.neutral500,
                        size: 28.w,
                      ),
              ),

              SizedBox(width: 12.w),

              // Item info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.lagonaDeepBlack,
                            ),
                          ),
                        ),
                        // Price
                        Text(
                          '₱${item.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.lagonaPrimaryOrange,
                          ),
                        ),
                      ],
                    ),

                    if (item.description != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        item.description!,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppTheme.neutral600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    SizedBox(height: 8.h),

                    // Status and attributes row
                    Row(
                      children: [
                        // Availability status
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: item.isAvailable
                                ? AppTheme.success.withValues(alpha: 0.1)
                                : AppTheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            item.isAvailable ? 'Available' : 'Unavailable',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: item.isAvailable
                                  ? AppTheme.success
                                  : AppTheme.error,
                            ),
                          ),
                        ),

                        SizedBox(width: 8.w),

                        // Dietary attributes
                        if (item.isVegetarian) ...[
                          _buildAttributeChip('🌱', 'Vegetarian'),
                          SizedBox(width: 4.w),
                        ],
                        if (item.isSpicy) ...[
                          _buildAttributeChip('🌶️', 'Spicy'),
                          SizedBox(width: 4.w),
                        ],
                        if (item.isHalal) ...[
                          _buildAttributeChip('🥩', 'Halal'),
                          SizedBox(width: 4.w),
                        ],

                        const Spacer(),

                        // Preparation time
                        if (item.preparationTime != null) ...[
                          Icon(
                            Icons.access_time,
                            size: 14.w,
                            color: AppTheme.neutral500,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${item.preparationTime}min',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppTheme.neutral500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              if (!isSelectionMode) ...[
                SizedBox(width: 8.w),

                // Availability toggle
                Switch(
                  value: item.isAvailable,
                  onChanged: onToggleAvailability,
                  activeColor: AppTheme.success,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),

                // Action menu
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    color: AppTheme.neutral500,
                    size: 20.w,
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        onEdit?.call();
                        break;
                      case 'delete':
                        onDelete?.call();
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 16.w),
                          SizedBox(width: 8.w),
                          const Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16.w, color: AppTheme.error),
                          SizedBox(width: 8.w),
                          Text('Delete', style: TextStyle(color: AppTheme.error)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttributeChip(String emoji, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.neutral100,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        emoji,
        style: TextStyle(fontSize: 10.sp),
      ),
    );
  }
}