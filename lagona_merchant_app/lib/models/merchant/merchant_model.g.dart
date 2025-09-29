// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'merchant_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MerchantModel _$MerchantModelFromJson(Map<String, dynamic> json) =>
    MerchantModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      businessName: json['business_name'] as String,
      businessType: json['business_type'] as String,
      address: json['address'] as String,
      dtiPermit: json['dti_permit'] as String?,
      businessPermit: json['business_permit'] as String?,
      birPermit: json['bir_permit'] as String?,
      foodLicense: json['food_license'] as String?,
      businessDescription: json['business_description'] as String?,
      coordinates: json['coordinates'] as Map<String, dynamic>?,
      location: json['location'] == null
          ? null
          : LocationData.fromJson(json['location'] as Map<String, dynamic>),
      operatingHours: json['operating_hours'] as Map<String, dynamic>?,
      minimumOrder: (json['minimum_order'] as num?)?.toDouble(),
      deliveryRadius: (json['delivery_radius'] as num?)?.toInt(),
      averageRating: (json['average_rating'] as num?)?.toDouble(),
      ratingCount: (json['rating_count'] as num?)?.toInt(),
      status: json['status'] as String?,
      commissionRate: (json['commission_rate'] as num?)?.toDouble(),
      totalOrders: (json['total_orders'] as num?)?.toInt(),
      totalRevenue: (json['total_revenue'] as num?)?.toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
      mcode: json['mcode'] as String?,
      businessHubId: json['business_hub_id'] as String?,
      bhcode: json['bhcode'] as String?,
      municipality: json['municipality'] as String?,
      province: json['province'] as String?,
      gcashNumber: json['gcash_number'] as String?,
      contactNumber: json['contact_number'] as String?,
      cuisineTypes: (json['cuisine_types'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      preparationTime: (json['preparation_time'] as num?)?.toInt(),
      isOpen: json['is_open'] as bool?,
      acceptingOrders: json['accepting_orders'] as bool?,
    );

Map<String, dynamic> _$MerchantModelToJson(MerchantModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'business_name': instance.businessName,
      'business_type': instance.businessType,
      'address': instance.address,
      'dti_permit': instance.dtiPermit,
      'business_permit': instance.businessPermit,
      'bir_permit': instance.birPermit,
      'food_license': instance.foodLicense,
      'business_description': instance.businessDescription,
      'coordinates': instance.coordinates,
      'location': instance.location?.toJson(),
      'operating_hours': instance.operatingHours,
      'minimum_order': instance.minimumOrder,
      'delivery_radius': instance.deliveryRadius,
      'average_rating': instance.averageRating,
      'rating_count': instance.ratingCount,
      'status': instance.status,
      'commission_rate': instance.commissionRate,
      'total_orders': instance.totalOrders,
      'total_revenue': instance.totalRevenue,
      'created_at': instance.createdAt?.toIso8601String(),
      'updated_at': instance.updatedAt?.toIso8601String(),
      'mcode': instance.mcode,
      'business_hub_id': instance.businessHubId,
      'bhcode': instance.bhcode,
      'municipality': instance.municipality,
      'province': instance.province,
      'gcash_number': instance.gcashNumber,
      'contact_number': instance.contactNumber,
      'cuisine_types': instance.cuisineTypes,
      'preparation_time': instance.preparationTime,
      'is_open': instance.isOpen,
      'accepting_orders': instance.acceptingOrders,
    };
