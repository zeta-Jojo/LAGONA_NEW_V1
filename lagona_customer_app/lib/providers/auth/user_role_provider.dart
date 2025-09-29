import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user/user_role.dart';

// Current user role provider
final userRoleProvider = StateProvider<UserRole?>((ref) => null);

// Check if user has selected a role
final hasSelectedRoleProvider = Provider<bool>((ref) {
  final role = ref.watch(userRoleProvider);
  return role != null;
});

// Check if user is authenticated (bypass for frontend)
final isAuthenticatedProvider = StateProvider<bool>((ref) => false);

// Current app state provider
enum AppState {
  splash,
  onboarding,
  roleSelection,
  authentication,
  authenticated,
}

final appStateProvider = StateProvider<AppState>((ref) => AppState.splash);