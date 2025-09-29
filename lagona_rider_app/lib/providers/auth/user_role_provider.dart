import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user/user_role.dart';

// Simple provider that always returns rider role for this app
final userRoleProvider = Provider<UserRole>((ref) {
  return UserRole.rider;
});

// Provider for role display name
final userRoleDisplayProvider = Provider<String>((ref) {
  final role = ref.watch(userRoleProvider);
  return role.displayName;
});

// Provider for role description
final userRoleDescriptionProvider = Provider<String>((ref) {
  final role = ref.watch(userRoleProvider);
  return role.description;
});