enum UserRole {
  admin,
  businessHub,
  loadingStation,
  rider,
  merchant,
  customer,
  shareholder;

  String toJson() {
    switch (this) {
      case UserRole.admin:
        return 'admin';
      case UserRole.businessHub:
        return 'business_hub';
      case UserRole.loadingStation:
        return 'loading_station';
      case UserRole.rider:
        return 'rider';
      case UserRole.merchant:
        return 'merchant';
      case UserRole.customer:
        return 'customer';
      case UserRole.shareholder:
        return 'shareholder';
    }
  }

  static UserRole fromJson(String value) {
    switch (value) {
      case 'admin':
        return UserRole.admin;
      case 'business_hub':
        return UserRole.businessHub;
      case 'loading_station':
        return UserRole.loadingStation;
      case 'rider':
        return UserRole.rider;
      case 'merchant':
        return UserRole.merchant;
      case 'customer':
        return UserRole.customer;
      case 'shareholder':
        return UserRole.shareholder;
      default:
        return UserRole.customer;
    }
  }
}

enum UserStatus {
  active,
  inactive,
  pending,
  suspended,
  rejected;

  String toJson() {
    switch (this) {
      case UserStatus.active:
        return 'active';
      case UserStatus.inactive:
        return 'inactive';
      case UserStatus.pending:
        return 'pending';
      case UserStatus.suspended:
        return 'suspended';
      case UserStatus.rejected:
        return 'rejected';
    }
  }

  static UserStatus fromJson(String value) {
    switch (value) {
      case 'active':
        return UserStatus.active;
      case 'inactive':
        return UserStatus.inactive;
      case 'pending':
        return UserStatus.pending;
      case 'suspended':
        return UserStatus.suspended;
      case 'rejected':
        return UserStatus.rejected;
      default:
        return UserStatus.pending;
    }
  }
}

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserRole role;
  final UserStatus status;
  final String? profileImageUrl;
  final DateTime? emailVerifiedAt;
  final DateTime? phoneVerifiedAt;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? roleData;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    required this.status,
    this.profileImageUrl,
    this.emailVerifiedAt,
    this.phoneVerifiedAt,
    required this.createdAt,
    this.updatedAt,
    this.roleData,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': role.toJson(),
        'status': status.toJson(),
        'profile_image_url': profileImageUrl,
        'email_verified_at': emailVerifiedAt?.toIso8601String(),
        'phone_verified_at': phoneVerifiedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
        'role_data': roleData,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        email: json['email'] as String,
        fullName: json['full_name'] as String,
        phoneNumber: json['phone_number'] as String,
        role: UserRole.fromJson(json['role'] as String),
        status: UserStatus.fromJson(json['status'] as String),
        profileImageUrl: json['profile_image_url'] as String?,
        emailVerifiedAt: json['email_verified_at'] != null
            ? DateTime.parse(json['email_verified_at'] as String)
            : null,
        phoneVerifiedAt: json['phone_verified_at'] != null
            ? DateTime.parse(json['phone_verified_at'] as String)
            : null,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'] as String)
            : null,
        roleData: json['role_data'] as Map<String, dynamic>?,
      );

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    UserRole? role,
    UserStatus? status,
    String? profileImageUrl,
    DateTime? emailVerifiedAt,
    DateTime? phoneVerifiedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? roleData,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      status: status ?? this.status,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      roleData: roleData ?? this.roleData,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  // Computed getters - DIRECT ACCESS, NO GENERATION ISSUES!
  String get initials {
    final nameParts = fullName.trim().split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts.first[0].toUpperCase()}${nameParts.last[0].toUpperCase()}';
    } else if (nameParts.isNotEmpty) {
      return nameParts.first.length >= 2 
        ? '${nameParts.first[0].toUpperCase()}${nameParts.first[1].toUpperCase()}'
        : nameParts.first[0].toUpperCase();
    }
    return 'U'; // Default fallback
  }

  String get firstName {
    final nameParts = fullName.trim().split(' ');
    return nameParts.isNotEmpty ? nameParts.first : '';
  }
  
  String get lastName {
    final nameParts = fullName.trim().split(' ');
    return nameParts.length > 1 ? nameParts.last : '';
  }
  
  bool get isEmailVerified => emailVerifiedAt != null;
  bool get isPhoneVerified => phoneVerifiedAt != null;
  bool get isFullyVerified => isEmailVerified && isPhoneVerified;
  bool get isActive => status == UserStatus.active;
  bool get isPending => status == UserStatus.pending;
  bool get isBusinessHub => role == UserRole.businessHub;

  @override
  String toString() {
    return 'UserModel(id: $id, fullName: $fullName, role: $role, status: $status)';
  }
}