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

  // Register method
  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    required String phoneNumber,
    required UserRole role,
    String? businessName,
    String? lscode,
    String? gcashNumber,
    List<String>? addresses,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);
    
    try {
      final user = await MockAuthService.register(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        role: role,
        businessName: businessName,
        lscode: lscode,
        gcashNumber: gcashNumber,
        addresses: addresses,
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

// User role provider
final userRoleProvider = Provider<UserRole>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  return currentUser?.role ?? UserRole.customer;
});

// Loading state provider
final isAuthLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isLoading;
});

// Validation providers
final lscodeValidationProvider = FutureProvider.family<bool, String>((ref, lscode) async {
  if (lscode.isEmpty) return false;
  return await MockAuthService.validateLSCODE(lscode);
});

final businessDocumentsValidationProvider = FutureProvider.family<bool, Map<String, String>>((ref, documents) async {
  final businessName = documents['businessName'] ?? '';
  final dtiNumber = documents['dtiNumber'] ?? '';
  final mayorsPermit = documents['mayorsPermit'] ?? '';
  
  if (businessName.isEmpty || dtiNumber.isEmpty || mayorsPermit.isEmpty) {
    return false;
  }
  
  return await MockAuthService.validateBusinessDocuments(
    businessName: businessName,
    dtiNumber: dtiNumber,
    mayorsPermit: mayorsPermit,
  );
});