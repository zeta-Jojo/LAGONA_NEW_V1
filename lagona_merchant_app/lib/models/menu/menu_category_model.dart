import 'package:json_annotation/json_annotation.dart';

part 'menu_category_model.g.dart';

@JsonSerializable(explicitToJson: true)
class MenuCategoryModel {
  final String? id;
  final String merchantId;
  final String name;
  final String? description;
  @JsonKey(name: 'icon_url')
  final String? imageUrl;
  @JsonKey(name: 'display_order')
  final int sortOrder;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MenuCategoryModel({
    this.id,
    required this.merchantId,
    required this.name,
    this.description,
    this.imageUrl,
    this.sortOrder = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) =>
      _$MenuCategoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$MenuCategoryModelToJson(this);

  MenuCategoryModel copyWith({
    String? id,
    String? merchantId,
    String? name,
    String? description,
    String? imageUrl,
    int? sortOrder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuCategoryModel(
      id: id ?? this.id,
      merchantId: merchantId ?? this.merchantId,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}