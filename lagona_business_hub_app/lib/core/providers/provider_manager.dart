import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Centralized provider manager for handling state invalidation and cleanup
class ProviderManager {
  static final List<StateNotifierProvider> _userDependentProviders = [];
  static final List<FutureProvider> _userDependentFutureProviders = [];
  static final List<StreamProvider> _userDependentStreamProviders = [];

  /// Register a state notifier provider that depends on user authentication
  static void registerUserDependentProvider(StateNotifierProvider provider) {
    if (!_userDependentProviders.contains(provider)) {
      _userDependentProviders.add(provider);
    }
  }

  /// Register a future provider that depends on user authentication
  static void registerUserDependentFutureProvider(FutureProvider provider) {
    if (!_userDependentFutureProviders.contains(provider)) {
      _userDependentFutureProviders.add(provider);
    }
  }

  /// Register a stream provider that depends on user authentication
  static void registerUserDependentStreamProvider(StreamProvider provider) {
    if (!_userDependentStreamProviders.contains(provider)) {
      _userDependentStreamProviders.add(provider);
    }
  }

  /// Invalidate all user-dependent providers
  /// This should be called when user logs out or switches accounts
  static void invalidateAllUserProviders(Ref ref) {
    _performInvalidation(ref);
  }

  /// Overloaded method to accept WidgetRef
  static void invalidateAllUserProvidersFromWidget(WidgetRef ref) {
    print('🔄 [PROVIDER_MANAGER] Invalidating all user-dependent providers');
    
    // Invalidate state notifier providers
    for (final provider in _userDependentProviders) {
      try {
        ref.invalidate(provider);
        print('🔄 [PROVIDER_MANAGER] Invalidated StateNotifier provider: ${provider.runtimeType}');
      } catch (e) {
        print('⚠️ [PROVIDER_MANAGER] Failed to invalidate provider: ${provider.runtimeType} - $e');
      }
    }

    // Invalidate future providers
    for (final provider in _userDependentFutureProviders) {
      try {
        ref.invalidate(provider);
        print('🔄 [PROVIDER_MANAGER] Invalidated FutureProvider: ${provider.runtimeType}');
      } catch (e) {
        print('⚠️ [PROVIDER_MANAGER] Failed to invalidate future provider: ${provider.runtimeType} - $e');
      }
    }

    // Invalidate stream providers
    for (final provider in _userDependentStreamProviders) {
      try {
        ref.invalidate(provider);
        print('🔄 [PROVIDER_MANAGER] Invalidated StreamProvider: ${provider.runtimeType}');
      } catch (e) {
        print('⚠️ [PROVIDER_MANAGER] Failed to invalidate stream provider: ${provider.runtimeType} - $e');
      }
    }

    print('✅ [PROVIDER_MANAGER] All user-dependent providers invalidated');
  }

  /// Internal method to perform the actual invalidation
  static void _performInvalidation(Ref ref) {
    print('🔄 [PROVIDER_MANAGER] Invalidating all user-dependent providers');
    
    // Invalidate state notifier providers
    for (final provider in _userDependentProviders) {
      try {
        ref.invalidate(provider);
        print('🔄 [PROVIDER_MANAGER] Invalidated StateNotifier provider: ${provider.runtimeType}');
      } catch (e) {
        print('⚠️ [PROVIDER_MANAGER] Failed to invalidate provider: ${provider.runtimeType} - $e');
      }
    }

    // Invalidate future providers
    for (final provider in _userDependentFutureProviders) {
      try {
        ref.invalidate(provider);
        print('🔄 [PROVIDER_MANAGER] Invalidated FutureProvider: ${provider.runtimeType}');
      } catch (e) {
        print('⚠️ [PROVIDER_MANAGER] Failed to invalidate future provider: ${provider.runtimeType} - $e');
      }
    }

    // Invalidate stream providers
    for (final provider in _userDependentStreamProviders) {
      try {
        ref.invalidate(provider);
        print('🔄 [PROVIDER_MANAGER] Invalidated StreamProvider: ${provider.runtimeType}');
      } catch (e) {
        print('⚠️ [PROVIDER_MANAGER] Failed to invalidate stream provider: ${provider.runtimeType} - $e');
      }
    }

    print('✅ [PROVIDER_MANAGER] All user-dependent providers invalidated');
  }

  /// Clear all provider registrations (for testing purposes)
  static void clearRegistrations() {
    _userDependentProviders.clear();
    _userDependentFutureProviders.clear();
    _userDependentStreamProviders.clear();
  }

  /// Get count of registered providers for debugging
  static int getTotalRegisteredProviders() {
    return _userDependentProviders.length + 
           _userDependentFutureProviders.length + 
           _userDependentStreamProviders.length;
  }
}

/// Extension to easily invalidate providers using the manager
extension ProviderManagerRef on WidgetRef {
  /// Convenient method to invalidate all user providers
  void invalidateUserProviders() {
    ProviderManager.invalidateAllUserProvidersFromWidget(this);
  }
}