import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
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
    print('🔐 [AUTH_PROVIDER] Initializing auth provider');
    
    // Listen to Supabase auth state changes for real-time updates
    _authService.authStateChanges.listen((user) {
      print('🔐 [AUTH_PROVIDER] Auth state change event received');
      
      if (user != null) {
        print('✅ [AUTH_PROVIDER] User authenticated via stream');
        print('   - User ID: ${user.id}');
        print('   - Email: ${user.email}');
        print('   - Role: ${user.role}');
        
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
          isLoading: false,
          error: null,
        );
      } else {
        print('❌ [AUTH_PROVIDER] User signed out via stream');
        _clearAllUserData();
        state = state.copyWith(
          isAuthenticated: false,
          user: null,
          isLoading: false,
          error: null,
        );
      }
    });

    // Check initial auth state
    _checkInitialAuthState();
  }

  Future<void> _checkInitialAuthState() async {
    print('🔍 [AUTH_PROVIDER] Checking initial auth state');
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        print('✅ [AUTH_PROVIDER] Initial user found');
        print('   - User ID: ${user.id}');
        print('   - Email: ${user.email}');
        print('   - Role: ${user.role}');
        
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
          isLoading: false,
        );
      } else {
        print('❌ [AUTH_PROVIDER] No initial user found');
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      print('❌ [AUTH_PROVIDER] Error checking initial auth state: $e');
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
    print('🔐 [AUTH_PROVIDER] Starting signIn process for: $email');
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      print('📤 [AUTH_PROVIDER] Calling auth service...');
      final user = await _authService.signIn(
        email: email,
        password: password,
      );
      
      print('📥 [AUTH_PROVIDER] Auth service returned user:');
      print('   - id: ${user.id}');
      print('   - email: ${user.email}');
      print('   - role: ${user.role}');
      print('   - status: ${user.status}');
      print('   - fullName: ${user.fullName}');
      
      // Validate that user is a Business Hub
      print('🔍 [AUTH_PROVIDER] Validating user role...');
      if (user.role != UserRole.businessHub) {
        print('❌ [AUTH_PROVIDER] Role validation failed - expected: business_hub, got: ${user.role}');
        state = state.copyWith(
          isLoading: false,
          error: 'Access denied. This app is for Business Hub users only.',
        );
        return false;
      }
      
      print('✅ [AUTH_PROVIDER] Role validation passed');
      
      // Validate user status
      print('🔍 [AUTH_PROVIDER] Validating user status...');
      if (user.status != UserStatus.active) {
        print('❌ [AUTH_PROVIDER] Status validation failed - expected: active, got: ${user.status}');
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
        print('📝 [AUTH_PROVIDER] Setting error state with message: $statusMessage');
        state = state.copyWith(
          user: user, // Store user data even when login fails for status reasons
          isAuthenticated: false, // Not authenticated due to status
          isLoading: false,
          error: statusMessage,
        );
        return false;
      }
      
      print('✅ [AUTH_PROVIDER] Status validation passed');
      print('✅ [AUTH_PROVIDER] All validations passed - setting authenticated state');
      
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );
      
      print('✅ [AUTH_PROVIDER] Authentication successful, returning true');
      return true;
    } on AuthCredentialException catch (e) {
      print('💥 [AUTH_PROVIDER] Credential error: ${e.message}');
      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      print('💥 [AUTH_PROVIDER] Exception during signIn: $e');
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
    debugPrint('🔄 [AUTH_PROVIDER] Starting signUp process...');
    debugPrint('   - Email: $email');
    debugPrint('   - Full Name: $fullName');
    debugPrint('   - Business Name: $businessName');
    debugPrint('   - City: $city');
    debugPrint('   - Province: $province');
    debugPrint('   - Has business data: ${businessData != null}');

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

      debugPrint('📦 [AUTH_PROVIDER] Business data for registration:');
      debugPrint('   - Business data keys: ${finalBusinessData.keys.join(', ')}');
      debugPrint('   - Location data present: ${finalBusinessData.containsKey('location')}');
      debugPrint('   - BHCODE present: ${finalBusinessData.containsKey('bhcode')}');
      debugPrint('   - Territory boundaries present: ${finalBusinessData.containsKey('territory_boundaries')}');
      if (finalBusinessData.containsKey('location')) {
        final location = finalBusinessData['location'] as Map<String, dynamic>?;
        debugPrint('   - Location keys: ${location?.keys.join(', ') ?? 'null'}');
        if (location?.containsKey('coordinates') == true) {
          final coords = location!['coordinates'] as Map<String, dynamic>?;
          debugPrint('   - Coordinates: ${coords?.keys.join(', ') ?? 'null'}');
        }
      }

      debugPrint('🔐 [AUTH_PROVIDER] Calling auth service signUp...');
      final user = await _authService.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        role: UserRole.businessHub,
        businessData: finalBusinessData,
      );

      debugPrint('✅ [AUTH_PROVIDER] SignUp completed successfully');
      debugPrint('   - User ID: ${user.id}');
      debugPrint('   - User role: ${user.role}');
      debugPrint('   - User status: ${user.status}');

      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        error: null,
      );

      return true;
    } on PostgrestException catch (e) {
      debugPrint('💥 [AUTH_PROVIDER] PostgrestException (Database Error):');
      debugPrint('   - Code: ${e.code}');
      debugPrint('   - Message: ${e.message}');
      debugPrint('   - Details: ${e.details}');
      debugPrint('   - Hint: ${e.hint}');

      String userMessage;
      if (e.code == '23505') {
        // Unique constraint violation
        if (e.message.contains('users_email_key')) {
          userMessage = 'An account with this email already exists.';
        } else if (e.message.contains('business_hubs_bhcode_key')) {
          userMessage = 'Business hub code conflict. Please select a different territory.';
        } else if (e.message.contains('users_phone_number_key')) {
          userMessage = 'This phone number is already registered.';
        } else {
          userMessage = 'Registration data conflicts with existing records.';
        }
      } else if (e.code == '23503') {
        // Foreign key constraint violation
        userMessage = 'Invalid territory or location data. Please select your territory again.';
      } else if (e.code == '23514') {
        // Check constraint violation
        if (e.message.contains('users_role_check')) {
          userMessage = 'Invalid user role specified.';
        } else if (e.message.contains('users_status_check')) {
          userMessage = 'Invalid user status specified.';
        } else {
          userMessage = 'Registration data format is invalid.';
        }
      } else if (e.code == '42703') {
        // Column does not exist
        userMessage = 'Database schema error. Please contact support.';
      } else {
        userMessage = 'Database registration failed. Please try again or contact support.';
      }

      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: userMessage,
      );
      return false;

    } on AuthException catch (e) {
      debugPrint('💥 [AUTH_PROVIDER] AuthException (Authentication Error):');
      debugPrint('   - Status Code: ${e.statusCode}');
      debugPrint('   - Message: ${e.message}');

      String userMessage;
      switch (e.statusCode) {
        case '400':
          if (e.message.contains('email')) {
            userMessage = 'Invalid email format.';
          } else if (e.message.contains('password')) {
            userMessage = 'Password does not meet requirements.';
          } else {
            userMessage = 'Registration data is invalid.';
          }
          break;
        case '422':
          if (e.message.contains('email')) {
            userMessage = 'Email is already registered.';
          } else if (e.message.contains('weak_password') || e.message.contains('password')) {
            userMessage = 'Password is too weak. Please choose a stronger password.';
          } else {
            userMessage = 'Registration validation failed.';
          }
          break;
        case '429':
          userMessage = 'Too many registration attempts. Please try again later.';
          break;
        case '500':
          userMessage = 'Server error during registration. Please try again.';
          break;
        default:
          userMessage = 'Authentication service error: ${e.message}';
      }

      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: userMessage,
      );
      return false;

    } on FormatException catch (e) {
      debugPrint('💥 [AUTH_PROVIDER] FormatException (Data Format Error):');
      debugPrint('   - Source: ${e.source}');
      debugPrint('   - Message: ${e.message}');
      debugPrint('   - Offset: ${e.offset}');

      const userMessage = 'Invalid data format in registration. Please check your territory selection and try again.';

      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: userMessage,
      );
      return false;

    } catch (e, stackTrace) {
      debugPrint('💥 [AUTH_PROVIDER] Unexpected Exception during signUp:');
      debugPrint('   - Type: ${e.runtimeType}');
      debugPrint('   - Message: $e');
      debugPrint('   - Stack trace: $stackTrace');

      // Check for common error patterns
      String userMessage;
      final errorString = e.toString().toLowerCase();

      if (errorString.contains('connection') || errorString.contains('network')) {
        userMessage = 'Network connection error. Please check your internet connection.';
      } else if (errorString.contains('timeout')) {
        userMessage = 'Registration request timed out. Please try again.';
      } else if (errorString.contains('territory') || errorString.contains('location')) {
        userMessage = 'Territory data error. Please select your location again.';
      } else if (errorString.contains('business hub') || errorString.contains('bhcode')) {
        userMessage = 'Business hub creation failed. Please verify your territory selection.';
      } else if (errorString.contains('json') || errorString.contains('serialize')) {
        userMessage = 'Data format error. Please select your territory again.';
      } else {
        userMessage = 'Registration failed with unexpected error. Please try again or contact support.';
      }

      state = state.copyWith(
        user: null,
        isAuthenticated: false,
        isLoading: false,
        error: userMessage,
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
    print('🔐 [AUTH_PROVIDER] Starting sign out process');
    state = state.copyWith(isLoading: true);
    
    try {
      // Clear all user-dependent data first
      _clearAllUserData();
      
      await _authService.signOut();
      
      state = AuthState.initial();
      
      print('✅ [AUTH_PROVIDER] Sign out completed successfully');
    } catch (e) {
      print('❌ [AUTH_PROVIDER] Sign out error: $e');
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

  /// Clear all user-dependent data when logging out or switching users
  void _clearAllUserData() {
    print('🔄 [AUTH_PROVIDER] Clearing all user-dependent data');
    try {
      ProviderManager.invalidateAllUserProviders(_ref);
      print('✅ [AUTH_PROVIDER] All user data cleared successfully');
    } catch (e) {
      print('⚠️ [AUTH_PROVIDER] Error clearing user data: $e');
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
final authServiceProvider = Provider<IAuthService>((ref) {
  return AuthService(Supabase.instance.client);
});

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