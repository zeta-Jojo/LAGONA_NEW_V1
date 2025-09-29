import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../models/menu/menu_category_model.dart';

class CategoryCard extends StatelessWidget {
  final MenuCategoryModel category;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const CategoryCard({
    super.key,
    required this.category,
    this.onTap,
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
        border: Border.all(color: AppTheme.neutral200),
        boxShadow: AppTheme.lagonaShadow,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: [
              // Category image
              Container(
                width: 60.w,
                height: 60.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.r),
                  color: AppTheme.neutral100,
                ),
                child: category.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: CachedNetworkImage(
                          imageUrl: category.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppTheme.neutral100,
                            child: Icon(
                              Icons.category,
                              color: AppTheme.neutral500,
                              size: 24.w,
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppTheme.neutral100,
                            child: Icon(
                              Icons.category,
                              color: AppTheme.neutral500,
                              size: 24.w,
                            ),
                          ),
                        ),
                      )
                    : Icon(
                        Icons.category,
                        color: AppTheme.neutral500,
                        size: 24.w,
                      ),
              ),

              SizedBox(width: 12.w),

              // Category info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.name,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.lagonaDeepBlack,
                            ),
                          ),
                        ),
                        // Status indicator
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: category.isActive
                                ? AppTheme.success.withValues(alpha: 0.1)
                                : AppTheme.neutral200,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            category.isActive ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: category.isActive
                                  ? AppTheme.success
                                  : AppTheme.neutral600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (category.description != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        category.description!,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppTheme.neutral600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              SizedBox(width: 8.w),

              // Action buttons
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
          ),
        ),
      ),
    );
  }
}