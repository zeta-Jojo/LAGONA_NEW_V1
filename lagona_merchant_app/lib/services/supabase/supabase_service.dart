import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';

part 'supabase_service.g.dart';

@riverpod
SupabaseClient supabaseService(Ref ref) {
  return Supabase.instance.client;
}

class SupabaseService {
  static Future<void> initialize() async {
    // Always initialize with real Supabase credentials
    await Supabase.initialize(
      url: EnvironmentConstants.supabaseUrl,
      anonKey: EnvironmentConstants.supabaseAnonKey,
      debug: EnvironmentConstants.isDebugMode,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}