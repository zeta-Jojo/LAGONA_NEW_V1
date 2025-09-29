import 'user_role.dart';

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String phoneNumber;
  final UserRole role;
  final String? profileImageUrl;
  final DateTime createdAt;
  final bool isVerified;
  
  // Role-specific fields
  final String? businessName; // For merchants
  final String? lscode; // For riders
  final String? rcode; // For riders
  final String? gcashNumber; // For merchants
  final List<String>? addresses; // For customers

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    this.profileImageUrl,
    required this.createdAt,
    this.isVerified = false,
    this.businessName,
    this.lscode,
    this.rcode,
    this.gcashNumber,
    this.addresses,
  });

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    UserRole? role,
    String? profileImageUrl,
    DateTime? createdAt,
    bool? isVerified,
    String? businessName,
    String? lscode,
    String? rcode,
    String? gcashNumber,
    List<String>? addresses,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      isVerified: isVerified ?? this.isVerified,
      businessName: businessName ?? this.businessName,
      lscode: lscode ?? this.lscode,
      rcode: rcode ?? this.rcode,
      gcashNumber: gcashNumber ?? this.gcashNumber,
      addresses: addresses ?? this.addresses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'role': role.id,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
      'businessName': businessName,
      'lscode': lscode,
      'rcode': rcode,
      'gcashNumber': gcashNumber,
      'addresses': addresses,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      email: json['email'],
      fullName: json['fullName'],
      phoneNumber: json['phoneNumber'],
      role: UserRole.fromString(json['role']),
      profileImageUrl: json['profileImageUrl'],
      createdAt: DateTime.parse(json['createdAt']),
      isVerified: json['isVerified'] ?? false,
      businessName: json['businessName'],
      lscode: json['lscode'],
      rcode: json['rcode'],
      gcashNumber: json['gcashNumber'],
      addresses: json['addresses']?.cast<String>(),
    );
  }
}

// Authentication state
enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isLoading => status == AuthStatus.loading;
  bool get hasError => status == AuthStatus.error;
}