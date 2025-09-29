import 'package:json_annotation/json_annotation.dart';

part 'menu_item_model.g.dart';

@JsonSerializable(explicitToJson: true)
class MenuItemModel {
  final String? id;
  @JsonKey(name: 'merchant_id')
  final String merchantId;
  @JsonKey(name: 'category_id')
  final String? categoryId;
  final String name;
  final String? description;
  final double price;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final List<String>? photos;
  final List<String>? ingredients;
  final List<String>? allergens;
  @JsonKey(name: 'preparation_time')
  final int? preparationTime;
  @JsonKey(name: 'is_available')
  final bool isAvailable;
  @JsonKey(name: 'is_featured')
  final bool isFeatured;
  @JsonKey(name: 'is_spicy')
  final bool isSpicy;
  @JsonKey(name: 'is_vegetarian')
  final bool isVegetarian;
  @JsonKey(name: 'is_halal')
  final bool isHalal;
  final String status;
  @JsonKey(name: 'sort_order')
  final int sortOrder;
  @JsonKey(name: 'nutritional_info')
  final Map<String, dynamic>? nutritionalInfo;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  MenuItemModel({
    this.id,
    required this.merchantId,
    this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.imageUrl,
    this.photos,
    this.ingredients,
    this.allergens,
    this.preparationTime,
    this.isAvailable = true,
    this.isFeatured = false,
    this.isSpicy = false,
    this.isVegetarian = false,
    this.isHalal = false,
    this.status = 'available',
    this.sortOrder = 0,
    this.nutritionalInfo,
    this.createdAt,
    this.updatedAt,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) =>
      _$MenuItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$MenuItemModelToJson(this);

  MenuItemModel copyWith({
    String? id,
    String? merchantId,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    List<String>? photos,
    List<String>? ingredients,
    List<String>? allergens,
    int? preparationTime,
    bool? isAvailable,
    bool? isFeatured,
    bool? isSpicy,
    bool? isVegetarian,
    bool? isHalal,
    String? status,
    int? sortOrder,
    Map<String, dynamic>? nutritionalInfo,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItemModel(
      id: id ?? this.id,
      merchantId: merchantId ?? this.merchantId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      photos: photos ?? this.photos,
      ingredients: ingredients ?? this.ingredients,
      allergens: allergens ?? this.allergens,
      preparationTime: preparationTime ?? this.preparationTime,
      isAvailable: isAvailable ?? this.isAvailable,
      isFeatured: isFeatured ?? this.isFeatured,
      isSpicy: isSpicy ?? this.isSpicy,
      isVegetarian: isVegetarian ?? this.isVegetarian,
      isHalal: isHalal ?? this.isHalal,
      status: status ?? this.status,
      sortOrder: sortOrder ?? this.sortOrder,
      nutritionalInfo: nutritionalInfo ?? this.nutritionalInfo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}