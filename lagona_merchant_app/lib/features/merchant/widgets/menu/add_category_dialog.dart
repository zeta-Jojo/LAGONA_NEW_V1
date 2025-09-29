import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../models/menu/menu_category_model.dart';
import '../../../../providers/menu/menu_provider.dart';
import '../../../../shared/widgets/widgets.dart';

class AddCategoryDialog extends ConsumerStatefulWidget {
  final String merchantId;
  final MenuCategoryModel? category;

  const AddCategoryDialog({
    super.key,
    required this.merchantId,
    this.category,
  });

  @override
  ConsumerState<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends ConsumerState<AddCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isActive = true;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _nameController.text = widget.category!.name;
      _descriptionController.text = widget.category!.description ?? '';
      _isActive = widget.category!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveCategory() async {
    if (!_formKey.currentState!.validate()) return;

    context.hideKeyboard();

    final category = MenuCategoryModel(
      id: _isEditing ? widget.category!.id : null,
      merchantId: widget.merchantId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      isActive: _isActive,
      sortOrder: _isEditing ? widget.category!.sortOrder : 0,
      createdAt: _isEditing ? widget.category!.createdAt : null,
    );

    bool success;
    if (_isEditing) {
      success = await ref.read(categoryFormNotifierProvider.notifier)
          .updateCategory(category);
    } else {
      success = await ref.read(categoryFormNotifierProvider.notifier)
          .createCategory(category);
    }

    if (success && mounted) {
      Navigator.pop(context);
      context.showSuccess(
        _isEditing ? 'Category updated successfully' : 'Category created successfully',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(categoryFormNotifierProvider);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        padding: EdgeInsets.all(24.w),
        constraints: BoxConstraints(maxWidth: 400.w),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Text(
                    _isEditing ? 'Edit Category' : 'Add Category',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.lagonaDeepBlack,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: AppTheme.neutral500,
                      size: 24.w,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24.h),

              // Name field
              ModernTextField(
                label: 'Category Name',
                hint: 'e.g., Main Dishes, Desserts',
                controller: _nameController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Category name is required';
                  }
                  if (value.trim().length < 2) {
                    return 'Category name must be at least 2 characters';
                  }
                  return null;
                },
              ),

              SizedBox(height: 16.h),

              // Description field
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description (Optional)',
                  hintText: 'Brief description of this category',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              ),

              SizedBox(height: 16.h),

              // Active toggle
              Row(
                children: [
                  Text(
                    'Active',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.lagonaDeepBlack,
                    ),
                  ),
                  const Spacer(),
                  Switch(
                    value: _isActive,
                    onChanged: (value) => setState(() => _isActive = value),
                    activeColor: AppTheme.success,
                  ),
                ],
              ),

              SizedBox(height: 16.h),

              // Help text
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: AppTheme.neutral100,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppTheme.neutral500,
                      size: 16.w,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Categories help organize your menu items. Inactive categories won\'t be visible to customers.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppTheme.neutral600,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Error display
              if (formState.error != null) ...[
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppTheme.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppTheme.error,
                        size: 16.w,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          formState.error!,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              SizedBox(height: 24.h),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: LagonaButton(
                      text: 'Cancel',
                      onPressed: formState.isLoading ? null : () => Navigator.pop(context),
                      variant: ButtonVariant.outlined,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: LagonaButton(
                      text: _isEditing ? 'Update' : 'Create',
                      onPressed: _saveCategory,
                      isLoading: formState.isLoading,
                      variant: ButtonVariant.primary,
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