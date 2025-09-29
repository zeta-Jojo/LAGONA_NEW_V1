// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_item_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MenuItemModel _$MenuItemModelFromJson(Map<String, dynamic> json) =>
    MenuItemModel(
      id: json['id'] as String?,
      merchantId: json['merchant_id'] as String,
      categoryId: json['category_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      photos:
          (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList(),
      ingredients: (json['ingredients'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      allergens: (json['allergens'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      preparationTime: (json['preparation_time'] as num?)?.toInt(),
      isAvailable: json['is_available'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
      isSpicy: json['is_spicy'] as bool? ?? false,
      isVegetarian: json['is_vegetarian'] as bool? ?? false,
      isHalal: json['is_halal'] as bool? ?? false,
      status: json['status'] as String? ?? 'available',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      nutritionalInfo: json['nutritional_info'] as Map<String, dynamic>?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$MenuItemModelToJson(MenuItemModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'merchant_id': instance.merchantId,
      'category_id': instance.categoryId,
      'name': instance.name,
      'description': instance.description,
      'price': instance.price,
      'image_url': instance.imageUrl,
      'photos': instance.photos,
      'ingredients': instance.ingredients,
      'allergens': instance.allergens,
      'preparation_time': instance.preparationTime,
      'is_available': instance.isAvailable,
      'is_featured': instance.isFeatured,
      'is_spicy': instance.isSpicy,
      'is_vegetarian': instance.isVegetarian,
      'is_halal': instance.isHalal,
      'status': instance.status,
      'sort_order': instance.sortOrder,
      'nutritional_info': instance.nutritionalInfo,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
    };
