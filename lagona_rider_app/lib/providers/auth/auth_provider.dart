import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user/user_model.dart';
import '../../models/user/user_role.dart';
import '../../services/mock/mock_auth_service.dart';

// Auth state notifier using Riverpod
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  // Login method
  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      final user = await MockAuthService.login(email, password);
      
      if (user != null) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          errorMessage: null,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: 'Invalid credentials',
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Register method for riders
  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required String lscode,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      final user = await MockAuthService.register(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        lscode: lscode,
      );
      
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Forgot password method
  Future<void> forgotPassword(String email) async {
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      await MockAuthService.forgotPassword(email);
      
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Logout method
  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      await MockAuthService.logout();
      
      state = const AuthState(status: AuthStatus.unauthenticated);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  // Update online status
  Future<void> updateOnlineStatus(bool isOnline) async {
    final currentUser = state.user;
    if (currentUser == null) return;
    
    try {
      final updatedUser = await MockAuthService.updateOnlineStatus(currentUser, isOnline);
      state = state.copyWith(user: updatedUser);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Failed to update status: ${e.toString()}',
      );
    }
  }

  // Update location
  Future<void> updateLocation(double latitude, double longitude) async {
    final currentUser = state.user;
    if (currentUser == null) return;
    
    try {
      final updatedUser = await MockAuthService.updateLocation(
        currentUser, 
        latitude, 
        longitude
      );
      state = state.copyWith(user: updatedUser);
    } catch (e) {
      // Silent fail for location updates
    }
  }

  // Clear error
  void clearError() {
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      errorMessage: null,
    );
  }

  // Update user
  void updateUser(UserModel user) {
    state = state.copyWith(user: user);
  }
}

// Riverpod providers
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// Computed providers
final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.user;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isAuthenticated;
});

final authStatusProvider = Provider<AuthStatus>((ref) {
  final authState = ref.watch(authProvider);
  return authState.status;
});

final authErrorProvider = Provider<String?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.errorMessage;
});

// User role provider (always rider for this app)
final userRoleProvider = Provider<UserRole>((ref) {
  return UserRole.rider;
});

// Loading state provider
final isAuthLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isLoading;
});

// Rider-specific providers
final isRiderOnlineProvider = Provider<bool>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser?.isOnline ?? false;
});

final riderLocationProvider = Provider<Map<String, double?>?>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser?.currentLatitude == null || currentUser?.currentLongitude == null) {
    return null;
  }
  return {
    'latitude': currentUser!.currentLatitude,
    'longitude': currentUser.currentLongitude,
  };
});

final riderCodesProvider = Provider<Map<String, String?>?>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser?.lscode == null) return null;
  
  return {
    'lscode': currentUser!.lscode,
    'rcode': currentUser.rcode,
  };
});

// Validation providers
final lscodeValidationProvider = FutureProvider.family<bool, String>((ref, lscode) async {
  if (lscode.isEmpty) return false;
  return await MockAuthService.validateLSCODE(lscode);
});

final loadingStationInfoProvider = FutureProvider.family<Map<String, String>, String>((ref, lscode) async {
  return await MockAuthService.getLoadingStationInfo(lscode);
});