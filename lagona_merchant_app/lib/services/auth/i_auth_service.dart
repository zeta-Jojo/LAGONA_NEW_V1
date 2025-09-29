import 'dart:io';
import '../../models/user/user_model.dart';

/// Interface for authentication services
/// Provides abstraction layer for different auth implementations
abstract class IAuthService {
  /// Get the current authenticated user
  Future<UserModel?> getCurrentUser({int retryCount = 0, int maxRetries = 3});

  /// Sign in with email and password
  Future<UserModel> signIn({
    required String email,
    required String password,
  });

  /// Sign up new user
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    Map<String, dynamic>? businessData,
    File? dtiDocument,
    File? businessLogo,
    File? gcashQrCode,
    File? businessPermitFile,
    File? birDocument,
    File? dohSanitaryDocument,
  });

  /// Reset password via email
  Future<void> resetPassword(String email);

  /// Sign out current user
  Future<void> signOut();

  /// Update user profile
  Future<UserModel> updateProfile({
    required String userId,
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
  });

  /// Change user password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Stream of authentication state changes
  Stream<UserModel?> get authStateChanges;
}