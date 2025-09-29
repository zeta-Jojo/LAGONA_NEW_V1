import 'package:json_annotation/json_annotation.dart';
import '../../shared/models/location_data.dart';

part 'merchant_model.g.dart';

@JsonSerializable(explicitToJson: true)
class MerchantModel {
  final String? id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'business_name')
  final String businessName;
  @JsonKey(name: 'business_type')
  final String businessType;
  final String address;
  @JsonKey(name: 'dti_permit')
  final String? dtiPermit;
  @JsonKey(name: 'business_permit')
  final String? businessPermit;
  @JsonKey(name: 'bir_permit')
  final String? birPermit;
  @JsonKey(name: 'food_license')
  final String? foodLicense;
  @JsonKey(name: 'business_description')
  final String? businessDescription;
  @Deprecated('Use location field instead for consolidated location data')
  final Map<String, dynamic>? coordinates;

  /// Unified location data using JSONB storage (replaces scattered location fields)
  final LocationData? location;

  @JsonKey(name: 'operating_hours')
  final Map<String, dynamic>? operatingHours;
  @JsonKey(name: 'minimum_order')
  final double? minimumOrder;
  @JsonKey(name: 'delivery_radius')
  final int? deliveryRadius;
  @JsonKey(name: 'average_rating')
  final double? averageRating;
  @JsonKey(name: 'rating_count')
  final int? ratingCount;
  final String? status;
  @JsonKey(name: 'commission_rate')
  final double? commissionRate;
  @JsonKey(name: 'total_orders')
  final int? totalOrders;
  @JsonKey(name: 'total_revenue')
  final double? totalRevenue;
  // DEPRECATED: Removed from database - approval now handled via users.status
  @Deprecated('Use users.status for approval tracking instead')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? approvedAt;
  @Deprecated('Use users.status for approval tracking instead')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? approvedBy;
  @Deprecated('Use users.role_data.rejection_reason instead')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? rejectionReason;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime? updatedAt;

  // Additional fields for merchant app
  final String? mcode; // Merchant code (M-CEBU-001)
  @JsonKey(name: 'business_hub_id')
  final String? businessHubId; // Connected Business Hub
  final String? bhcode; // Business Hub code (BH-CEBU-001)
  final String? municipality;
  final String? province;
  @JsonKey(name: 'gcash_number')
  final String? gcashNumber;
  @JsonKey(name: 'contact_number')
  final String? contactNumber;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? email;
  @JsonKey(name: 'cuisine_types')
  final List<String>? cuisineTypes;
  @JsonKey(name: 'preparation_time')
  final int? preparationTime; // Average preparation time in minutes
  @JsonKey(name: 'is_open')
  final bool? isOpen;
  @JsonKey(name: 'accepting_orders')
  final bool? acceptingOrders;

  // DEPRECATED: Removed from database - use location JSONB field instead
  @Deprecated('Use location.display instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? formattedAddress;
  @Deprecated('Use location.plusCode instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? plusCode;
  @Deprecated('Use location.source instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? locationSource;
  @Deprecated('Use location.territory.is_within_bounds instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool? isWithinTerritoryBounds;
  @Deprecated('Use location.territory.distance_from_center instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final double? distanceFromHubCenter;
  @Deprecated('Use location.validationStatus instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? locationValidationStatus;
  @Deprecated('Use location.territory.selected_at instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? locationSelectedAt;
  @Deprecated('Use location.accuracyMeters instead - removed from database')
  @JsonKey(includeFromJson: false, includeToJson: false)
  final double? locationAccuracyMeters;

  MerchantModel({
    this.id,
    required this.userId,
    required this.businessName,
    required this.businessType,
    required this.address,
    this.dtiPermit,
    this.businessPermit,
    this.birPermit,
    this.foodLicense,
    this.businessDescription,
    this.coordinates,
    this.location,
    this.operatingHours,
    this.minimumOrder,
    this.deliveryRadius,
    this.averageRating,
    this.ratingCount,
    this.status,
    this.commissionRate,
    this.totalOrders,
    this.totalRevenue,
    this.approvedAt,
    this.approvedBy,
    this.rejectionReason,
    this.createdAt,
    this.updatedAt,
    this.mcode,
    this.businessHubId,
    this.bhcode,
    this.municipality,
    this.province,
    this.gcashNumber,
    this.contactNumber,
    this.email,
    this.cuisineTypes,
    this.preparationTime,
    this.isOpen,
    this.acceptingOrders,
    this.formattedAddress,
    this.plusCode,
    this.locationSource,
    this.isWithinTerritoryBounds,
    this.distanceFromHubCenter,
    this.locationValidationStatus,
    this.locationSelectedAt,
    this.locationAccuracyMeters,
  });

  factory MerchantModel.fromJson(Map<String, dynamic> json) =>
      _$MerchantModelFromJson(json);

  Map<String, dynamic> toJson() => _$MerchantModelToJson(this);

  MerchantModel copyWith({
    String? id,
    String? userId,
    String? businessName,
    String? businessType,
    String? address,
    String? dtiPermit,
    String? businessPermit,
    String? birPermit,
    String? foodLicense,
    String? businessDescription,
    Map<String, dynamic>? coordinates,
    LocationData? location,
    Map<String, dynamic>? operatingHours,
    double? minimumOrder,
    int? deliveryRadius,
    double? averageRating,
    int? ratingCount,
    String? status,
    double? commissionRate,
    int? totalOrders,
    double? totalRevenue,
    DateTime? approvedAt,
    String? approvedBy,
    String? rejectionReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? mcode,
    String? businessHubId,
    String? bhcode,
    String? municipality,
    String? province,
    String? gcashNumber,
    String? contactNumber,
    String? email,
    List<String>? cuisineTypes,
    int? preparationTime,
    bool? isOpen,
    bool? acceptingOrders,
    String? formattedAddress,
    String? plusCode,
    String? locationSource,
    bool? isWithinTerritoryBounds,
    double? distanceFromHubCenter,
    String? locationValidationStatus,
    DateTime? locationSelectedAt,
    double? locationAccuracyMeters,
  }) {
    return MerchantModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      businessName: businessName ?? this.businessName,
      businessType: businessType ?? this.businessType,
      address: address ?? this.address,
      dtiPermit: dtiPermit ?? this.dtiPermit,
      businessPermit: businessPermit ?? this.businessPermit,
      birPermit: birPermit ?? this.birPermit,
      foodLicense: foodLicense ?? this.foodLicense,
      businessDescription: businessDescription ?? this.businessDescription,
      // ignore: deprecated_member_use_from_same_package
      coordinates: coordinates ?? this.coordinates,
      location: location ?? this.location,
      operatingHours: operatingHours ?? this.operatingHours,
      minimumOrder: minimumOrder ?? this.minimumOrder,
      deliveryRadius: deliveryRadius ?? this.deliveryRadius,
      averageRating: averageRating ?? this.averageRating,
      ratingCount: ratingCount ?? this.ratingCount,
      status: status ?? this.status,
      commissionRate: commissionRate ?? this.commissionRate,
      totalOrders: totalOrders ?? this.totalOrders,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      // ignore: deprecated_member_use_from_same_package
      approvedAt: approvedAt ?? this.approvedAt,
      // ignore: deprecated_member_use_from_same_package
      approvedBy: approvedBy ?? this.approvedBy,
      // ignore: deprecated_member_use_from_same_package
      rejectionReason: rejectionReason ?? this.rejectionReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      mcode: mcode ?? this.mcode,
      businessHubId: businessHubId ?? this.businessHubId,
      bhcode: bhcode ?? this.bhcode,
      municipality: municipality ?? this.municipality,
      province: province ?? this.province,
      gcashNumber: gcashNumber ?? this.gcashNumber,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      cuisineTypes: cuisineTypes ?? this.cuisineTypes,
      preparationTime: preparationTime ?? this.preparationTime,
      isOpen: isOpen ?? this.isOpen,
      acceptingOrders: acceptingOrders ?? this.acceptingOrders,
      // ignore: deprecated_member_use_from_same_package
      formattedAddress: formattedAddress ?? this.formattedAddress,
      // ignore: deprecated_member_use_from_same_package
      plusCode: plusCode ?? this.plusCode,
      // ignore: deprecated_member_use_from_same_package
      locationSource: locationSource ?? this.locationSource,
      // ignore: deprecated_member_use_from_same_package
      isWithinTerritoryBounds: isWithinTerritoryBounds ?? this.isWithinTerritoryBounds,
      // ignore: deprecated_member_use_from_same_package
      distanceFromHubCenter: distanceFromHubCenter ?? this.distanceFromHubCenter,
      // ignore: deprecated_member_use_from_same_package
      locationValidationStatus: locationValidationStatus ?? this.locationValidationStatus,
      // ignore: deprecated_member_use_from_same_package
      locationSelectedAt: locationSelectedAt ?? this.locationSelectedAt,
      // ignore: deprecated_member_use_from_same_package
      locationAccuracyMeters: locationAccuracyMeters ?? this.locationAccuracyMeters,
    );
  }

  /// Helper method to create LocationData from deprecated individual fields
  /// Used for migrating from old structure to new unified JSONB structure
  LocationData? get locationFromDeprecatedFields {
    // ignore: deprecated_member_use_from_same_package
    if (coordinates == null) return null;

    return LocationData.fromRestaurantLocation(
      // ignore: deprecated_member_use_from_same_package
      display: formattedAddress ?? address,
      // ignore: deprecated_member_use_from_same_package
      plusCode: plusCode,
      // ignore: deprecated_member_use_from_same_package
      lat: (coordinates!['latitude'] as num?)?.toDouble() ?? 0.0,
      // ignore: deprecated_member_use_from_same_package
      lng: (coordinates!['longitude'] as num?)?.toDouble() ?? 0.0,
      // ignore: deprecated_member_use_from_same_package
      accuracyMeters: locationAccuracyMeters,
      // ignore: deprecated_member_use_from_same_package
      source: locationSource ?? 'user_selection',
      // ignore: deprecated_member_use_from_same_package
      validationStatus: locationValidationStatus ?? 'pending',
      administrative: {
        'region': '',
        'province': province ?? '',
        'municipality': municipality ?? '',
        'barangay': '',
        'zone': '',
        'district': '',
      },
      radiusKm: deliveryRadius?.toDouble() ?? 5.0,
      // ignore: deprecated_member_use_from_same_package
      isWithinBounds: isWithinTerritoryBounds ?? true,
      // ignore: deprecated_member_use_from_same_package
      distanceFromCenter: distanceFromHubCenter ?? 0.0,
    );
  }

  /// Helper method to get latitude from either new or old structure
  double get latitude {
    if (location != null) return location!.coordinates.latitude;
    // ignore: deprecated_member_use_from_same_package
    if (coordinates != null) return (coordinates!['latitude'] as num?)?.toDouble() ?? 0.0;
    return 0.0;
  }

  /// Helper method to get longitude from either new or old structure
  double get longitude {
    if (location != null) return location!.coordinates.longitude;
    // ignore: deprecated_member_use_from_same_package
    if (coordinates != null) return (coordinates!['longitude'] as num?)?.toDouble() ?? 0.0;
    return 0.0;
  }

  /// Helper method to get display address from either new or old structure
  String get displayAddress {
    if (location != null) return location!.display;
    // ignore: deprecated_member_use_from_same_package
    return formattedAddress ?? address;
  }

  /// Helper method to get Plus Code from either new or old structure
  String? get merchantPlusCode {
    if (location != null) return location!.plusCode;
    // ignore: deprecated_member_use_from_same_package
    return plusCode;
  }

  /// Helper method to check if location is within territory bounds
  bool get isLocationWithinBounds {
    if (location != null) return location!.isWithinTerritoryBounds;
    // ignore: deprecated_member_use_from_same_package
    return isWithinTerritoryBounds ?? true;
  }

  // Document URL getter methods - fetch from merchant_documents table
  // These methods should be used with merchant documents data when displaying logo/QR
  // The actual implementation will be handled by service layer methods

  /// Returns the business logo URL from merchant_documents with document_type 'logo'
  /// This is a placeholder - actual implementation should fetch from merchant_documents
  String? getBusinessLogoUrl(List<Map<String, dynamic>>? documents) {
    if (documents == null) return null;
    try {
      final logoDoc = documents.firstWhere(
        (doc) => doc['document_type'] == 'logo',
      );
      return logoDoc['file_url'] as String?;
    } catch (e) {
      return null;
    }
  }

  /// Returns the GCash QR code URL from merchant_documents with document_type 'gcash_qr'
  /// This is a placeholder - actual implementation should fetch from merchant_documents
  String? getGcashQrCodeUrl(List<Map<String, dynamic>>? documents) {
    if (documents == null) return null;
    try {
      final gcashDoc = documents.firstWhere(
        (doc) => doc['document_type'] == 'gcash_qr',
      );
      return gcashDoc['file_url'] as String?;
    } catch (e) {
      return null;
    }
  }

  // Helper methods
  bool get isApproved => status?.toLowerCase() == 'active';
  bool get isPending => status?.toLowerCase() == 'pending';
  bool get isRejected => status?.toLowerCase() == 'rejected';
  bool get canAcceptOrders => isApproved && (isOpen ?? false) && (acceptingOrders ?? false);

  // Calculate if merchant is currently open based on operating hours
  bool isCurrentlyOpen() {
    if (operatingHours == null) return false;

    final now = DateTime.now();
    final dayOfWeek = _getDayOfWeek(now.weekday);
    final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final todayHours = operatingHours![dayOfWeek];
    if (todayHours == null) return false;

    final openTime = todayHours['open_time'] as String?;
    final closeTime = todayHours['close_time'] as String?;
    final isClosed = todayHours['is_closed'] as bool? ?? false;

    if (isClosed || openTime == null || closeTime == null) return false;

    return currentTime.compareTo(openTime) >= 0 && currentTime.compareTo(closeTime) <= 0;
  }

  String _getDayOfWeek(int weekday) {
    switch (weekday) {
      case 1:
        return 'monday';
      case 2:
        return 'tuesday';
      case 3:
        return 'wednesday';
      case 4:
        return 'thursday';
      case 5:
        return 'friday';
      case 6:
        return 'saturday';
      case 7:
        return 'sunday';
      default:
        return 'monday';
    }
  }
}