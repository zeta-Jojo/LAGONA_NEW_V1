import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user/user_model.dart';
import '../../services/auth/auth_service.dart';
import '../../services/auth/i_auth_service.dart';
import '../../core/exceptions/auth_exceptions.dart';
import '../../core/providers/provider_manager.dart';

// Auth state notifier - NO autoDispose to prevent state reset
class AuthNotifier extends StateNotifier<AuthState> {
  final IAuthService _authService;
  final Ref _ref;
  
  AuthNotifier(this._authService, this._ref) : super(AuthState.initial()) {
    _init();
  }

  void _init() {
    // Listen to Supabase auth state changes for real-time updates
    _authService.authStateChanges.listen(
      (user) {
        if (user != null) {
          state = state.copyWith(
            isAuthenticated: true,
            user: user,
            isLoading: false,
            error: null,
          );
        } else {
          _clearAllUserData();
          state = state.copyWith(
            isAuthenticated: false,
            user: null,
            isLoading: false,
            error: null,
          );
        }
      },
      onError: (error) {
        if (error is UserDataMissingException) {
          // Ghost session detected and automatically cleared in auth stream
          debugPrint('👻 [AUTH_PROVIDER] Ghost session detected in auth stream: ${error.message}');
          debugPrint('   • Session was auto-cleared by AuthService');
          debugPrint('   • Updating state to show error');

          // Clear all user data and set appropriate state
          _clearAllUserData();
          state = state.copyWith(
            isAuthenticated: false,
            user: null,
            isLoading: false,
            error: error.message,
          );
        } else {
          // Handle other auth stream errors
          debugPrint('❌ [AUTH_PROVIDER] Auth stream error: $error');
          state = state.copyWith(
            isLoading: false,
            error: error.toString(),
          );
        }
      },
    );

    // Check initial auth state
    _checkInitialAuthState();
  }

  Future<void> _checkInitialAuthState() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
          isLoading: false,
        );
      } else {
        state = state.copyWith(isLoading: false);
      }
    } on UserDataMissingException catch (e) {
      // Ghost session detected and automatically cleared
      debugPrint('👻 [AUTH_PROVIDER] Ghost session detected during init: ${e.message}');
      debugPrint('   • Session was auto-cleared by AuthService');
      debugPrint('   • Redirecting to login with explanation');

      // Clear all user data and set appropriate state
      _clearAllUserData();
      state = state.copyWith(
        isAuthenticated: false,
        user: null,
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = await _authService.signIn(
        email: email,
        password: password,
      );

      // Validate that user is a Business Hub
      if (user.role != UserRole.businessHub) {
        state = state.copyWith(
          isLoading: false,
          error: 'Access denied. This app is for Business Hub users only.',
        );
        return false;
      }

      // Validate user status
      if (user.status != UserStatus.active) {
        String statusMessage;
        switch (user.status) {
          case UserStatus.pending:
            statusMessage = 'Your account is pending admin approval. Please check back later or contact support for assistance.';
            break;
          case UserStatus.inactive:
            statusMessage = 'Your account has been deactivated. Please contact admin support to reactivate your account.';
            break;
          case UserStatus.suspended:
            statusMessage = 'Your account has been suspended. Please contact admin support to resolve this issue.';
            break;
          case UserStatus.rejected:
            statusMessage = 'Your account registration was not approved. Please contact admin support for more information.';
            break;
          default:
            statusMessage = 'Your account is not active. Please contact admin support for assistance.';
        }

        // Store user data along with error so login screen can access user status
        state = state.copyWith(
          user: user, // Store user data even when login fails for status reasons
          isAuthenticated: false, // Not authenticated due to status
          isLoading: false,
          error: statusMessage,
        );
        return false;
      }

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );

      return true;
    } on AuthCredentialException catch (e) {
      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String businessName,
    required String address,
    required String city,
    required String province,
    required String region,
    Map<String, dynamic>? businessData,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Use provided businessData or create default structure
      final finalBusinessData = businessData ?? {
        'name': businessName,
        'municipality': city,
        'province': province,
        'manager_name': fullName,
        'territory_name': '$city Territory',
      };

      final user = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        role: UserRole.businessHub,
        businessData: finalBusinessData,
      );

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _authService.resetPassword(email);
      state = state.copyWith(
        isLoading: false,
        error: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);

    try {
      // Clear all user-dependent data first
      _clearAllUserData();

      await _authService.signOut();

      state = AuthState.initial();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? phoneNumber,
    String? profileImageUrl,
  }) async {
    if (state.user == null) return false;
    
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final updatedUser = await _authService.updateProfile(
        userId: state.user!.id,
        fullName: fullName,
        phoneNumber: phoneNumber,
        profileImageUrl: profileImageUrl,
      );
      
      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
        error: null,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _authService.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      
      state = state.copyWith(
        isLoading: false,
        error: null,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  // Set current user (for merchant registration flow)
  void setCurrentUser(UserModel user) {
    state = state.copyWith(
      user: user,
      isAuthenticated: true,
      error: null,
    );
  }

  /// Clear all user-dependent data when logging out or switching users
  void _clearAllUserData() {
    try {
      ProviderManager.invalidateAllUserProviders(_ref);
    } catch (e) {
      // Handle error silently or use proper logging
    }
  }
}

// Auth state model
class AuthState {
  final bool isAuthenticated;
  final UserModel? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    required this.isAuthenticated,
    this.user,
    required this.isLoading,
    this.error,
  });

  factory AuthState.initial() {
    return const AuthState(
      isAuthenticated: false,
      user: null,
      isLoading: true,
      error: null,
    );
  }

  AuthState copyWith({
    bool? isAuthenticated,
    UserModel? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          runtimeType == other.runtimeType &&
          user == other.user &&
          isLoading == other.isLoading &&
          isAuthenticated == other.isAuthenticated &&
          error == other.error;

  @override
  int get hashCode =>
      user.hashCode ^
      isLoading.hashCode ^
      isAuthenticated.hashCode ^
      error.hashCode;

  @override
  String toString() {
    return 'AuthState(user: $user, isLoading: $isLoading, isAuthenticated: $isAuthenticated, error: $error)';
  }
}

// Providers - NO autoDispose to prevent state reset during navigation
// Note: authServiceProvider is now provided by @riverpod in auth_service.dart

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService, ref);
});

// Convenience providers
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(authNotifierProvider).user;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isAuthenticated;
});

final isLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authNotifierProvider).isLoading;
});

final authErrorProvider = Provider<String?>((ref) {
  return ref.watch(authNotifierProvider).error;
});