import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../models/menu/menu_item_model.dart';
import '../../../../models/enums/item_status.dart';
import '../../../../providers/menu/menu_provider.dart';
import '../../../../shared/widgets/widgets.dart';

class AddMenuItemDialog extends ConsumerStatefulWidget {
  final String merchantId;
  final String? categoryId;
  final MenuItemModel? item;

  const AddMenuItemDialog({
    super.key,
    required this.merchantId,
    this.categoryId,
    this.item,
  });

  @override
  ConsumerState<AddMenuItemDialog> createState() => _AddMenuItemDialogState();
}

class _AddMenuItemDialogState extends ConsumerState<AddMenuItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _preparationTimeController = TextEditingController();

  bool _isAvailable = true;
  bool _isSpicy = false;
  bool _isVegetarian = false;
  bool _isHalal = false;
  ItemStatus _status = ItemStatus.available;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final item = widget.item!;
      _nameController.text = item.name;
      _descriptionController.text = item.description ?? '';
      _priceController.text = item.price.toStringAsFixed(2);
      _preparationTimeController.text = item.preparationTime?.toString() ?? '';
      _isAvailable = item.isAvailable;
      _isSpicy = item.isSpicy;
      _isVegetarian = item.isVegetarian;
      _isHalal = item.isHalal;
      _status = ItemStatus.fromString(item.status);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _preparationTimeController.dispose();
    super.dispose();
  }

  Future<void> _saveMenuItem() async {
    if (!_formKey.currentState!.validate()) return;

    context.hideKeyboard();

    final item = MenuItemModel(
      id: _isEditing ? widget.item!.id : null,
      merchantId: widget.merchantId,
      categoryId: widget.categoryId,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      price: double.parse(_priceController.text),
      isAvailable: _isAvailable,
      status: _status.toDbString(),
      preparationTime: _preparationTimeController.text.isEmpty
          ? null
          : int.parse(_preparationTimeController.text),
      isSpicy: _isSpicy,
      isVegetarian: _isVegetarian,
      isHalal: _isHalal,
      sortOrder: _isEditing ? widget.item!.sortOrder : 0,
      createdAt: _isEditing ? widget.item!.createdAt : null,
    );

    bool success;
    if (_isEditing) {
      success = await ref.read(menuItemFormNotifierProvider.notifier)
          .updateMenuItem(item);
    } else {
      success = await ref.read(menuItemFormNotifierProvider.notifier)
          .createMenuItem(item);
    }

    if (success && mounted) {
      Navigator.pop(context);
      context.showSuccess(
        _isEditing ? 'Menu item updated successfully' : 'Menu item created successfully',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(menuItemFormNotifierProvider);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Container(
        padding: EdgeInsets.all(24.w),
        constraints: BoxConstraints(
          maxWidth: 500.w,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Text(
                      _isEditing ? 'Edit Menu Item' : 'Add Menu Item',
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

                // Basic Information Section
                _buildSectionTitle('Basic Information'),
                SizedBox(height: 12.h),

                // Name field
                ModernTextField(
                  label: 'Item Name',
                  hint: 'e.g., Chicken Adobo, Beef Sinigang',
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Item name is required';
                    }
                    if (value.trim().length < 2) {
                      return 'Item name must be at least 2 characters';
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
                    labelText: 'Description',
                    hintText: 'Brief description of the dish',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.length > 200) {
                      return 'Description must be less than 200 characters';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Price and preparation time row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        decoration: InputDecoration(
                          labelText: 'Price (₱)',
                          hintText: '0.00',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Price is required';
                          }
                          final price = double.tryParse(value);
                          if (price == null || price <= 0) {
                            return 'Enter a valid price';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: TextFormField(
                        controller: _preparationTimeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: InputDecoration(
                          labelText: 'Prep Time (min)',
                          hintText: 'Optional',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final time = int.tryParse(value);
                            if (time == null || time <= 0 || time > 999) {
                              return 'Enter valid time';
                            }
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 24.h),

                // Status Section
                _buildSectionTitle('Status'),
                SizedBox(height: 12.h),

                // Availability toggle
                _buildToggleRow('Available', _isAvailable, (value) {
                  setState(() => _isAvailable = value);
                }),

                SizedBox(height: 8.h),

                // Status dropdown
                DropdownButtonFormField<ItemStatus>(
                  value: _status,
                  decoration: InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  items: ItemStatus.values.map((status) {
                    String displayName;
                    switch (status) {
                      case ItemStatus.available:
                        displayName = 'Available';
                        break;
                      case ItemStatus.outOfStock:
                        displayName = 'Out of Stock';
                        break;
                      case ItemStatus.discontinued:
                        displayName = 'Discontinued';
                        break;
                    }
                    return DropdownMenuItem(
                      value: status,
                      child: Text(displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _status = value);
                    }
                  },
                ),

                SizedBox(height: 24.h),

                // Dietary Information Section
                _buildSectionTitle('Dietary Information'),
                SizedBox(height: 12.h),

                _buildToggleRow('Spicy', _isSpicy, (value) {
                  setState(() => _isSpicy = value);
                }),

                SizedBox(height: 8.h),

                _buildToggleRow('Vegetarian', _isVegetarian, (value) {
                  setState(() => _isVegetarian = value);
                }),

                SizedBox(height: 8.h),

                _buildToggleRow('Halal', _isHalal, (value) {
                  setState(() => _isHalal = value);
                }),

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
                        onPressed: _saveMenuItem,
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
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: AppTheme.lagonaDeepBlack,
      ),
    );
  }

  Widget _buildToggleRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppTheme.lagonaDeepBlack,
          ),
        ),
        const Spacer(),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.lagonaPrimaryOrange,
        ),
      ],
    );
  }
}